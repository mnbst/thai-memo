#!/usr/bin/env python3
"""mainichi-thai.com の静的ページを articles/ から dist/ に作る（標準ライブラリのみ）。

日本語は articles/*.md → /<slug>、英語は articles/en/*.md → /en/<slug>。
同じファイル名どうしを対応ページとして hreflang と言語切り替えでつなぐ。
見出し画像は static/img/<slug>.png（英語は static/img/en/<slug>.png）。

使い方: python3 site/build.py
公開: main にマージしてから、main の内容で build し、site/ で
      firebase deploy --only hosting --project thai-memo-prod --config firebase.json
原稿: 先頭に title / description / date（更新時は updated も）、空行のあと本文。
使える記法: ## ### 段落 - 箇条書き 表 **太字** [文字](URL) <br> ![説明](画像 幅x高さ)
"""
import html
import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DIST = ROOT / "dist"
BASE = "https://mainichi-thai.com"
APP = "https://thai-memo-prod.web.app"
LANGS = {
    "ja": {
        "prefix": "", "src": "articles", "img": "/img", "campaign": "site_", "name": "まいにちタイ語", "sep": "｜",
        "top_title": "旅行と会話で使えるタイ語",
        "top_desc": "タイ旅行や日常会話で使えるタイ語を、カタカナとローマ字の読み付きで紹介します。",
        "articles": "記事", "others": "ほかの記事", "updated": "更新日",
        "privacy": "プライバシーポリシー", "terms": "利用規約", "switch": "日本語",
        "app_title": "毎日1文ずつ、タイ語を覚えるなら",
        "app_body": "アプリ「まいにちタイ語」は、毎日の例文を単語に分けて届けます。発音を聞いて、自分の発音の採点やクイズもできます。タイ文字が読めなくても始められます。",
        "app_button": "アプリを見る",
        "shots": [
            ("read", "タイ文字が読めなくても、読み方と訳付きの例文で学べる画面"),
            ("pronounce", "自分の発音を採点し、声調のずれを線で見られる画面"),
            ("breakdown", "例文を場面や使い方、単語ごとに分けて説明する画面"),
        ],
    },
    "en": {
        "prefix": "/en", "src": "articles/en", "img": "/img/en", "campaign": "site_en_", "name": "Daily Thai", "sep": " | ",
        "top_title": "Thai for travel and conversation",
        "top_desc": "Useful Thai for trips and everyday conversation, with Thai script and tone-marked romanization.",
        "articles": "Articles", "others": "More articles", "updated": "Updated",
        "privacy": "Privacy Policy", "terms": "Terms of Service", "switch": "English",
        "app_title": "Learn Thai one sentence at a time",
        "app_body": "The Daily Thai app sends you Thai sentences matched to your level and breaks each one down word by word. Listen, get your pronunciation scored, and take quick quizzes. You don’t need to read Thai script to start.",
        "app_button": "Get the app",
        "shots": [
            ("read", "Daily Thai showing a Thai sentence with romanization and an English translation"),
            ("pronounce", "Daily Thai scoring pronunciation and plotting the learner’s tones against the model"),
            ("breakdown", "Daily Thai explaining when to use a sentence and what each word means"),
        ],
    },
}


def inline(s):
    s = html.escape(s, quote=True).replace("&lt;br&gt;", "<br>")
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    return re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", r'<a href="\2">\1</a>', s)


def cell(c):
    # タイ文字のセルだけ大きくする
    cls = ' class="thai"' if re.search(r"[ก-ฮ]", c) else ""
    return f"<td{cls}>{inline(c)}</td>"


def body_html(text):
    out = []
    for block in re.split(r"\n\s*\n", text.strip()):
        lines = block.strip().split("\n")
        head = re.match(r"(#{2,3}) (.+)", lines[0])
        img = re.fullmatch(r"!\[([^\]]+)\]\((\S+) (\d+)x(\d+)\)", block.strip())
        if head:
            if len(lines) > 1:
                raise ValueError(f"見出しの後に空行が要る: {lines[0]}")
            n = len(head[1])
            out.append(f"<h{n}>{inline(head[2])}</h{n}>")
        elif img:
            alt = html.escape(img[1], quote=True)
            out.append(f'<img class="figure" src="{img[2]}" width="{img[3]}" height="{img[4]}" alt="{alt}" loading="lazy">')
        elif lines[0].startswith("|"):
            rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in lines]
            if len({len(r) for r in rows}) != 1:
                raise ValueError(f"表の列数が揃っていない: {lines[0]}")
            th = "".join(f"<th>{inline(c)}</th>" for c in rows[0])
            trs = "".join(
                "<tr>" + "".join(cell(c) for c in r) + "</tr>" for r in rows[2:]
            )
            out.append(f"<table><thead><tr>{th}</tr></thead><tbody>{trs}</tbody></table>")
        elif all(l.startswith("- ") for l in lines):
            out.append("<ul>" + "".join(f"<li>{inline(l[2:])}</li>" for l in lines) + "</ul>")
        else:
            out.append("<p>" + "<br>".join(inline(l) for l in lines) + "</p>")
    return "\n".join(out)


def page(L, title, desc, path, content, image="/appicon.png", kind="website", ld=None, index=True, alts=None):
    """alts は {言語: パス}。対応ページがある言語だけを渡す。"""
    e = lambda s: html.escape(s, quote=True)
    t = LANGS[L]
    url = BASE + path
    card = "summary_large_image" if kind == "article" else "summary"
    ld_tag = ""
    if ld:
        data = json.dumps(ld, ensure_ascii=False).replace("<", "\\u003c")
        ld_tag = f'<script type="application/ld+json">{data}</script>'
    seo = f'<link rel="canonical" href="{url}">' if index else '<meta name="robots" content="noindex">'
    alts = alts or {}
    if len(alts) > 1:
        seo += "".join(f'\n<link rel="alternate" hreflang="{l}" href="{BASE}{p}">' for l, p in alts.items())
        seo += f'\n<link rel="alternate" hreflang="x-default" href="{BASE}{alts["en"]}">'
    # 対応する記事が無いときは、その言語のトップへ送る
    switch = "".join(
        f'<a class="lang" lang="{l}" hreflang="{l}" href="{alts.get(l, o["prefix"] or "/")}">{o["switch"]}</a>'
        for l, o in LANGS.items() if l != L
    )
    return f"""<!DOCTYPE html>
<html lang="{L}">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)}</title>
<meta name="description" content="{e(desc)}">
{seo}
<meta property="og:site_name" content="{t['name']}">
<meta property="og:type" content="{kind}">
<meta property="og:title" content="{e(title)}">
<meta property="og:description" content="{e(desc)}">
<meta property="og:url" content="{url}">
<meta property="og:image" content="{BASE}{image}">
<meta name="twitter:card" content="{card}">
<link rel="icon" href="/appicon.png">
<link rel="stylesheet" href="/style.css">
{ld_tag}
</head>
<body>
<header><a href="{t['prefix'] or '/'}"><img src="/appicon.png" width="36" height="36" alt="">{t['name']}</a>{switch}</header>
<main>
{content}
</main>
<footer><a href="{APP}/privacy-policy.html">{t['privacy']}</a><a href="{APP}/terms.html">{t['terms']}</a></footer>
</body>
</html>
"""


def app_box(L, name):
    t = LANGS[L]
    shots = "".join(
        f'<li><img src="{t["img"]}/app/{n}.webp" width="600" height="1304" alt="{alt}" loading="lazy"></li>'
        for n, alt in t["shots"]
    )
    return f"""<section class="app">
<div class="lead"><img src="/img/betta_cheer.webp" width="320" height="320" alt="" loading="lazy">
<div><h2>{t['app_title']}</h2>
<p>{t['app_body']}</p></div></div>
<ul class="shots">{shots}</ul>
<a class="btn" href="{APP}/app?c={t['campaign']}{name.replace('-', '_')}">{t['app_button']}</a>
</section>"""


def cards(arts):
    items = "".join(
        f'<li><a href="{a["path"]}"><img src="{a["image"]}" width="1280" height="670" alt="" loading="lazy">'
        f'<span>{html.escape(a["title"])}</span></a></li>'
        for a in arts
    )
    return f'<ul class="cards">{items}</ul>'


def load(L, path):
    head, _, text = path.read_text(encoding="utf-8").partition("\n\n")
    meta = dict(l.split(": ", 1) for l in head.split("\n"))
    for k in ("title", "description", "date"):
        if not meta.get(k):
            raise ValueError(f"{path}: {k} が無い")
    meta.setdefault("updated", meta["date"])
    slug, t = path.stem, LANGS[L]
    image = f"{t['img']}/{slug}.png"
    if not (DIST / image[1:]).exists():
        raise FileNotFoundError(f"見出し画像が無い: site/static{image}")
    return {**meta, "slug": slug, "path": f"{t['prefix']}/{slug}", "image": image, "body": body_html(text)}


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def build(L, arts, slugs):
    t = LANGS[L]
    home = t["prefix"] or "/"
    for a in arts:
        org = {"@type": "Organization", "name": t["name"], "url": BASE + home}
        ld = {
            "@context": "https://schema.org", "@type": "Article", "headline": a["title"], "inLanguage": L,
            "description": a["description"], "image": BASE + a["image"], "datePublished": a["date"],
            "dateModified": a["updated"], "author": org, "publisher": org, "mainEntityOfPage": BASE + a["path"],
        }
        alt = html.escape(a["title"], quote=True)
        content = f"""<article>
<h1>{html.escape(a['title'])}</h1>
<p class="date">{t['updated']} <time datetime="{a['updated']}">{a['updated']}</time></p>
<img class="hero" src="{a['image']}" width="1280" height="670" alt="{alt}">
{a['body']}
</article>
{app_box(L, a['slug'])}"""
        others = [o for o in arts if o is not a][:4]
        if others:
            content += f"\n<h2>{t['others']}</h2>\n{cards(others)}"
        alts = {l: f"{LANGS[l]['prefix']}/{a['slug']}" for l in LANGS if a["slug"] in slugs[l]}
        out = page(L, a["title"] + t["sep"] + t["name"], a["description"], a["path"], content, a["image"], "article", ld, alts=alts)
        write(DIST / f"{a['path'][1:]}.html", out)

    top = f"""<section class="intro">
<div><h1>{t['top_title']}</h1>
<p>{t['top_desc']}</p></div>
<img src="/img/betta_happy.webp" width="320" height="320" alt="">
</section>
<h2>{t['articles']}</h2>
{cards(arts)}
{app_box(L, "top")}"""
    ld = {"@context": "https://schema.org", "@type": "WebSite", "name": t["name"], "url": BASE + home, "inLanguage": L}
    alts = {l: o["prefix"] or "/" for l, o in LANGS.items()}
    write(DIST / t["prefix"][1:] / "index.html", page(L, t["name"] + t["sep"] + t["top_title"], t["top_desc"], home, top, ld=ld, alts=alts))
    return f"<url><loc>{BASE}{home}</loc></url>" + "".join(
        f"<url><loc>{BASE}{a['path']}</loc><lastmod>{a['updated']}</lastmod></url>" for a in arts
    )


def main():
    shutil.rmtree(DIST, ignore_errors=True)
    shutil.copytree(ROOT / "static", DIST)
    arts = {
        L: sorted((load(L, p) for p in (ROOT / t["src"]).glob("*.md")), key=lambda a: a["date"], reverse=True)
        for L, t in LANGS.items()
    }
    slugs = {L: {a["slug"] for a in v} for L, v in arts.items()}
    urls = "".join(build(L, arts[L], slugs) for L in LANGS)
    nf = (
        '<img class="lost" src="/img/betta_surprised.webp" width="320" height="320" alt="">\n<h1>ページが見つかりません</h1>\n'
        '<p><a href="/">記事の一覧へ</a></p>\n<p lang="en">Page not found. <a href="/en">See all articles</a></p>'
    )
    write(DIST / "404.html", page("ja", "ページが見つかりません", "", "/404", nf, index=False))
    write(
        DIST / "sitemap.xml",
        f'<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">{urls}</urlset>\n',
    )
    write(DIST / "robots.txt", f"User-agent: *\nAllow: /\nSitemap: {BASE}/sitemap.xml\n")
    print("、".join(f"{L} {len(v)}本" for L, v in arts.items()), "→", DIST)


if __name__ == "__main__":
    main()
