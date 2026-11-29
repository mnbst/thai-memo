"""TikTok（@daily_thai4）へ投稿するための鍵を作り、Secret Manager に入れる。

TikTok for Developers のアプリ（Login Kit と Content Posting API の Direct Post を有効、
スコープ user.info.basic・video.publish）で、投稿するアカウントが1回だけ許可する。

  uv run --with google-cloud-secret-manager --with requests \\
    python tools/x_post/issue_tiktok_token.py --project thai-memo-prod

1. Client key と Client secret を聞かれるので貼る（画面には出さない）。
2. 出てきた URL をブラウザで開き、@daily_thai4 で「許可」を押す。
3. 戻り先（Redirect URI）に飛んだら、アドレスバーの URL を丸ごと貼る。
4. client_key・client_secret・refresh_token を1つの JSON にして secret `tiktok-upload`
   に新しい版として足す。トークンは画面にもファイルにも出さない。
"""

from __future__ import annotations

import argparse
import getpass
import json
import secrets
from urllib.parse import parse_qs, urlencode, urlparse

import requests
from google.cloud import secretmanager

AUTH_URL = "https://www.tiktok.com/v2/auth/authorize/"
TOKEN_URL = "https://open.tiktokapis.com/v2/oauth/token/"
USER_URL = "https://open.tiktokapis.com/v2/user/info/"
SCOPES = "user.info.basic,video.publish"
SECRET = "tiktok-upload"
# TikTok のアプリに登録した Redirect URI と同じにする。
DEFAULT_REDIRECT = "https://thai-memo-prod.web.app/"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True)
    parser.add_argument("--redirect-uri", default=DEFAULT_REDIRECT)
    args = parser.parse_args()

    client_key = getpass.getpass("Client key: ").strip()
    client_secret = getpass.getpass("Client secret: ").strip()
    state = secrets.token_urlsafe(16)
    url = AUTH_URL + "?" + urlencode({
        "client_key": client_key,
        "scope": SCOPES,
        "response_type": "code",
        "redirect_uri": args.redirect_uri,
        "state": state,
    })
    print(f"\nこの URL を開いて @daily_thai4 で許可する:\n{url}\n")
    returned = input("戻り先の URL を貼る: ").strip()
    query = parse_qs(urlparse(returned).query)
    if query.get("state", [""])[0] != state:
        print("state が合わない。もう一度やり直す")
        return 1
    if "code" not in query:
        print(f"許可されなかった: {query.get('error_description') or query}")
        return 1

    response = requests.post(
        TOKEN_URL,
        headers={"Content-Type": "application/x-www-form-urlencoded"},
        data={
            "client_key": client_key,
            "client_secret": client_secret,
            "code": query["code"][0],
            "grant_type": "authorization_code",
            "redirect_uri": args.redirect_uri,
        },
        timeout=30,
    )
    response.raise_for_status()
    tokens = response.json()
    if "refresh_token" not in tokens:
        print(f"トークンが返らなかった: {tokens.get('error_description') or tokens.get('error')}")
        return 1
    missing = set(SCOPES.split(",")) - set(tokens.get("scope", "").split(","))
    if missing:
        print(f"許可されていない権限がある: {', '.join(sorted(missing))}")
        return 1

    # 違うアカウントで許可していないか、名前を出して確かめる。
    user = requests.get(
        USER_URL,
        headers={"Authorization": f"Bearer {tokens['access_token']}"},
        params={"fields": "display_name"},
        timeout=30,
    ).json().get("data", {}).get("user", {})
    print(f"アカウント: {user.get('display_name')}")

    payload = json.dumps({
        "client_key": client_key,
        "client_secret": client_secret,
        "refresh_token": tokens["refresh_token"],
        "open_id": tokens.get("open_id", ""),
    }).encode()
    secretmanager.SecretManagerServiceClient().add_secret_version(
        request={
            "parent": f"projects/{args.project}/secrets/{SECRET}",
            "payload": {"data": payload},
        }
    )
    print(f"{SECRET} に新しい版を足した")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
