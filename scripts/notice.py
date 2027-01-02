#!/usr/bin/env python3
"""アプリ内のお知らせ（Firestore の notices）を送る・見る・取り消す。

アプリでは設定タブに赤い点が付き、「お知らせ」の一覧で読める。自動では開かない。

usage:
  python3 scripts/notice.py tester update --version 1.4.53                文面を見るだけ
  python3 scripts/notice.py tester update --version 1.4.53 --send         全員へ送る
  python3 scripts/notice.py prod info --title 日 英 韓 --body 日 英 韓 --send
  python3 scripts/notice.py prod info --uid <uid> ... --title 日 英 韓 --body 日 英 韓 --send
  python3 scripts/notice.py prod list [--uid <uid>]
  python3 scripts/notice.py prod delete <id> [--uid <uid>]                取り消す

種別は update（アップデート）か info（お知らせ）。--title / --body は日・英・韓の順に3つ渡す。
update は、その版より古いアプリの人にだけ赤い点とストアへのリンクが付く（一覧には全員出る）。--title / --body を
省くと定型文になる。info は全員に赤い点が付く。--version は任意（見出しの下に出るだけ）。
--uid を付けると、その人（複数可）にだけ送る。ほかの人からは見えない（1.4.52 以上）。
--platform は ios / android / both（既定は both。全員への update だけ ios）。
"""

import argparse
import functools
import hashlib
import json
import os
import re
import ssl
import subprocess
import urllib.error
import urllib.request
from datetime import datetime, timezone

PROJECTS = {'tester': 'thai-memo-67139', 'prod': 'thai-memo-prod'}
APP_STORE_ID = '6759669680'
# お知らせを読める最初の版。
MIN_VERSION = '1.4.52'

# python.org の Python は macOS の証明書を見ないので、あれば明示して渡す。
_MAC_CERTS = '/etc/ssl/cert.pem'
TLS = ssl.create_default_context(cafile=_MAC_CERTS if os.path.exists(_MAC_CERTS) else None)

LANGS = ('ja', 'en', 'ko')

# アップデートの定型文（日・英・韓）。
UPDATE_TITLE = ['新しいバージョンがあります', 'A new version is available', '새 버전이 나왔어요']
UPDATE_BODY = [
    'アップデートして、新しくなった\nまいにちタイ語を使ってみてください。',
    'Update the app to get the latest features and improvements.',
    '업데이트하고 새로워진 앱을 사용해 보세요.',
]


@functools.cache
def access_token():
    return subprocess.run(['gcloud', 'auth', 'print-access-token'],
                          check=True, capture_output=True, text=True).stdout.strip()


def call(env, path, method='GET', body=None, allow=()):
    """Firestore を呼ぶ。[allow] に入れた失敗（404・409）は止まらずに None を返す。"""
    url = (f'https://firestore.googleapis.com/v1/projects/{PROJECTS[env]}'
           f'/databases/(default)/documents/{path}')
    request = urllib.request.Request(
        url, method=method, data=json.dumps(body).encode() if body else None,
        headers={'Authorization': f'Bearer {access_token()}', 'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(request, timeout=30, context=TLS) as response:
            return json.load(response)
    except urllib.error.HTTPError as e:
        if e.code in allow:
            return None
        if e.code == 409:
            raise SystemExit('同じ内容のお知らせがもう配信されています（list で確認できます）')
        raise SystemExit(f'Firestore エラー {e.code}: {e.read().decode()[:300]}')


def text_map(texts):
    return {'mapValue': {'fields': {
        lang: {'stringValue': text} for lang, text in zip(LANGS, texts)}}}


def build_fields(kind, title, body, version, platforms, now):
    fields = {
        'kind': {'stringValue': kind},
        'platforms': {'arrayValue': {'values': [{'stringValue': p} for p in platforms]}},
        'published_at': {'timestampValue': now.strftime('%Y-%m-%dT%H:%M:%S.%fZ')},
        'title': text_map(title),
        'body': text_map(body),
    }
    if version:
        fields['version'] = {'stringValue': version}
    return fields


def notice_id(kind, title, body, version, platforms, uid=None):
    """内容（と宛先）から決まる id。送信が途中で切れてやり直しても、二重に配信されない。"""
    parts = [kind, title, body, version, platforms] + ([uid] if uid else [])
    content = json.dumps(parts, ensure_ascii=False)
    return hashlib.sha256(content.encode()).hexdigest()[:20]


def parent(uid):
    """置き場所。全員宛ては notices、1人宛てはその人の下。"""
    return f'users/{uid}/notices' if uid else 'notices'


def uid_arg(value):
    if not re.fullmatch(r'[A-Za-z0-9]{1,128}', value):
        raise argparse.ArgumentTypeError('ユーザー ID が正しくありません')
    return value


def show_recipients(env, uids, platforms):
    """宛先の OS と版を見せる。居ない人や、OS の指定から外れる人がいれば止まる。"""
    missing, unreachable = [], []
    for uid in uids:
        doc = call(env, f'users/{uid}?mask.fieldPaths=platform&mask.fieldPaths=app_version',
                   allow=(404,))
        if doc is None:
            missing.append(uid)
            continue
        f = doc.get('fields', {})
        os_name = f.get('platform', {}).get('stringValue', 'OS 不明')
        version = f.get('app_version', {}).get('stringValue')
        if os_name.lower() in ('ios', 'android') and os_name.lower() not in platforms:
            unreachable.append(uid)
        known = version and re.fullmatch(r'\d+(\.\d+)*', version)
        # tester の版は本番と番号がずれるので、本番だけ見る。
        note = '' if env != 'prod' or known and version_key(version) >= version_key(MIN_VERSION) else (
            f'（{MIN_VERSION} に上げるまで見えない）' if known else '（版が不明）')
        print(f'  {uid} {os_name} {version or "-"}{note}')
    if missing:
        raise SystemExit(f'{env} にいないユーザーです: {", ".join(missing)}')
    if unreachable:
        raise SystemExit(f'--platform の指定から外れるので届きません: {", ".join(unreachable)}')


def version_key(version):
    return [int(part) for part in version.split('.')]


def app_store_version():
    url = f'https://itunes.apple.com/lookup?id={APP_STORE_ID}&country=jp'
    with urllib.request.urlopen(url, timeout=30, context=TLS) as response:
        results = json.load(response)['results']
    return results[0]['version'] if results else None


def send_notice(args):
    update = args.kind == 'update'
    # シェルの引数で改行を書けるように、\\n を改行にする。
    title = [t.replace('\\n', '\n') for t in args.title or (UPDATE_TITLE if update else [])]
    body = [t.replace('\\n', '\n') for t in args.body or (UPDATE_BODY if update else [])]
    if not all(title) or not all(body) or not title or not body:
        raise SystemExit('--title と --body を日・英・韓の順に3つずつ指定してください')
    if update and not args.version:
        raise SystemExit('update には --version が必要です')
    if args.version and not re.fullmatch(r'\d+\.\d+\.\d+', args.version):
        raise SystemExit('版は 1.4.53 の形で指定してください')
    uids = list(dict.fromkeys(args.uid or []))
    platform = args.platform or ('ios' if update and not uids else 'both')
    platforms = ['ios', 'android'] if platform == 'both' else [platform]

    audience = f'{args.version} より古いアプリ' if update else '全員'
    if uids:
        audience = f'指定した{len(uids)}人だけ'
    print(f'送り先: {args.env} / {", ".join(platforms)} / {audience}')
    if uids:
        show_recipients(args.env, uids, platforms)
    print(f'種別: {"アップデート" if update else "お知らせ"} / バージョン: {args.version or "なし"}')
    for lang, t, b in zip(LANGS, title, body):
        print(f'\n[{lang}] {t}\n{b}')
    # まだストアに無い版を案内すると、押しても更新できない。
    if update and args.env == 'prod' and 'ios' in platforms:
        live = app_store_version()
        print(f'\nApp Store で公開中の版: {live}')
        if live is None or version_key(live) < version_key(args.version):
            raise SystemExit(f'{args.version} はまだ公開されていないので送れません')
    if update and args.env == 'prod' and 'android' in platforms:
        print(f'\n注意: Google Play で {args.version} が公開済みかは自動で確かめていません')
    if not args.send:
        print('\nまだ送っていません。送るときは --send を付けてください。')
        return
    fields = build_fields(args.kind, title, body, args.version, platforms,
                          datetime.now(timezone.utc))
    if not uids:
        doc_id = notice_id(args.kind, title, body, args.version, platforms)
        call(args.env, f'notices?documentId={doc_id}', 'POST', {'fields': fields})
        print(f'\n送りました: {doc_id}')
        return
    failed = []
    print()
    for uid in uids:
        doc_id = notice_id(args.kind, title, body, args.version, platforms, uid)
        try:
            sent = call(args.env, f'{parent(uid)}?documentId={doc_id}', 'POST',
                        {'fields': fields}, allow=(409,))
        except (SystemExit, OSError) as e:
            failed.append(uid)
            print(f'{uid}: 失敗 {e}')
            continue
        print(f'{uid}: {"送りました" if sent else "もう届いています"} {doc_id}')
    if failed:
        raise SystemExit(f'{len(uids)}人中{len(failed)}人に届いていません。同じコマンドを'
                         'もう一度実行すると、届いていない人にだけ送ります')


def list_notices(args):
    docs = call(args.env, f'{parent(args.uid)}?pageSize=50&orderBy=published_at%20desc'
                ).get('documents', [])
    if not docs:
        print('配信中のお知らせはありません')
    for doc in docs:
        f = doc['fields']
        platforms = [v['stringValue'] for v in f['platforms']['arrayValue']['values']]
        print(doc['name'].split('/')[-1], f['published_at']['timestampValue'],
              f['kind']['stringValue'], f.get('version', {}).get('stringValue', '-'),
              '+'.join(platforms), f['title']['mapValue']['fields']['ja']['stringValue'])


def delete_notice(args):
    if not re.fullmatch(r'[A-Za-z0-9_-]+', args.id):
        raise SystemExit('id が正しくありません')
    path = f'{parent(args.uid)}/{args.id}'
    call(args.env, path)  # 無い id はここで止まる
    call(args.env, path, 'DELETE')
    print(f'取り消しました: {args.id}')


def main():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('env', choices=PROJECTS)
    commands = parser.add_subparsers(required=True)
    for kind in ('update', 'info'):
        send = commands.add_parser(kind)
        send.add_argument('--title', nargs=3, metavar=LANGS)
        send.add_argument('--body', nargs=3, metavar=LANGS)
        send.add_argument('--version')
        send.add_argument('--platform', choices=['ios', 'android', 'both'])
        send.add_argument('--uid', nargs='+', type=uid_arg)
        send.add_argument('--send', action='store_true')
        send.set_defaults(run=send_notice, kind=kind)
    listing = commands.add_parser('list')
    listing.add_argument('--uid', type=uid_arg)
    listing.set_defaults(run=list_notices)
    delete = commands.add_parser('delete')
    delete.add_argument('id')
    delete.add_argument('--uid', type=uid_arg)
    delete.set_defaults(run=delete_notice)
    args = parser.parse_args()
    args.run(args)


if __name__ == '__main__':
    main()
