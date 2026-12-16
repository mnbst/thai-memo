"""投稿の枠を先に押さえて、同じ枠の二重投稿を防ぐ（YouTube と TikTok 用の Drive）。

Cloud Scheduler はまれに同じジョブを2回起動する（2026-12-09 に X で発生）。記録は投稿の
あとに書くので、記録に失敗したまま再実行しても二重になる。そこで投稿の直前に
gs://<project>-uvm-data/x_post/claims/<枠>.json を「まだ無いときだけ」作り、作れた方だけが出す。
投稿できなかったと分かったときは release で戻し、再実行できるようにする。
"""

from __future__ import annotations

from datetime import datetime, timezone

from google.api_core.exceptions import PreconditionFailed
from google.cloud import storage


def _blob(project: str, name: str) -> storage.Blob:
    bucket = storage.Client(project=project).bucket(f"{project}-uvm-data")
    return bucket.blob(f"x_post/claims/{name}.json")


def claim(project: str, name: str) -> bool:
    """枠を押さえる。ほかの実行が先に押さえていれば False。"""
    try:
        # 既定ではやり直さない。応答だけ落ちたときに自分の印で弾かれないようにする。
        _blob(project, name).upload_from_string(
            f'{{"claimed_at": "{datetime.now(timezone.utc).isoformat()}"}}',
            content_type="application/json",
            if_generation_match=0,
            retry=None,
        )
        return True
    except PreconditionFailed:
        print(f"この枠は投稿済みか投稿中なので出さない: {name}"
              f"（出し直すなら x_post/claims/{name}.json を消す）")
        return False


def release(project: str, name: str) -> None:
    """投稿できなかった枠を戻す。"""
    _blob(project, name).delete()
