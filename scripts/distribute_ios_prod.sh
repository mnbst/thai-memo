#!/usr/bin/env bash
# =============================================================================
# distribute_ios_prod.sh
# iOS 本番版を手元の Mac でビルドし、TestFlight へ上げる。
#
#   scripts/distribute_ios_prod.sh 1.4.53              # ビルドしてアップロード
#   scripts/distribute_ios_prod.sh 1.4.53 --no-upload  # ビルドと署名だけ確かめる
#
# 必ず origin/main を取り出した worktree からビルドする。作業ブランチからは出せない。
# 先に main へマージしておく。審査への提出はしない。
#
# 前提: Xcode に本番の署名、gcloud と firebase のログイン、python3 の PyJWT と
# cryptography。
# =============================================================================
set -euo pipefail

project=thai-memo-prod
firebase_app=1:219961294368:ios:88e70ed652a72f10b70645
bundle=com.thaimemo.thaiMemo

usage() { echo "usage: $0 <版（1.4.53 の形）> [--no-upload]" >&2; exit 1; }
version="${1:-}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || usage
upload=1
case "${2:-}" in
  "") ;;
  --no-upload) upload=0 ;;
  *) usage ;;
esac

repo="$(git rev-parse --show-toplevel)"
git -C "$repo" fetch -q origin main
tmp="$(mktemp -d)"
chmod 700 "$tmp"
src="$tmp/thai-memo"
trap 'cd "$repo"; git -C "$repo" worktree remove --force "$src" 2>/dev/null || true; rm -rf "$tmp"' EXIT
git -C "$repo" worktree add -q --detach "$src" origin/main
cd "$src"

# Flutter は CI と同じ版で出す。
want="$(sed -n 's/.*flutter-version: "\(.*\)"/\1/p' .github/workflows/distribute-prod.yml)"
have="$(flutter --version --machine | python3 -c 'import json,sys; print(json.load(sys.stdin)["frameworkVersion"])')"
[ "$want" = "$have" ] || { echo "Flutter の版が違う（CI: $want / 手元: $have）" >&2; exit 1; }

# App Store Connect の鍵。値は表示しない。
secret() { gcloud secrets versions access latest --secret="$1" --project="$project"; }
key_id="$(secret appstore-key-id | tr -d '[:space:]')"
issuer="$(secret appstore-issuer-id | tr -d '[:space:]')"
key_file="$tmp/AuthKey_$key_id.p8"
(umask 077; secret appstore-connect-key > "$key_file")

# ビルド番号は、上がっているものの最大＋1。
number="$(KEY_ID="$key_id" ISSUER="$issuer" KEY_FILE="$key_file" BUNDLE="$bundle" python3 - <<'PY'
import json, os, subprocess, sys, time
import jwt

now = int(time.time())
tok = jwt.encode(
    {"iss": os.environ["ISSUER"], "iat": now, "exp": now + 600, "aud": "appstoreconnect-v1"},
    open(os.environ["KEY_FILE"]).read(), algorithm="ES256",
    headers={"kid": os.environ["KEY_ID"]})


def get(path):
    # 手元の Python は証明書ストアを持たないことがあるので curl を使う。
    # トークンがプロセス一覧に出ないよう、ヘッダーは標準入力から渡す。
    out = subprocess.run(
        ["curl", "-gsS", "-H", "@-", "https://api.appstoreconnect.apple.com/v1/" + path],
        input=f"Authorization: Bearer {tok}", capture_output=True, text=True, check=True)
    data = json.loads(out.stdout)
    if "errors" in data:
        sys.exit("App Store Connect: " + data["errors"][0].get("detail", "unknown"))
    return data["data"]


apps = [a for a in get("apps?filter[bundleId]=" + os.environ["BUNDLE"])
        if a["attributes"]["bundleId"] == os.environ["BUNDLE"]]
if not apps:
    sys.exit("App Store Connect にアプリが無い: " + os.environ["BUNDLE"])
builds = get(f"builds?filter[app]={apps[0]['id']}&sort=-uploadedDate&limit=50")
# 「148.1」のような番号もあるので、整数の部分だけを見る。
print(max(int(b["attributes"]["version"].split(".")[0]) for b in builds) + 1)
PY
)"
echo "build $version ($number) from origin/main $(git log --oneline -1)"

firebase apps:sdkconfig IOS "$firebase_app" --project "$project" \
  --out ios/Runner/GoogleService-Info.plist >/dev/null
[ "$(plutil -extract BUNDLE_ID raw ios/Runner/GoogleService-Info.plist)" = "$bundle" ]

flutter pub get >/dev/null
flutter build ipa --dart-define=ENV=prod --build-name="$version" \
  --build-number="$number" --export-method=app-store
ipa="$(ls build/ios/ipa/*.ipa)"

# 上げる前に、中身が本番で、版と番号が合っているか確かめる。
unzip -q "$ipa" 'Payload/Runner.app/*' -d "$tmp/ipa"
app="$tmp/ipa/Payload/Runner.app"
codesign --verify --deep --strict "$app"
[ "$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")" = "$bundle" ]
[ "$(plutil -extract CFBundleShortVersionString raw "$app/Info.plist")" = "$version" ]
[ "$(plutil -extract CFBundleVersion raw "$app/Info.plist")" = "$number" ]
[ "$(plutil -extract PROJECT_ID raw "$app/GoogleService-Info.plist")" = "$project" ]
echo "OK: $version ($number)"

if [ "$upload" = 0 ]; then
  echo "--no-upload なのでアップロードしない"
  exit 0
fi

xcrun altool --upload-app --type ios --file "$ipa" \
  --api-key "$key_id" --api-issuer "$issuer" --p8-file-path "$key_file" 2>&1 |
  sed "s/$key_id/<key>/g; s/$issuer/<issuer>/g"

# Crashlytics がスタックトレースを読めるよう dSYM を送る。失敗しても配信は済んでいる。
for f in build/ios/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/upload-symbols \
    ios/Pods/FirebaseCrashlytics/upload-symbols; do
  if [ -x "$f" ]; then
    "$f" -gsp ios/Runner/GoogleService-Info.plist -p ios \
      build/ios/archive/Runner.xcarchive/dSYMs >/dev/null || echo "dSYM を送れなかった" >&2
    exit 0
  fi
done
echo "upload-symbols が見つからず、dSYM を送れなかった" >&2
