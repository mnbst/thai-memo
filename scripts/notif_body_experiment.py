"""通知本文 A/B（3行目が「訳」か「使う場面」か）の集計。

deliverDailySentence は配信のたびに、前回の配信の群と「今回の配信までに
アプリを開いた・例文を進めたか」を1行ログに出す:

  notif_body_ab exp=notif_body_2026-12 arm=scene responded=true uid=... at=...

届いた配信も notif_body_sent の行で出る。これを Cloud Logging から読み、
群ごとの反応率を比べる。
  - 人あたり（検定はこちら）: 各人の反応率の平均。群は人単位で割り当てるので、
    同じ人の配信を別々の標本として数えると p 値が甘くなる
  - 配信あたり: 反応した配信 / 配信（参考）
  - 結果待ち: 届いたが次の配信がまだ無い（離脱・トークン失効など）配信の数。
    群で大きく違うなら、反応しない人が片方だけ欠けている疑いがある
同じ配信の結果が二重に出ても（記録の書き換え失敗）、uid と at で1つにまとめる。
群の割り当ては functions/go/internal/dailysentence/notif_body_ab.go の
NotifBodyArm と同じ計算（arm()）。記録との食い違いも数える。

usage:
  python3 scripts/notif_body_experiment.py [--project thai-memo-prod] [--days 21]
  # gcloud auth（Cloud Logging の読み取り権限）が必要。
"""

import argparse
import json
import math
import re
import subprocess
from collections import defaultdict

EXPERIMENT = "notif_body_2026-12"
LINE = re.compile(
    r"notif_body_ab exp=(\S+) arm=(\S+) responded=(true|false) uid=(\S+) at=(\S+)")
SENT = re.compile(r"notif_body_sent exp=(\S+) arm=(\S+) uid=(\S+) at=(\S+)")


def arm(uid: str, experiment_id: str = EXPERIMENT) -> str:
    """FNV-1a 32bit の偶奇で群を決める（Go 側と同じ）。"""
    h = 0x811C9DC5
    for b in f"{uid}:{experiment_id}".encode():
        h ^= b
        h = (h * 0x01000193) & 0xFFFFFFFF
    return "meaning" if h % 2 == 0 else "scene"


def read_lines(project: str, days: int) -> list[str]:
    query = ('resource.type="cloud_run_revision" '
             'resource.labels.service_name="deliverdailysentence" '
             '(textPayload:"notif_body_ab exp=" OR textPayload:"notif_body_sent exp=")')
    out = subprocess.run(
        ["gcloud", "logging", "read", query, f"--project={project}",
         f"--freshness={days}d", "--format=json", "--limit=1000000"],
        capture_output=True, text=True, check=True).stdout
    return [e.get("textPayload", "") for e in json.loads(out or "[]")]


def welch(a: list[float], b: list[float]) -> tuple[float, float]:
    """2群の平均の差（人あたり反応率）。大標本の正規近似で両側 p 値。"""
    if len(a) < 2 or len(b) < 2:
        return float("nan"), float("nan")
    ma, mb = sum(a) / len(a), sum(b) / len(b)
    va = sum((x - ma) ** 2 for x in a) / (len(a) - 1)
    vb = sum((x - mb) ** 2 for x in b) / (len(b) - 1)
    se = math.sqrt(va / len(a) + vb / len(b))
    if se == 0:
        return float("nan"), float("nan")
    t = (ma - mb) / se
    return t, math.erfc(abs(t) / math.sqrt(2))


def z_test(x1: int, n1: int, x2: int, n2: int) -> tuple[float, float]:
    """2群の比率の差の z 検定（両側 p 値）。"""
    if not n1 or not n2:
        return float("nan"), float("nan")
    p = (x1 + x2) / (n1 + n2)
    se = math.sqrt(p * (1 - p) * (1 / n1 + 1 / n2))
    if se == 0:
        return float("nan"), float("nan")
    z = (x1 / n1 - x2 / n2) / se
    return z, math.erfc(abs(z) / math.sqrt(2))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project", default="thai-memo-prod")
    ap.add_argument("--days", type=int, default=21)
    args = ap.parse_args()

    results = {}  # (uid, at) -> (arm, responded)
    sent = {}     # (uid, at) -> arm
    mismatch = 0
    for text in read_lines(args.project, args.days):
        if m := LINE.search(text):
            exp, a, responded, uid, at = m.groups()
            if exp != EXPERIMENT:
                continue
            results[(uid, at)] = (a, responded == "true")
        elif m := SENT.search(text):
            exp, a, uid, at = m.groups()
            if exp == EXPERIMENT:
                sent[(uid, at)] = a
        else:
            continue
        if arm(uid) != a:
            mismatch += 1

    deliveries = defaultdict(lambda: [0, 0])  # arm -> [反応, 配信]
    per_user = defaultdict(lambda: [0, 0])    # (arm, uid) -> [反応, 配信]
    for (uid, _), (a, responded) in results.items():
        deliveries[a][0] += responded
        deliveries[a][1] += 1
        per_user[(a, uid)][0] += responded
        per_user[(a, uid)][1] += 1
    pending = defaultdict(int)
    for key, a in sent.items():
        if key not in results:
            pending[a] += 1

    user_rates = {a: [r / d for (ua, _), (r, d) in per_user.items() if ua == a]
                  for a in ("meaning", "scene")}
    print(f"実験 {EXPERIMENT}（{args.project}、直近{args.days}日のログ）")
    print("群        人数  人あたり反応率  配信数  配信あたり反応率  結果待ち")
    for a in ("meaning", "scene"):
        x, n = deliveries[a]
        users = user_rates[a]
        rate = x / n if n else float("nan")
        user_rate = sum(users) / len(users) if users else float("nan")
        print(f"{a:8} {len(users):5d}  {user_rate:13.1%}  {n:6d}  {rate:15.1%}  {pending[a]:8d}")
    t, p = welch(user_rates["scene"], user_rates["meaning"])
    print(f"scene - meaning（人あたり）: t={t:.2f} p={p:.3f}")
    if min(len(user_rates["meaning"]), len(user_rates["scene"])) < 30:
        print("  ※ 片方の群が30人未満。p 値は正規近似なので甘く出る。判断は人数が増えてから")

    # 結果待ちのまま次の配信が来ない人（離脱・トークン失効・通知オフ）は、
    # 上の集計では分母から抜ける。片方の群だけ抜けが多いと良く見えるので、
    # 結果待ちを「反応なし」とみなした場合も出して、結論が変わらないか見る。
    if pending:
        cons = {}
        extra = defaultdict(lambda: [0, 0])
        for (uid, _), a in sent.items():
            if (uid, _) not in results:
                extra[(a, uid)][1] += 1
        for a in ("meaning", "scene"):
            merged = defaultdict(lambda: [0, 0])
            for (ua, uid), (r, d) in per_user.items():
                if ua == a:
                    merged[uid][0] += r
                    merged[uid][1] += d
            for (ua, uid), (_, d) in extra.items():
                if ua == a:
                    merged[uid][1] += d
            cons[a] = [r / d for r, d in merged.values()]
        t, p = welch(cons["scene"], cons["meaning"])
        rates = {a: sum(v) / len(v) if v else float("nan") for a, v in cons.items()}
        print(f"結果待ちを反応なしとみなした場合（人あたり）: meaning {rates['meaning']:.1%} / "
              f"scene {rates['scene']:.1%}  t={t:.2f} p={p:.3f}")
    z, p = z_test(*deliveries["scene"], *deliveries["meaning"])
    print(f"参考（配信あたり、同じ人の配信を独立とみなす）: z={z:.2f} p={p:.3f}")
    if mismatch:
        print(f"群の計算と記録が食い違う行: {mismatch}")


if __name__ == "__main__":
    main()
