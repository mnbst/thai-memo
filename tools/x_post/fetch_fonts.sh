#!/usr/bin/env bash
# スクリーンショット生成と、語の使い方のショート動画に使う日本語フォントを取ってくる。
# アプリは日本語を端末のシステムフォントに任せているが、flutter_test には
# システムフォントが無いので、ここで明示的に用意する。リポジトリには置かない。
set -euo pipefail

# --emoji: 「こんな時なんて言う？」の動画（Chrome で描く）用に、ランナーへ絵文字のフォントを入れる。
if [ "${1:-}" = "--emoji" ]; then
  fc-list | grep -qi "NotoColorEmoji" || sudo apt-get install -y fonts-noto-color-emoji
fi

# 日本語に加え、韓国語（YouTube の声調の線の動画と Tips のカード）も取る。
dir="$(cd "$(dirname "$0")" && pwd)/fonts"
mkdir -p "$dir"

# 版を固定し、中身をハッシュで確かめる。壊れたファイルは CI のキャッシュに残っていても取り直す。
base="https://raw.githubusercontent.com/notofonts/noto-cjk/f8d157532fbfaeda587e826d4cd5b21a49186f7c/Sans/SubsetOTF"

valid() { echo "$2  $1" | shasum -a 256 -c - > /dev/null 2>&1; }

while read -r path sha; do
  target="$dir/$(basename "$path")"
  if valid "$target" "$sha"; then
    continue
  fi
  curl -sSfL --retry 2 --retry-delay 5 --retry-all-errors -o "$target" "$base/$path"
  if ! valid "$target" "$sha"; then
    echo "フォントの中身が想定と違う: $path" >&2
    rm -f "$target"
    exit 1
  fi
done <<'FONTS'
JP/NotoSansJP-Regular.otf dff723ba59d57d136764a04b9b2d03205544f7cd785a711442d6d2d085ac5073
JP/NotoSansJP-Bold.otf 1b0edfb500b73a4fa8a4fcaae1bbbd403994e08e73e3e0da37e70d3853f42c5f
KR/NotoSansKR-Regular.otf 69975a0ac8472717870aefeab0a4d52739308d90856b9955313b2ad5e0148d68
KR/NotoSansKR-Bold.otf 5a6ceb287ed2fc6cfc6213144ebea68cbd94b20fc9eb873d8486493bf02d9bda
FONTS
