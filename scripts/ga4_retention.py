"""prod GA4 コホートリテンション（真のN日/N週リテンション）

first_open を起点に、N日後/N週後に実際に戻ってきた割合を出す。
Firestore版（prod_analytics.py）の「生存期間>=N日」とは定義が違うので注意。

既定で App Store 審査の端末（米国の REVIEW_CITIES）と country=(not set)（Play のプレリリースレポート端末）を除外する。
審査端末は日本の新規の半分ほど入るが全員セッション1回で、含めると全コホートが希釈され定着の変化を読み違える。
米国のそれ以外の都市は英語版の実ユーザーなので残す。

usage:
  uv run python scripts/ga4_retention.py [weekly|daily]       # default weekly、審査端末・bot 除外
  uv run python scripts/ga4_retention.py weekly --all         # 除外なし（全世界・bot込み）
  uv run python scripts/ga4_retention.py weekly --only=Japan  # 指定国のみ
  uv run python scripts/ga4_retention.py weekly --exclude="United States,India"
  # 認証は SA インパーソネーション（project_ga4_data_api 参照）
"""

import subprocess
import sys
import json
from datetime import date, timedelta
from collections import defaultdict

PROP = "534357716"  # thai-memo-prod GA4
SA = "ga4-analytics@thai-memo-prod.iam.gserviceaccount.com"

# GA4 の country 値は英語表記。
EXCLUDE_COUNTRIES: list[str] = []
# App Store 審査の端末が出てくる米国の都市（2026-11 時点の直近90日で米国新規127人中約105人、
# 全員セッション1回、実在しない機種 iPhone99,7 を含む）。他国の同名都市を巻き込まないよう米国に限る。
# 審査端末の場所が変わると古くなるので、米国でセッション1回の新規が増えていないかときどき見る。
REVIEW_CITIES = ["Cupertino", "Santa Clara", "Saratoga", "San Jose", "Sunnyvale", "Los Gatos",
                 "Mountain View", "Los Altos", "Los Altos Hills", "Los Angeles"]
# Play のプレリリースレポート（Firebase Test Lab）の端末は country が (not set) になり、
# 再訪は0。2026-10 の Android 公開後はコホートの半分近くを占めるので、--all 以外では常に外す。
BOT_COUNTRIES = ["(not set)"]

args = sys.argv[1:]
MODE = next((a for a in args if not a.startswith("-")), "weekly")
only: list[str] = []
exclude: list[str] = EXCLUDE_COUNTRIES
for a in args:
    if a == "--all":
        exclude = []
    elif a.startswith("--only="):
        only = [c.strip() for c in a.split("=", 1)[1].split(",") if c.strip()]
        exclude = []
    elif a.startswith("--exclude="):
        exclude = [c.strip() for c in a.split("=", 1)[1].split(",") if c.strip()]
if "--all" not in args and not only:
    exclude = exclude + BOT_COUNTRIES


def review_filter() -> dict:
    """米国の REVIEW_CITIES（審査端末）を除く。"""
    return {"notExpression": {"andGroup": {"expressions": [
        {"filter": {"fieldName": "country", "stringFilter": {"value": "United States"}}},
        {"filter": {"fieldName": "city", "inListFilter": {"values": REVIEW_CITIES}}},
    ]}}}


def country_filter() -> dict | None:
    """only 指定があればそれだけ、なければ exclude を除いた全世界。--all 以外は審査端末も除く。"""
    exprs = []
    if only:
        exprs.append({"filter": {"fieldName": "country",
                                 "inListFilter": {"values": only}}})
    elif exclude:
        exprs.append({"notExpression": {
            "filter": {"fieldName": "country",
                       "inListFilter": {"values": exclude}}}})
    if "--all" not in args:
        exprs.append(review_filter())
    if not exprs:
        return None
    return exprs[0] if len(exprs) == 1 else {"andGroup": {"expressions": exprs}}


def is_complete(end: str, nth: int, span: int) -> bool:
    """cohortNth は各ユーザーの初回日起点なので、コホート最終日に入った人の
    nth 期間が昨日までに終わっていれば確定（今日の分は GA4 に揃っていない）。"""
    last_day = date.fromisoformat(end) + timedelta(days=span * nth + span - 1)
    return last_day < date.today()


def scope_label() -> str:
    if only:
        return "only " + "+".join(only) + " excl 審査端末"
    if exclude:
        return "excl " + "+".join(exclude) + "+審査端末"
    return "全世界"


def token() -> str:
    out = subprocess.run(
        ["gcloud", "auth", "print-access-token",
         f"--impersonate-service-account={SA}",
         "--scopes=https://www.googleapis.com/auth/analytics.readonly"],
        capture_output=True, text=True,
    )
    if out.returncode != 0 or len(out.stdout.strip()) < 50:
        sys.exit(f"token error: {out.stderr[:300]}")
    return out.stdout.strip()


def post(tok: str, body: dict) -> dict:
    url = f"https://analyticsdata.googleapis.com/v1beta/properties/{PROP}:runReport"
    out = subprocess.run(
        ["curl", "-s", url,
         "-H", f"Authorization: Bearer {tok}",
         "-H", "Content-Type: application/json",
         "-d", json.dumps(body)],
        capture_output=True, text=True,
    )
    d = json.loads(out.stdout)
    if "error" in d:
        sys.exit(json.dumps(d["error"], ensure_ascii=False)[:500])
    return d


def cohort_body(granularity: str, n: int, span: int) -> dict:
    """GA4 は cohort の startDate に YYYY-MM-DD しか受け付けない。
    さらに WEEKLY は日曜始まり・土曜終わりの週境界に揃える必要がある。"""
    unit = "Week" if granularity == "WEEKLY" else "Day"
    today = date.today()
    cohorts = []
    if granularity == "WEEKLY":
        # 直近の日曜（今週の開始）
        cur_sun = today - timedelta(days=(today.weekday() + 1) % 7)
        for i in range(n, 0, -1):
            s = cur_sun - timedelta(weeks=i - 1)
            e = s + timedelta(days=6)
            cohorts.append({
                "name": f"c{n - i}",
                "dimension": "firstSessionDate",
                "dateRange": {"startDate": s.isoformat(), "endDate": e.isoformat()},
            })
    else:
        for i in range(n, 0, -1):
            s = today - timedelta(days=i)
            cohorts.append({
                "name": f"c{n - i}",
                "dimension": "firstSessionDate",
                "dateRange": {"startDate": s.isoformat(), "endDate": s.isoformat()},
            })
    body = {
        "cohortSpec": {
            "cohorts": cohorts,
            "cohortsRange": {"granularity": granularity, "startOffset": 0,
                             "endOffset": 8 if granularity == "WEEKLY" else 14},
        },
        "dimensions": [{"name": "cohort"}, {"name": f"cohortNth{unit}"}],
        "metrics": [{"name": "cohortActiveUsers"}],
    }
    f = country_filter()
    if f:
        body["dimensionFilter"] = f
    return body


def daily_new_users(days: int = 14, tok: str | None = None) -> dict[str, dict[str, int]]:
    """直近 days 日（今日を含む）の日別・OS別 newUsers（インストール単位）。{YYYY-MM-DD: {"iOS": n, "Android": n}}。
    匿名ユーザーが dailyBatch で消えて戻ると Auth では新しい uid になるが、GA4 では returning のまま。"""
    start = (date.today() - timedelta(days=days - 1)).isoformat()
    body = {"dateRanges": [{"startDate": start, "endDate": "today"}],
            "dimensions": [{"name": "date"}, {"name": "platform"}], "metrics": [{"name": "newUsers"}],
            "limit": 1000}
    f = country_filter()
    if f:
        body["dimensionFilter"] = f
    d = post(tok or token(), body)
    out: dict[str, dict[str, int]] = {}
    for r in d.get("rows", []):
        v, plat = r["dimensionValues"][0]["value"], r["dimensionValues"][1]["value"]
        day = out.setdefault(f"{v[:4]}-{v[4:6]}-{v[6:]}", {})
        day[plat] = day.get(plat, 0) + int(r["metricValues"][0]["value"])
    return out


def main():
    tok = token()
    if MODE == "weekly":
        n, gran, span, label = 10, "WEEKLY", 7, "W"
    else:
        n, gran, span, label = 21, "DAILY", 1, "D"

    body = cohort_body(gran, n, span)
    # cohort名 -> 実日付レンジを控えておく
    ranges = {c["name"]: (c["dateRange"]["startDate"], c["dateRange"]["endDate"])
              for c in body["cohortSpec"]["cohorts"]}
    d = post(tok, body)

    t: dict[str, dict[int, int]] = defaultdict(dict)
    for r in d.get("rows", []):
        cn = r["dimensionValues"][0]["value"]
        nth = int(r["dimensionValues"][1]["value"].split("_")[-1])
        t[cn][nth] = int(r["metricValues"][0]["value"])

    maxn = body["cohortSpec"]["cohortsRange"]["endOffset"]
    cols = list(range(0, maxn + 1))
    print(f"=== GA4 Cohort Retention ({gran}, first_open 起点) / {scope_label()} ===")
    print(f"{'cohort':>16} {'N':>5} " + " ".join(f"{label}{i:<4d}" for i in cols))
    for cn in sorted(t, key=lambda x: int(x[1:])):
        row = t[cn]
        base = row.get(0, 0)
        if base == 0:
            continue
        s, e = ranges[cn]
        cells = []
        for i in cols:
            if i == 0:
                cells.append("100% ")
            elif not is_complete(e, i, span):
                cells.append("  -  ")
            else:
                cells.append(f"{row.get(i, 0) / base * 100:3.0f}% ")
        print(f"{s.replace('daysAgo', 'd'):>16} {base:5d} " + " ".join(cells))
    print("\n注: 列は起点からの経過(週/日)。空欄は未確定期間（コホート全員の該当期間が終わっていない）。N<10 はノイズ。")


if __name__ == "__main__":
    main()
