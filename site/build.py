#!/usr/bin/env python3
"""mainichi-thai.com の静的ページを articles/ から dist/ に作る（標準ライブラリのみ）。

日本語は articles/*.md → /<slug>、英語は articles/en/*.md → /en/<slug>。
同じファイル名どうしを対応ページとして hreflang と言語切り替えでつなぐ。
見出し画像は static/img/<slug>.png（英語は static/img/en/<slug>.png）。

使い方: python3 site/build.py
公開: main にマージしてから、main の内容で build し、site/ で
      firebase deploy --only hosting --project thai-memo-prod --config firebase.json
原稿: 先頭に title / description / date（更新時は updated も）、空行のあと本文。
      layout: cards を足すと、冒頭の囲み・目次・再生ボタン付きのフレーズカード・途中のアプリ案内が付く
      （再生する音声は site/make_audio.py で先に作る）。
使える記法: ## ### 段落 - 箇条書き 表 **太字** [文字](URL) <br> ![説明](画像 幅x高さ)
      {line:id} は site/lines.json の例文を、声調の線・再生ボタン付きで出す（音声は site/make_lines.py で作る）
      ![…](…) を2行以上続けると、説明付きで横に並ぶ。{icon:名前} は static/img/apps/ のアプリのアイコン
"""
import hashlib
import html
import json
import re
import shutil
import unicodedata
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
        "app_body": "アプリ「まいにちタイ語」では、毎日の例文を単語ごとの解説付きで学べます。音声を聞いたり、自分の発音を採点したり、クイズで復習したりできます。タイ文字が読めなくても始められます。",
        "app_button": "アプリを見る",
        "answer": "まず結論", "toc": "目次", "play": "{}の発音を聞く",
        "slow": "ゆっくり", "high": "高い", "low": "低い",
        "tones": {"mid": "平声", "low": "低声", "falling": "下降声", "high": "高声", "rising": "上昇声"},
        "top_line": "1文に5つの声調が全部入った例文", "top_more": "5つの声調を図と音声で見る",
        "mid": "聞いたあとは、自分の発音も確かめられます。アプリなら声の高さのずれが線で見えます。",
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
        "answer": "Quick answer", "toc": "On this page", "play": "Listen to {}",
        "slow": "Slow", "high": "High", "low": "Low",
        "tones": {"mid": "Mid", "low": "Low", "falling": "Falling", "high": "High", "rising": "Rising"},
        "top_line": "All five Thai tones in one sentence", "top_more": "See the five tones explained",
        "mid": "Heard it? Now try saying it. The app scores your pronunciation and shows where your tones drift.",
        "shots": [
            ("read", "Daily Thai showing a Thai sentence with romanization and an English translation"),
            ("pronounce", "Daily Thai scoring pronunciation and plotting the learner’s tones against the model"),
            ("breakdown", "Daily Thai explaining when to use a sentence and what each word means"),
        ],
    },
}


IMG = r"!\[([^\]]+)\]\((\S+) (\d+)x(\d+)\)"


def icon(m):
    src = f"/img/apps/{m[1]}.webp"
    if not (DIST / src[1:]).exists():
        raise FileNotFoundError(f"アイコンが無い: site/static{src}")
    return f'<img class="icon" src="{src}" width="128" height="128" alt="" loading="lazy">'


def inline(s):
    s = html.escape(s, quote=True).replace("&lt;br&gt;", "<br>")
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(r"\{icon:([^}]+)\}\s*", icon, s)
    return re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", r'<a href="\2">\1</a>', s)


def cell(c):
    # タイ文字のセルだけ大きくする
    cls = ' class="thai"' if re.search(r"[ก-ฮ]", c) else ""
    return f"<td{cls}>{inline(c)}</td>"


def thai_only(c):
    """表のタイ語セルから、読み上げる文だけを取り出す（〜 や記号を除く）。"""
    return " ".join(re.sub(r"[^\u0e00-\u0e7f ]", " ", c).split())


def audio_path(thai):
    return f"/audio/{hashlib.sha256(thai.encode()).hexdigest()[:12]}.mp3"


# 1列目の見出しがこれなら、短い語の表として2列の小さなカードにする
COMPACT = {"数字", "数え方", "Number", "Counting word"}
GLOSS = r"\s*[（(]([^）)]+)[）)]"


def phrase_rows(rows):
    """表からフレーズ（意味, タイ語, 読み）を取り出す。フレーズの表でなければ None。

    「意味・タイ語・読み」の3列が基本。1・2列目とも「タイ語（意味）」なら、2語の聞き比べとして左右に分ける。
    """
    thai = lambda c: re.search(r"[ก-ฮ]", c)
    if len(rows[0]) != 3 or not all(thai(r[1]) for r in rows[2:]):
        return None
    if not all(thai(r[0]) for r in rows[2:]):
        return [tuple(r) for r in rows[2:]]
    out = []
    for r in rows[2:]:
        for word, reading in zip(r[:2], r[2].split("<br>"), strict=True):
            out.append((re.search(GLOSS, word)[1], re.sub(GLOSS, "", word), reading))
    return out


def phrase_cards(L, rows):
    phrases = phrase_rows(rows)
    items = ""
    for meaning, thai, reading in phrases:
        say = thai_only(thai)
        src = audio_path(say)
        if not (DIST / src[1:]).exists():
            raise FileNotFoundError(f"音声が無い: {say}（python3 site/make_audio.py で作る）")
        label = html.escape(LANGS[L]["play"].format(say), quote=True)
        word = re.sub(GLOSS, r' <small>\1</small>', inline(thai))
        read = "".join(f"<span>{inline(x)}</span> " for x in reading.split("<br>"))
        items += (
            f'<li><div><p class="mean">{inline(meaning)}</p><p class="th" lang="th">{word}</p>'
            f'<p class="read">{read}</p></div>'
            f'<button class="play" type="button" data-src="{src}" aria-label="{label}">'
            '<svg viewBox="0 0 24 24" width="22" height="22" aria-hidden="true"><path fill="currentColor" d="M8 5.5v13l11-6.5z"/></svg>'
            "</button></li>"
        )
    pair = len(phrases) > len(rows) - 2
    small = " compact pair" if pair else " compact" if rows[0][0] in COMPACT else ""
    return f'<ul class="phrases{small}">{items}</ul>'


LINES = {i["id"]: i for i in json.loads((ROOT / "lines.json").read_text(encoding="utf-8"))}
MARKS = {"\u0300": "low", "\u0302": "falling", "\u0301": "high", "\u030c": "rising"}
# 声調ごとの直線の始まりと終わりの高さ（0=低い、1=高い）。動画（tools/x_post/pitch.py の TONES）と同じ
SHAPES = {"mid": (0.5, 0.5), "low": (0.08, 0.08), "falling": (0.95, 0.1), "high": (0.6, 1.0), "rising": (0.0, 0.4)}


def tone_of(roman):
    return next((MARKS[c] for c in unicodedata.normalize("NFD", roman) if c in MARKS), "mid")


def tone_line(L, key):
    """例文1つを、声に合わせて伸びる声調の線・単語の意味・再生ボタン付きのカードにする。"""
    t, item = LANGS[L], LINES[key]
    src = f"/audio/line/{key}.mp3"
    if "times" not in item or not (DIST / src[1:]).exists():
        raise FileNotFoundError(f"音声が無い: {key}（site/make_lines.py で作る）")
    syl = [s for w in item["words"] for s in w["syl"]]
    longest = max(b - a for a, b in item["times"])
    # 1音節ごとに同じ幅の列に置き、線の長さだけ読み上げの長さに合わせる
    col = min(96, 590 / len(syl))
    left = 50 + (590 - col * len(syl)) / 2
    svg, th, read, n = "", "", "", 0
    for w in item["words"]:
        read += '<span class="w">'
        for k, s in enumerate(w["syl"]):
            (a, b), tone = item["times"][n], tone_of(s["ro"])
            x = left + col * (n + 0.5)
            half = col * 0.36 * max((b - a) / longest, 0.45)
            y1, y2 = (170 - v * 130 for v in SHAPES[tone])
            d = f'd="M{x - half:.1f} {y1:.1f}L{x + half:.1f} {y2:.1f}" pathLength="1"'
            svg += (
                f'<g data-i="{n}"><path class="bg" {d}/><path class="fg" {d}/>'
                f'<text class="t" x="{x:.1f}" y="222">{s["th"]}</text>'
                f'<text class="n" x="{x:.1f}" y="250">{t["tones"][tone]}</text></g>'
            )
            th += f'<span data-i="{n}">{s["th"]}</span>'
            r = s["kana"] if L == "ja" else s["ro"]
            read += ("-" if k and L != "ja" else "") + f'<span data-i="{n}">{r}</span>'
            n += 1
        read += "</span> "
    thai = "".join(s["th"] for s in syl)
    words = "".join(
        f'<li><b lang="th">{"".join(s["th"] for s in w["syl"])}</b> {html.escape(w[L])}</li>' for w in item["words"]
    )
    label = html.escape(t["play"].format(thai), quote=True)
    icon = '<svg viewBox="0 0 24 24" width="22" height="22" aria-hidden="true"><path fill="currentColor" d="M8 5.5v13l11-6.5z"/></svg>'
    return (
        f'<figure class="line" data-times="{json.dumps(item["times"], separators=(",", ":"))}">'
        f'<div class="head"><div><p class="th" lang="th">{th}</p><p class="read">{read.strip()}</p>'
        f'<p class="mean">{html.escape(item[L])}</p></div>'
        f'<button class="play" type="button" data-src="{src}" aria-label="{label}">{icon}</button>'
        f'<button class="play slow" type="button" data-src="{src}" data-rate="0.55" aria-label="{label} ({t["slow"]})">{t["slow"]}</button></div>'
        f'<svg class="pitch" viewBox="0 0 640 262" aria-hidden="true"><path class="axis" d="M50 40H630M50 105H630M50 170H630"/>'
        f'<text class="a" x="4" y="47">{t["high"]}</text><text class="a" x="4" y="177">{t["low"]}</text>{svg}</svg>'
        f'<ul class="words">{words}</ul></figure>'
    )


PLAYER = """<script>
(() => {
  const audio = new Audio();
  let now = null, frame = 0;
  // 声調の線を、今の時刻まで伸ばす。t が null なら全部描いた状態に戻す
  const draw = (fig, t) => {
    const times = JSON.parse(fig.dataset.times);
    fig.classList.toggle("playing", t !== null);
    fig.querySelectorAll("[data-i]").forEach((e) => {
      const [a, b] = times[e.dataset.i], next = times[+e.dataset.i + 1];
      e.classList.toggle("cur", t !== null && t >= a && t < (next ? next[0] : b + 0.1));
      e.classList.toggle("done", t !== null && t >= a);
      const p = e.querySelector(".fg");
      if (p) p.style.strokeDashoffset = t === null ? 0 : 1 - Math.max(0, Math.min(1, (t - a) / (b - a)));
    });
  };
  const figure = () => now && now.closest(".line");
  const tick = () => {
    if (!figure()) return;
    draw(figure(), audio.currentTime);
    frame = requestAnimationFrame(tick);
  };
  const stop = () => {
    cancelAnimationFrame(frame);
    if (figure()) draw(figure(), null);
    if (now) now.classList.remove("on");
    now = null;
  };
  audio.addEventListener("ended", stop);
  audio.addEventListener("error", stop);
  document.querySelectorAll(".play").forEach((b) => b.addEventListener("click", () => {
    const again = now === b;
    audio.pause();
    stop();
    if (again) return;
    now = b;
    b.classList.add("on");
    audio.src = b.dataset.src;
    audio.defaultPlaybackRate = audio.playbackRate = +(b.dataset.rate || 1);
    audio.play().then(() => { if (now === b) tick(); }).catch(() => { if (now === b) stop(); });
  }));
})();
</script>"""


def cards_layout(L, slug, body):
    """冒頭（最初の見出しより前）を囲み、目次と途中のアプリ案内を差し込む。"""
    t = LANGS[L]
    lead, *secs = re.split(r"(?=<h2>)", body)
    toc = ""
    for i, sec in enumerate(secs):
        toc += f'<li><a href="#s{i + 1}">{re.match(r"<h2>(.*?)</h2>", sec)[1]}</a></li>'
        secs[i] = sec.replace("<h2>", f'<h2 id="s{i + 1}">', 1)
    mid = (
        f'<aside class="mid"><img src="/img/betta_happy.webp" width="320" height="320" alt="" loading="lazy">'
        f'<p>{t["mid"]}<br><a href="{APP}/app?c={t["campaign"]}{slug.replace("-", "_")}_mid">{t["app_button"]}</a></p></aside>\n'
    )
    # 発音の無い記事（アプリ比較など）には、発音を誘う案内も再生の仕組みも入れない
    audio = 'class="play' in body
    if audio:
        secs.insert(min(3, len(secs)), mid)
    return (
        f'<div class="answer"><p class="label">{t["answer"]}</p>\n{lead.strip()}</div>\n'
        f'<nav class="toc" aria-label="{t["toc"]}"><p class="label">{t["toc"]}</p><ol>{toc}</ol></nav>\n'
        + "".join(secs) + (PLAYER if audio else "")
    )


def body_html(text, L, cards=False):
    out = []
    for block in re.split(r"\n\s*\n", text.strip()):
        lines = block.strip().split("\n")
        head = re.match(r"(#{2,3}) (.+)", lines[0])
        img = re.fullmatch(IMG, block.strip())
        shots = [re.fullmatch(IMG, l.strip()) for l in lines]
        line = [re.fullmatch(r"\{line:([a-z0-9-]+)\}", l.strip()) for l in lines]
        if all(line):
            out += [tone_line(L, m[1]) for m in line]
        elif head:
            if len(lines) > 1:
                raise ValueError(f"見出しの後に空行が要る: {lines[0]}")
            n = len(head[1])
            out.append(f"<h{n}>{inline(head[2])}</h{n}>")
        elif img:
            alt = html.escape(img[1], quote=True)
            out.append(f'<img class="figure" src="{img[2]}" width="{img[3]}" height="{img[4]}" alt="{alt}" loading="lazy">')
        elif all(shots):
            out.append('<ul class="shots steps">' + "".join(
                f'<li><img src="{m[2]}" width="{m[3]}" height="{m[4]}" alt="" loading="lazy"><span>{inline(m[1])}</span></li>'
                for m in shots
            ) + "</ul>")
        elif lines[0].startswith("|"):
            rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in lines]
            if len({len(r) for r in rows}) != 1:
                raise ValueError(f"表の列数が揃っていない: {lines[0]}")
            if cards and phrase_rows(rows):
                out.append(phrase_cards(L, rows))
                continue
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
    layout = meta.get("layout")
    if layout not in (None, "cards"):
        raise ValueError(f"{path}: layout は cards だけ")
    body = body_html(text, L, cards=layout == "cards")
    if layout:
        body = cards_layout(L, slug, body)
    return {**meta, "slug": slug, "path": f"{t['prefix']}/{slug}", "image": image, "body": body}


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
        others = [o for o in arts if o is not a][:6]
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
<h2>{t['top_line']}</h2>
{tone_line(L, "food")}
<p><a href="{t['prefix']}/thai-tones">{t['top_more']}</a></p>
<h2>{t['articles']}</h2>
{cards(arts)}
{app_box(L, "top")}
{PLAYER}"""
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
