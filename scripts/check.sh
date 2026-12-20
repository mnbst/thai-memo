#!/usr/bin/env bash
# 解析とテストを手元で回す。シークレットは使わない。
#   scripts/check.sh          全部
#   scripts/check.sh go js    指定した分だけ（app / go / js / tools）
# GitHub で回すときは check.yml を手動で起動する（中身はこのスクリプト）。
set -euo pipefail
cd "$(dirname "$0")/.."

check_app() {
  flutter pub get
  flutter analyze
  flutter test
}

check_go() {
  cd functions/go
  go vet ./...
  go test ./...
}

check_js() {
  cd functions/javascript
  [ -d node_modules ] || npm ci
  npm run lint
  npm run build
  npm test
}

check_tools() {
  python3 -m compileall -q scripts tools
  python3 -m unittest scripts.tests.test_ga4_schema scripts.tests.test_study_posts
  git ls-files '*.sh' | xargs -n1 bash -n
}

[ $# -gt 0 ] || set -- app go js tools
for name in "$@"; do
  case "$name" in
    app | go | js | tools) ;;
    *) echo "知らないチェック: $name（app / go / js / tools）" >&2; exit 2 ;;
  esac
done

# 互いに独立なので並列に回す。1つ落ちても残りを待ち、出力は混ざらないよう終わってから順に出す。
logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT
pids=()
for name in "$@"; do
  (set -e; "check_$name") >"$logs/$name" 2>&1 &
  pids+=($!)
done

failed=()
i=0
for name in "$@"; do
  code=0
  wait "${pids[$i]}" || code=$?
  i=$((i + 1))
  echo "== $name"
  cat "$logs/$name"
  [ "$code" -eq 0 ] || failed+=("$name")
done

if [ ${#failed[@]} -gt 0 ]; then
  echo "失敗: ${failed[*]}" >&2
  exit 1
fi
echo "全部通った: $*"
