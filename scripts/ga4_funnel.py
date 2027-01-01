"""prod GA4 新規ユーザー活性化ファネル。

GA4 Funnel Report API の閉じたファネルを使い、同じユーザーが期間内に
STEPS の順で
到達した人数を集計する。独立したイベント人数を割らないため100%を超えない。

usage:
  uv run python scripts/ga4_funnel.py [days]            # default 35。まとめクイズ完了まで
  uv run python scripts/ga4_funnel.py [days] --startup  # 起動〜ヒアリング開始の内訳
"""

from __future__ import annotations

import json
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

PROP = "534357716"
SA = "ga4-analytics@thai-memo-prod.iam.gserviceaccount.com"
DEFAULT_DAYS = 35
# Play プレリリースレポートの bot（国が (not set) の Android）と、App Store 審査の端末
# （米国の REVIEW_CITIES。根拠は ga4_retention.py）を除く。米国のそれ以外は英語版の実ユーザー。
EXCLUDE_COUNTRIES = ("(not set)",)
REVIEW_CITIES = ("Cupertino", "Santa Clara", "Saratoga", "San Jose", "Sunnyvale", "Los Gatos",
                 "Mountain View", "Los Altos", "Los Altos Hills", "Los Angeles")
# (表示名, イベント名, {パラメータ: 値 | (値, ...)})。値を並べたものはどれか一つに一致。
# 初回導線の順: ヒアリング → 使い方ガイド → 語彙テスト → 生成 → 確認クイズ → まとめクイズ
# （→ ペイウォール）。
# 1.4.32 以前はヒアリングの前に機能紹介3枚（onboarding_start / onboarding_complete）があった。
# 別端末のアカウントで入った人はヒアリングの途中で抜けるので、ここで落ちて見える。
STEPS = (
    ("first_open", "first_open", {}),
    ("interview_start", "interview", {"action": "start"}),
    ("interview_complete", "interview", {"action": ("complete", "skip")}),
    ("guide_open", "guide", {"action": "open", "source": "first_launch"}),
    # auto_skip はヒアリングが「まったく初めて」で出さなかった人。
    # テストの終わりは段にしない。途中でやめた（quit / abandon）人も導線は先へ進み、
    # 生成はテストを出たあとにしか始まらないので、次の段との差が
    # 「例文に届かずに閉じた人」になる。
    ("vocab_test_start", "vocab_test",
     {"action": ("start", "auto_skip"), "source": "onboarding"}),
    ("generate_sentence", "generate_sentence", {}),
    ("quiz_offer_shown", "quiz_offer", {"action": "shown"}),
    ("confirm_quiz_open", "confirmation_quiz_question", {"action": "shown"}),
    ("confirm_quiz_answer", "confirmation_quiz_question", {"action": "answered"}),
    ("summary_quiz_done", "summary_quiz_complete", {}),
)

# 語彙テストを実際に出した人だけのファネル。生成に届かなかった人＝テストで閉じた人。
VOCAB_TEST_STEPS = (
    ("first_open", "first_open", {}),
    ("vocab_test_start", "vocab_test", {"action": "start", "source": "onboarding"}),
    ("generate_sentence", "generate_sentence", {}),
)

# --startup: first_open からヒアリングに入るまで。startup は 2026-10 のビルドから
# 送るので、それより前に入った人はここで落ちて見える。1.4.32 以前のビルドは間に
# 機能紹介3枚（onboarding_start / onboarding_page / onboarding_complete）を挟む。
STARTUP_STEPS = (
    ("first_open", "first_open", {}),
    ("auth_start", "startup", {"action": "auth_start"}),
    ("auth_ok", "startup", {"action": "auth_ok"}),
    ("home_first_launch", "startup", {"action": "home", "value": "first_launch"}),
    ("interview_start", "interview", {"action": "start"}),
)

# --startup: 初回導線の途中で抜けたように見えるが、離脱ではない人。1.4.52 以降で送る。
NOT_DROPOUTS = (
    ("既存アカウントで入った", ("interview", {"action": "have_account_ok"})),
    ("入れ直し（サインインが残っていた）",
     ("startup", {"action": "reinstall", "value": "auth_kept"})),
    ("入れ直し・機種変更（設定が戻った）",
     ("startup", {"action": "reinstall", "value": "backup_restored"})),
)


def token() -> str:
    result = subprocess.run(
        [
            "gcloud",
            "auth",
            "print-access-token",
            f"--impersonate-service-account={SA}",
            "--scopes=https://www.googleapis.com/auth/analytics.readonly",
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    value = result.stdout.strip()
    if result.returncode != 0 or len(value) < 50:
        raise SystemExit(f"token error: {result.stderr[:300]}")
    return value


def step_filter(event_name: str | list, params: dict) -> dict:
    """event_name に (イベント名, パラメータ) の list を渡すと、どれか一つに一致。"""
    if isinstance(event_name, list):
        return {"orGroup": {"expressions": [
            step_filter(name, alt_params) for name, alt_params in event_name
        ]}}
    event_filter: dict = {"eventName": event_name}
    exprs = []
    for key, value in params.items():
        values = value if isinstance(value, tuple) else (value,)
        ors = [
            {"funnelParameterFilter": {
                "eventParameterName": key,
                "stringFilter": {"matchType": "EXACT", "value": v},
            }}
            for v in values
        ]
        exprs.append(ors[0] if len(ors) == 1 else {"orGroup": {"expressions": ors}})
    if exprs:
        event_filter["funnelParameterFilterExpression"] = (
            exprs[0] if len(exprs) == 1 else {"andGroup": {"expressions": exprs}})
    return {"funnelEventFilter": event_filter}


def run_report(access_token: str, days: int, steps: tuple = STEPS) -> dict:
    body = {
        "dateRanges": [{"startDate": f"{days}daysAgo", "endDate": "today"}],
        "funnel": {
            "isOpenFunnel": False,
            "steps": [
                {"name": name, "filterExpression": step_filter(event_name, params)}
                for name, event_name, params in steps
            ],
        },
        "dimensionFilter": {"andGroup": {"expressions": [
            {"notExpression": {"filter": {
                "fieldName": "country",
                "inListFilter": {"values": list(EXCLUDE_COUNTRIES)},
            }}},
            {"notExpression": {"andGroup": {"expressions": [
                {"filter": {"fieldName": "country",
                            "stringFilter": {"value": "United States"}}},
                {"filter": {"fieldName": "city",
                            "inListFilter": {"values": list(REVIEW_CITIES)}}},
            ]}}},
        ]}},
    }
    url = (
        "https://analyticsdata.googleapis.com/v1alpha/properties/"
        f"{PROP}:runFunnelReport"
    )
    result = subprocess.run(
        [
            "curl",
            "-sS",
            url,
            "-H",
            f"Authorization: Bearer {access_token}",
            "-H",
            "Content-Type: application/json",
            "-d",
            json.dumps(body),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    if result.returncode != 0:
        raise SystemExit(f"request error: {result.stderr[:300]}")
    try:
        report = json.loads(result.stdout)
    except json.JSONDecodeError:
        raise SystemExit(f"invalid GA4 response: {result.stdout[:300]}") from None
    if "error" in report:
        raise SystemExit(f"GA4 error: {report['error'].get('message')}")
    return report


def percentage(value: float) -> str:
    return f"{value * 100:.1f}%"


def parse_rows(report: dict) -> list[tuple[str, int, float, int]]:
    # 段名は "10. name" の形で文字列順に返るので、10段目が2番目に来ないよう番号で並べ直す。
    rows = sorted(
        report.get("funnelTable", {}).get("rows", []),
        key=lambda row: int(row["dimensionValues"][0]["value"].split(".", 1)[0]),
    )
    parsed: list[tuple[str, int, float, int]] = []
    for row in rows:
        step = row["dimensionValues"][0]["value"].split(". ", 1)[-1]
        values = row["metricValues"]
        parsed.append(
            (
                step,
                int(values[0]["value"]),
                float(values[1]["value"]),
                int(values[2]["value"]),
            )
        )
    return parsed


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    days = int(args[0]) if args else DEFAULT_DAYS
    startup = "--startup" in sys.argv
    access_token = token()
    first_open = ("first_open", "first_open", {})
    step_sets = (
        (STARTUP_STEPS, *((first_open, (name, *step)) for name, step in NOT_DROPOUTS))
        if startup else (STEPS, VOCAB_TEST_STEPS)
    )
    with ThreadPoolExecutor() as pool:
        reports = list(pool.map(
            lambda steps: run_report(access_token, days, steps), step_sets))
    report = reports[0]
    parsed = parse_rows(report)
    if not parsed:
        print("No activation funnel data.")
        return

    base = parsed[0][1]
    print(f"=== GA4 Activation Funnel (closed, last {days}d) ===")
    print(f"(excluded: country {', '.join(EXCLUDE_COUNTRIES)} / US review cities)")
    print(f"{'step':<24} {'users':>7} {'from first':>11} {'to next':>9} {'drop':>7}")
    for step, users, completion_rate, abandonments in parsed:
        from_first = users / base if base else 0
        print(
            f"{step:<24} {users:>7} {percentage(from_first):>11} "
            f"{percentage(completion_rate):>9} {abandonments:>7}"
        )

    if startup:
        print("\n離脱ではない人:")
        for (name, _), sub_report in zip(NOT_DROPOUTS, reports[1:]):
            rows = parse_rows(sub_report)
            print(f"  {name}: {rows[1][1] if len(rows) > 1 else 0}")
    else:
        vocab = parse_rows(reports[1])
        if len(vocab) > 1 and vocab[1][1]:
            _, started, _, closed = vocab[1]
            print(f"\n語彙テスト中に閉じた人: {closed}/{started} ({percentage(closed / started)})"
                  "  ※途中でやめて例文へ進んだ人は含まない")

    sampling = report.get("funnelTable", {}).get("metadata", {}).get(
        "samplingMetadatas", []
    )
    if sampling:
        item = sampling[0]
        print(
            "\n注意: sampled "
            f"{item.get('samplesReadCount')}/{item.get('samplingSpaceSize')} events"
        )


if __name__ == "__main__":
    main()
