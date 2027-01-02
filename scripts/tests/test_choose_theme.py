"""X の声調の線の動画の枠で、どのテーマも動画で決めた本数を試すことを確かめる。"""

import random
import sys
import unittest
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
with mock.patch.dict(sys.modules, {
    "google": mock.MagicMock(),
    "google.cloud": mock.MagicMock(),
}), mock.patch.object(sys, "path", [str(ROOT / "tools/x_post"), *sys.path]):
    import pick_sentence


def posts(theme: str, count: int, video: str = "") -> list[dict]:
    return [
        {"tweet_id": f"{theme}{video}{i}", "theme": theme, "slot": "1200",
         "weekday": 0, "impressions": 500, "video": video}
        for i in range(count)
    ]


class ChooseThemeTest(unittest.TestCase):
    def choose(self, history: list[dict], scored_min: int) -> tuple[list[str], str]:
        pitch = [h for h in history if h["video"] == "pitch"]
        return pick_sentence.choose_theme(
            pitch, "1200", 0, ["学校", "仕事"], random.Random(1), history, 4, scored_min
        )

    def test_theme_without_enough_videos_comes_first(self):
        for videos in (0, 1):
            history = posts("学校", 4, "pitch") + posts("仕事", 10) + posts("仕事", videos, "pitch")
            order, reason = self.choose(history, 2)
            self.assertEqual(order[0], "仕事")
            self.assertIn("探索", reason)

    def test_exploration_ends_at_the_minimum(self):
        history = posts("学校", 4, "pitch") + posts("仕事", 10) + posts("仕事", 2, "pitch")
        self.assertNotIn("探索", self.choose(history, 2)[1])

    def test_old_posts_count_without_minimum(self):
        history = posts("学校", 4, "pitch") + posts("仕事", 10)
        self.assertNotIn("探索", self.choose(history, 0)[1])


if __name__ == "__main__":
    unittest.main()
