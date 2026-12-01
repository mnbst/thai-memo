"""課金導線の文言の差し替え（Firestore app_copy/paywall）を見る・書く。

アプリ（lib/services/remote_copy.dart）はこの doc を読み、無いキーは ARB の文言で出す。
端末は1日キャッシュするので、書き換えが全員に届くまで最大1日かかる。

usage:
  uv run --with firebase-admin python scripts/paywall_copy.py show <env>
  uv run --with firebase-admin python scripts/paywall_copy.py set <env> <file.json> [--dry-run]
  uv run --with firebase-admin python scripts/paywall_copy.py clear <env>   # 差し替えをやめる

<env> は tester / prod。<file.json> の形:
  {
    "version": "2026-12-01a",            // 必須。paywall_view の copy_version に載る
    "texts":   {"ja": {"paywallTitle": "…"}},
    "sources": {"sentence_quota_error": {"ja": {"paywallLead": "…"}}}
  }
キーは ARB のキー名（app_ja.arb）。paywallLead だけはサーバー専用で、ペイウォール
見出しの上に入口ごとの一言を出す。差し込み（{days} など）は ARB と同じ名前を使う。
ARB に無い差し込みを書くと、その文言は使われず ARB の文言が出る。
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

PROJECTS = {"tester": "thai-memo-67139", "prod": "thai-memo-prod"}
ARB = Path(__file__).resolve().parents[1] / "lib" / "l10n" / "app_ja.arb"
SERVER_ONLY = {"paywallLead": set()}
# アプリが差し替える文言（remote_copy の呼び出し元）。規約・自動更新・解約の説明は
# ストア審査の都合で差し替えないので、ここに無い。
REMOTE_KEYS = {
    "paywallTitle", "paywallTrialBadge", "paywallTrialHeadline", "paywallTrialCta",
    "paywallPurchaseCta", "paywallLeadScoreUp", "paywallLeadFirstSet",
    "quotaUpsellTitle", "quotaUpsellTitleMidSet", "quotaUpsellBody", "quotaUpsellCta",
    "vocabCapSheetTitle", "vocabCapSheetBody", "vocabCapSheetFeatureCap",
    "vocabCapSheetFeatureUnlimited", "vocabCapSheetFeatureTopic", "vocabCapSheetCta",
    "vocabCapTestedTitle", "vocabCapTestedBody", "vocabCapTestedFeatureGrow",
    "vocabCapTestedFeatureLevel", "vocabCapTestedCta",
    "pronunciationCapTitle", "pronunciationCapBody", "pronunciationCapCta",
    "premiumHint1Title", "premiumHint1Body",
}
LANGS = {"ja", "en", "ko"}
PLACEHOLDER = re.compile(r"\{(\w+)\}")


def arb_placeholders() -> dict[str, set[str]]:
    arb = json.loads(ARB.read_text(encoding="utf-8"))
    out = {k: set(PLACEHOLDER.findall(v)) for k, v in arb.items()
           if not k.startswith("@") and isinstance(v, str)}
    out.update(SERVER_ONLY)
    return out


def validate(doc: dict) -> list[str]:
    errors = []
    if not isinstance(doc.get("version"), str) or not doc["version"]:
        errors.append("version が無い")
    allowed = arb_placeholders()

    def check(where: str, by_lang: dict) -> None:
        for lang, keys in by_lang.items():
            if lang not in LANGS:
                errors.append(f"{where}: 知らない言語 {lang}")
                continue
            for key, text in keys.items():
                if key not in REMOTE_KEYS and key not in SERVER_ONLY:
                    errors.append(f"{where}.{lang}.{key}: アプリが差し替えないキー")
                    continue
                extra = set(PLACEHOLDER.findall(text)) - allowed.get(key, set())
                if extra:
                    errors.append(f"{where}.{lang}.{key}: 使えない差し込み {sorted(extra)}"
                                  f"（使えるのは {sorted(allowed.get(key, set()))}）")

    check("texts", doc.get("texts", {}))
    for source, by_lang in doc.get("sources", {}).items():
        check(f"sources.{source}", by_lang)
    return errors


def ref(env: str):
    import firebase_admin
    from firebase_admin import firestore

    firebase_admin.initialize_app(options={"projectId": PROJECTS[env]})
    return firestore.client().collection("app_copy").document("paywall")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["show", "set", "clear"])
    ap.add_argument("env", choices=list(PROJECTS))
    ap.add_argument("file", nargs="?")
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()

    if a.cmd == "show":
        snap = ref(a.env).get()
        print(json.dumps(snap.to_dict(), ensure_ascii=False, indent=2) if snap.exists
              else "(未設定: すべて ARB の文言)")
        return
    if a.cmd == "clear":
        ref(a.env).delete()
        print("deleted（端末の控えが切れる1日以内に ARB の文言へ戻る）")
        return

    if not a.file:
        sys.exit("set には JSON ファイルが要る")
    doc = json.loads(Path(a.file).read_text(encoding="utf-8"))
    errors = validate(doc)
    if errors:
        sys.exit("\n".join(errors))
    if a.dry_run:
        print("ok（dry-run: 書き込まない）")
        return
    ref(a.env).set(doc)
    print(f"set version={doc['version']}（全端末に届くまで最大1日）")


if __name__ == "__main__":
    main()
