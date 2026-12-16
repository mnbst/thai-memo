#!/usr/bin/env bash
# モックをシミュレーターで起動し、lib/ と test/screenshots/ の .dart を保存するたびに
# ホットリロードする（アプリは再起動せず、いまの画面のまま変わる）。
#
#   scripts/run_mock.sh test/screenshots/first_run_flow_mock_app.dart [flutter run の引数...]
#
# main() や --dart-define を変えたときだけは起動し直す。Ctrl-C で終わる。
set -euo pipefail
cd "$(dirname "$0")/.."

target=${1:?モックのファイルを渡してください}
shift
tmp=$(mktemp -d)
pid_file="$tmp/flutter.pid"
stamp="$tmp/stamp"
touch "$stamp"

watch() {
  while sleep 1; do
    [ -s "$pid_file" ] || continue
    if [ -n "$(find lib test/screenshots -name '*.dart' -newer "$stamp" -print -quit)" ]; then
      touch "$stamp"
      # SIGUSR1 = ホットリロード（flutter run が受ける）
      kill -USR1 "$(cat "$pid_file")" 2>/dev/null || true
    fi
  done
}
watch &
watcher=$!
trap 'kill "$watcher" 2>/dev/null || true; rm -rf "$tmp"' EXIT

flutter run --no-pub --pid-file "$pid_file" -t "$target" "$@"
