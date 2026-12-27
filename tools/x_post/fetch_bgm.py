"""動画に敷く BGM を GCS（gs://<project>-uvm-data/x_post/bgm/）から1曲取ってくる。

音源は YouTube オーディオ ライブラリの「帰属表示が不要」の曲（2026-12-04 に入れ替え。旧 OpenTracks の曲は x_post/bgm_old/）。ライセンス上、音源ファイルを
公開の場所（このリポジトリ）に置けないので、非公開のバケットに置いて動画を作るときだけ取る。
曲を足すときは同じ場所に mp3 を置く（ファイル名は英数字）。クレジットの要る曲は
メタデータ credit に表記を入れておくと、<out の場所>/bgm_credit.txt に書き出し、post_to_youtube.py が説明欄に足す。

曲は種（日付と枠）から決める。同じ日の枠で偏らないよう、種のハッシュで選ぶ。
--prefix x_post/bgm_pop/ --rotate は例文の動画用のポップな曲。順番をまぜて
全曲を一巡させ、同じ曲がなるべく続かないようにする。

取れなくても動画は作る（BGM なしになるだけ）ので、失敗しても終了コードは 0。

  python tools/x_post/fetch_bgm.py --project thai-memo-prod --seed 2026-11-19-1900 --out build/x_post/bgm.mp3
"""

from __future__ import annotations

import argparse
import hashlib
import random
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

from google.cloud import storage

PREFIX = "x_post/bgm/"
JST = timezone(timedelta(hours=9))
# 例文の動画は3〜4日おき（terraform/prod.tfvars の youtube_post_slots）。日ごとに進めると曲が偏る。
ROTATE_DAYS = 3


def rotate(count: int, day: int) -> int:
    """day 番目の曲の番号。一巡ごとに順番をまぜ、巡の変わり目でも同じ曲を続けない。"""
    last = None
    cycle, pos = divmod(day, count)
    for c in (cycle - 1, cycle):
        order = list(range(count))
        random.Random(c).shuffle(order)
        # 前の巡の最後は、まぜ直しの入れ替えでは動かない（3曲以上なら先頭と2番目だけ替える）。
        if count > 2 and order[0] == last:
            order[0], order[1] = order[1], order[0]
        last = order[-1]
    return order[pos]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True)
    parser.add_argument("--seed", required=True)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--prefix", default=PREFIX)
    parser.add_argument("--rotate", action="store_true", help="--seed を使わず、日本時間の日付で一巡させる")
    args = parser.parse_args()
    credit_file = args.out.parent / "bgm_credit.txt"
    credit_file.unlink(missing_ok=True)

    try:
        bucket = storage.Client(project=args.project).bucket(f"{args.project}-uvm-data")
        blobs = sorted(
            (b for b in bucket.list_blobs(prefix=args.prefix) if b.name.endswith(".mp3")),
            key=lambda b: b.name,
        )
        if not blobs:
            print("BGM が置かれていないので付けない", file=sys.stderr)
            return 0
        index = int(hashlib.sha256(args.seed.encode()).hexdigest(), 16)
        blob = blobs[rotate(len(blobs), datetime.now(JST).date().toordinal() // ROTATE_DAYS) if args.rotate
                     else index % len(blobs)]
        args.out.parent.mkdir(parents=True, exist_ok=True)
        blob.download_to_filename(str(args.out))
        credit = (blob.metadata or {}).get("credit")
        if credit:
            credit_file.write_text(credit, encoding="utf-8")
        print(f"BGM: {blob.name.removeprefix(args.prefix)}")
    except Exception as error:  # noqa: BLE001 BGM は無くても投稿を止めない
        print(f"BGM を取れなかったので付けない: {error}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
