#!/usr/bin/env bash
# GitHub Actions のランナーに ffmpeg を入れる。
# まれに Ubuntu 本体の apt ソース（apt-mirrors.txt）が抜けたランナーに当たり、
# apt-get update が Microsoft のリポジトリだけを読んで「Unable to locate package ffmpeg」で
# 落ちる（2026-12-10）。そのときは Ubuntu 公式のアーカイブをソースに足して入れ直す。
set -euo pipefail

if sudo apt-get update && sudo apt-get install -y ffmpeg; then
  exit 0
fi

echo "ffmpeg を入れられなかった。Ubuntu 公式のアーカイブをソースに足して入れ直す"
codename="$(. /etc/os-release && echo "$VERSION_CODENAME")"
sudo tee /etc/apt/sources.list.d/ubuntu-fallback.sources > /dev/null <<EOF
Types: deb
URIs: http://archive.ubuntu.com/ubuntu
Suites: ${codename} ${codename}-updates
Components: main universe
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: http://security.ubuntu.com/ubuntu
Suites: ${codename}-security
Components: main universe
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
EOF
sudo apt-get update
sudo apt-get install -y ffmpeg
