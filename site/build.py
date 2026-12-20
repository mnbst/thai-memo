#!/usr/bin/env python3
"""mainichi-thai.com の静的ページを articles/*.md から dist/ に作る（標準ライブラリのみ）。

使い方: python3 site/build.py
原稿: 先頭に title / description / date（更新時は updated も）、空行のあと本文。
使える記法: ## ### 段落 - 箇条書き 表 **太字** [文字](URL) <br>
"""
import html
import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DIST = ROOT / "dist"
BASE = "https://mainichi-thai.com"
NAME = "まいにちタイ語"
APP = "https://thai-memo-prod.web.app"
TOP_DESC = "タイ旅行や日常会話で使えるタイ語を、カタカナとローマ字の読み付きで紹介します。"


def inline(s):
    s = html.escape(s, quote=True).replace("&lt;br&gt;", "<br>")
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    return re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", r'<a href="\2">\1</a>', s)


def body_html(text):
    out = []
    for block in re.split(r"\n\s*\n", text.strip()):
        lines = block.strip().split("\n")
        head = re.match(r"(#{2,3}) (.+)", lines[0])
        if head:
            if len(lines) > 1:
                raise ValueError(f"見出しの後に空行が要る: {lines[0]}")
            n = len(head[1])
            out.append(f"<h{n}>{inline(head[2])}</h{n}>")
        elif lines[0].startswith("|"):
            rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in lines]
            if len({len(r) for r in rows}) != 1:
                raise ValueError(f"表の列数が揃っていない: {lines[0]}")
            th = "".join(f"<th>{inline(c)}</th>" for c in rows[0])
            trs = "".join(
                "<tr>" + "".join(f"<td>{inline(c)}</td>" for c in r) + "</tr>" for r in rows[2:]
            )
            out.append(f"<table><thead><tr>{th}</tr></thead><tbody>{trs}</tbody></table>")
        elif all(l.startswith("- ") for l in lines):
            out.append("<ul>" + "".join(f"<li>{inline(l[2:])}</li>" for l in lines) + "</ul>")
        else:
            out.append("<p>" + "<br>".join(inline(l) for l in lines) + "</p>")
    return "\n".join(out)


def page(title, desc, path, content, image="/appicon.png", kind="website", ld=None, index=True):
    e = lambda s: html.escape(s, quote=True)
    url = BASE + path
    card = "summary_large_image" if kind == "article" else "summary"
    ld_tag = ""
    if ld:
        data = json.dumps(ld, ensure_ascii=False).replace("<", "\\u003c")
        ld_tag = f'<script type="application/ld+json">{data}</script>'
    seo = f'<link rel="canonical" href="{url}">' if index else '<meta name="robots" content="noindex">'
    return f"""<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)}</title>
<meta name="description" content="{e(desc)}">
{seo}
<meta property="og:site_name" content="{NAME}">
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
<header><a href="/"><img src="/appicon.png" width="36" height="36" alt="">{NAME}</a></header>
<main>
{content}
</main>
<footer><a href="{APP}/privacy-policy.html">プライバシーポリシー</a><a href="{APP}/terms.html">利用規約</a></footer>
</body>
</html>
"""


def app_box(campaign):
    return f"""<section class="app">
<h2>毎日1文ずつ、タイ語を覚えるなら</h2>
<p>アプリ「{NAME}」は、毎日の例文を単語に分けて届けます。発音を聞いて、自分の発音の採点やクイズもできます。タイ文字が読めなくても始められます。</p>
<a class="btn" href="{APP}/app?c={campaign}">アプリを見る</a>
</section>"""


def load(path):
    head, _, text = path.read_text(encoding="utf-8").partition("\n\n")
    meta = dict(l.split(": ", 1) for l in head.split("\n"))
    for k in ("title", "description", "date"):
        if not meta.get(k):
            raise ValueError(f"{path.name}: {k} が無い")
    meta.setdefault("updated", meta["date"])
    return {**meta, "slug": path.stem, "body": body_html(text)}


def main():
    shutil.rmtree(DIST, ignore_errors=True)
    shutil.copytree(ROOT / "static", DIST)
    arts = sorted((load(p) for p in (ROOT / "articles").glob("*.md")), key=lambda a: a["date"], reverse=True)
    for a in arts:
        path, image = f"/{a['slug']}", f"/img/{a['slug']}.png"
        if not (DIST / image[1:]).exists():
            raise FileNotFoundError(f"見出し画像が無い: site/static{image}")
        org = {"@type": "Organization", "name": NAME, "url": BASE + "/"}
        ld = {
            "@context": "https://schema.org", "@type": "Article", "headline": a["title"],
            "description": a["description"], "image": BASE + image, "datePublished": a["date"],
            "dateModified": a["updated"], "author": org, "publisher": org, "mainEntityOfPage": BASE + path,
        }
        alt = html.escape(a["title"], quote=True)
        content = f"""<article>
<h1>{html.escape(a['title'])}</h1>
<p class="date">更新日 <time datetime="{a['updated']}">{a['updated']}</time></p>
<img class="hero" src="{image}" width="1280" height="670" alt="{alt}">
{a['body']}
</article>
{app_box('site_' + a['slug'].replace('-', '_'))}"""
        out = page(a["title"] + "｜" + NAME, a["description"], path, content, image, "article", ld)
        (DIST / f"{a['slug']}.html").write_text(out, encoding="utf-8")

    items = "".join(
        f'<li><a href="/{a["slug"]}">{html.escape(a["title"])}</a><p>{html.escape(a["description"])}</p></li>'
        for a in arts
    )
    top = f'<h1>旅行と会話で使えるタイ語</h1>\n<p>{TOP_DESC}</p>\n<ul class="list">{items}</ul>\n{app_box("site_top")}'
    ld = {"@context": "https://schema.org", "@type": "WebSite", "name": NAME, "url": BASE + "/"}
    (DIST / "index.html").write_text(page(f"{NAME}｜旅行と会話で使えるタイ語", TOP_DESC, "/", top, ld=ld), encoding="utf-8")
    nf = '<h1>ページが見つかりません</h1>\n<p><a href="/">記事の一覧へ</a></p>'
    (DIST / "404.html").write_text(page("ページが見つかりません", "", "/404", nf, index=False), encoding="utf-8")

    urls = f"<url><loc>{BASE}/</loc></url>" + "".join(
        f"<url><loc>{BASE}/{a['slug']}</loc><lastmod>{a['updated']}</lastmod></url>" for a in arts
    )
    (DIST / "sitemap.xml").write_text(
        f'<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">{urls}</urlset>\n',
        encoding="utf-8",
    )
    (DIST / "robots.txt").write_text(f"User-agent: *\nAllow: /\nSitemap: {BASE}/sitemap.xml\n", encoding="utf-8")
    print(f"{len(arts)}本 → {DIST}")


if __name__ == "__main__":
    main()
