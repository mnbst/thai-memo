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

for weight in Regular Bold; do
  target="$dir/NotoSansJP-$weight.otf"
  if [ -f "$target" ]; then
    continue
  fi
  curl -sfL --retry 2 --retry-delay 5 --retry-all-errors -o "$target" \
    "https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/SubsetOTF/JP/NotoSansJP-$weight.otf"
done
for weight in Regular Bold; do
  target="$dir/NotoSansKR-$weight.otf"
  if [ -f "$target" ]; then
    continue
  fi
  curl -sfL --retry 2 --retry-delay 5 --retry-all-errors -o "$target" \
    "https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/SubsetOTF/KR/NotoSansKR-$weight.otf"
done
