"""X の投稿文の検査と、アプリの Tips との文言の一致。

実行: python3 -m unittest scripts.tests.test_study_posts
"""

from __future__ import annotations

import json
import re
import sys
import types
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]

# 検査に GCS は要らないので、google-cloud-storage が無くても読めるようにする。
_google = types.ModuleType("google")
_cloud = types.ModuleType("google.cloud")
_cloud.storage = types.ModuleType("google.cloud.storage")
_google.cloud = _cloud
with mock.patch.dict(sys.modules, {
    "google": _google,
    "google.cloud": _cloud,
    "google.cloud.storage": _cloud.storage,
}), mock.patch.object(sys, "path", [str(ROOT / "tools/x_post"), *sys.path]):
    import pick_study_post

# アプリは段落に分けて絵文字を外すので、空白・絵文字・区切りの記号は比べない。
_IGNORED = re.compile(
    "[\\s\U0001F000-\U0001FAFF\u2300-\u23FF\u2600-\u27BF\uFE0F\u200d\u20E3。、,.:：]"
)


def _normalize(text: str) -> str:
    # 4️⃣ のような囲み数字は絵文字なので、数字ごと外す。
    return _IGNORED.sub("", re.sub("[0-9]\uFE0F?\u20E3", "", text))


def _arb_key(tip_id: str) -> str:
    head, *rest = tip_id.removeprefix("tip_").removeprefix("guide_").split("_")
    return "loadTip_" + head + "".join(w.capitalize() for w in rest)


class StudyPostsTest(unittest.TestCase):
    def test_posts_are_valid(self) -> None:
        self.assertTrue(pick_study_post.load_posts())

    def test_app_tips_match_x(self) -> None:
        # 子音クラスごとの声調変化はガイドの投稿だが、アプリでは Tips にも出す。
        tips = pick_study_post.load_posts("tip") + [
            p for p in pick_study_post.load_posts("guide")
            if p["id"].startswith("guide_tone_shift")
        ]
        for lang, field in (("ja", "text"), ("en", "text_en")):
            arb = json.loads(
                (ROOT / f"lib/l10n/app_{lang}.arb").read_text(encoding="utf-8")
            )
            in_app = {
                k.rsplit("_", 1)[0] for k in arb if k.startswith("loadTip_")
            }
            self.assertEqual(in_app, {_arb_key(t["id"]) for t in tips})
            for tip in tips:
                with self.subTest(lang=lang, tip=tip["id"]):
                    key = _arb_key(tip["id"])
                    app = "".join(
                        arb.get(f"{key}_{part}", "")
                        for part in ("head", "thai", "point")
                    )
                    self.assertEqual(_normalize(app), _normalize(tip[field]))


class DropRecentTest(unittest.TestCase):
    """直近に出した文は選ばない。"""

    NOW = datetime(2026, 12, 31, tzinfo=timezone.utc)
    POSTS = [{"id": i} for i in ("a", "b", "c", "d")]

    def _ids(self, days: dict[str, list[int]]) -> list[str]:
        history = [
            {"key": f"study:{i}:{n}", "posted_at": (self.NOW - timedelta(days=d)).isoformat()}
            for i, ago in days.items()
            for n, d in enumerate(ago)
        ]
        history.append({"key": "0a1b", "posted_at": self.NOW.isoformat()})  # 例文は無関係
        return [p["id"] for p in pick_study_post.drop_recent(self.POSTS, history, self.NOW)]

    def test_drops_recent(self) -> None:
        # b は前にも出しているので、新しい方の日付で見る。
        self.assertEqual(self._ids({"a": [1], "b": [60, 5], "c": [31]}), ["c", "d"])

    def test_all_recent_keeps_older_half(self) -> None:
        self.assertEqual(self._ids({"a": [1], "b": [9], "c": [4], "d": [20]}), ["d", "b"])

    def test_empty_history(self) -> None:
        self.assertEqual(self._ids({}), ["a", "b", "c", "d"])


if __name__ == "__main__":
    unittest.main()
