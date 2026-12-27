"""ストアの A/B テスト（スースー入り。ja のみ）の3案を描く。

    uv run --no-project --with pillow python3 tools/store_screenshots/ab_mascot.py

先に ab_first.py を回しておく（C の1枚目 build/store_shots/ab_script/ を使う）。

案は X の20時の機能紹介で反応の良かった売りから選んだ（2026-12-18）。
  level_script: 1枚目 B（レベルに合う例文）、2枚目 C（タイ文字の読み方）、以降 発音・クイズ・テーマ
  breakdown:    1枚目 単語分解（どこで区切る？。アプリの例文カードと単語の一覧の切り抜き）、以降 B・C・発音・クイズ
  pron:         1枚目 発音採点（声調、合ってる？）、以降 B・C・クイズ・テーマ
どの案も1枚目の右下にスースーを置く。B・C の図は ab_first.py と同じもの。

出力: build/store_shots/ab_mascot/<案>/<device>/ja/01.png …
"""
import pathlib
import subprocess
import tempfile

from PIL import Image

import ab_first as base

ROOT = base.ROOT
SHOTS = base.SHOTS
MASCOT = ROOT / "assets/mascot/betta_cheer.png"

CSS = base.CSS + """
.su{position:fixed;right:2%;bottom:1%;width:SUWpx;border:0;border-radius:0}
/* 下の説明文がスースーに重ならないよう、本文を上に寄せる */
main{padding-bottom:SUPADpx}
.shot{width:1200px;border-radius:48px;border:7px solid #E7BE6A}
.lv{display:flex;align-items:center;gap:44px;text-align:left}
.sc{flex:none;width:300px;text-align:center;background:#E7BE6A;color:#16243F;border-radius:40px;padding:18px 0 26px}
.sc small{display:block;font-size:40px;font-weight:700}.sc b{display:block;font-size:150px;font-weight:900;line-height:1}
.lv .t{margin:0;line-height:1.35}.lv .j{margin-top:12px;font-size:64px}
"""

def level_card(score: int, thai: str, ja: str, size: int) -> str:
    return (f'<div class="c lv"><div class=sc><small>語彙スコア</small><b>{score}</b></div>'
            f'<div><div class=t style="font-size:{size}px">{thai}</div><div class=j>{ja}</div></div></div>')


# B（レベルに合う例文）を、読みを外して文を短くし、スコアを大きく見せる形にしたもの。
LEVEL = (
    "<div><h2>難しすぎて続かない人へ</h2><h1>レベルに合う例文</h1></div>"
    + level_card(60, "มา<i>ถึง</i>แล้ว", "着いたよ。", 136)
    + "<div class=a></div>"
    + level_card(660, "<i>โรงแรม</i>ไกลจาก<br>สนามบินมาก", "ホテルは空港から<br>とても遠い。", 110)
    + "<p>スコアに合わせて、難しさが変わる</p>"
)

# 単語分解は実際のアプリ画面（例文カードと、詳細の単語の一覧）を切り抜いて使う。
BREAKDOWN = (
    "<div><h2>タイ語の文、どこで区切る？</h2><h1>単語に分けて表示</h1></div>"
    "<img class=shot src=sentence.png><div class=a></div><img class=shot src=words.png>"
)
PRON = (
    "<div><h2>タイ語の声調、合ってる？</h2><h1>その場で採点</h1></div>"
    "<img class=shot src=pron.png><p>どの音がズレたか、グラフで見せる</p>"
)


def render(body: str, device: str, tmp: pathlib.Path) -> Image.Image:
    w, h, zoom = base.DEVICES[device]
    css = (CSS.replace("FONTS", (ROOT / "tools/store_screenshots/fonts").as_uri())
           .replace("GF", (ROOT / "google_fonts").as_uri()).replace("ZOOM", str(zoom)).replace("HEIGHT", str(round(h / zoom)))
           # スースーは画面の高さの1割。本文の下にその分の余白を取る（main は zoom がかかる）。
           .replace("SUW", str(round(h * 0.1))).replace("SUPAD", str(round((h * 0.1 + 20) / zoom))))
    page = tmp / "page.html"
    page.write_text(f"<!doctype html><meta charset=utf-8><style>{css}</style><main>{body}</main>"
                    f"<img class=su src={MASCOT.as_uri()}>")
    subprocess.run([base.CHROME, "--headless", "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars",
                    "--force-device-scale-factor=1", f"--window-size={w},{h}", f"--user-data-dir={tmp}/prof",
                    f"--screenshot={tmp}/shot.png", page.as_uri()], check=True, capture_output=True)
    image = Image.open(tmp / "shot.png").convert("RGB")
    assert image.size == (w, h), image.size
    return image


def main():
    tmp = pathlib.Path(tempfile.mkdtemp())
    Image.open(SHOTS / "raw/iphone/ja/08_word_dialog.png").convert("RGB").crop((62, 1165, 1258, 1950)).save(tmp / "spell.png")
    Image.open(SHOTS / "raw/iphone/ja/02_detail.png").convert("RGB").crop((60, 400, 1260, 945)).save(tmp / "sentence.png")
    Image.open(SHOTS / "raw/iphone/ja/08_word.png").convert("RGB").crop((60, 580, 1260, 1600)).save(tmp / "words.png")
    Image.open(SHOTS / "raw/iphone/ja/03_pronunciation.png").convert("RGB").crop((60, 1115, 1260, 2465)).save(tmp / "pron.png")
    for device in base.DEVICES:
        cur = lambda i: Image.open(SHOTS / "out" / device / "ja" / f"{i:02}.png").convert("RGB")
        firsts = {
            "level": render(LEVEL, device, tmp),
            "script": Image.open(SHOTS / "ab_script" / device / "ja" / "01.png").convert("RGB"),
            "breakdown": render(BREAKDOWN, device, tmp),
            "pron": render(PRON, device, tmp),
        }
        # 現行 out の並び: 01 毎日お届け, 02 発音, 03 しくみ, 04 クイズ, 05 テーマ
        sets = {
            "level_script": [firsts["level"], firsts["script"], cur(2), cur(4), cur(5)],
            "breakdown": [firsts["breakdown"], firsts["level"], firsts["script"], cur(2), cur(4)],
            "pron": [firsts["pron"], firsts["level"], firsts["script"], cur(4), cur(5)],
        }
        for name, images in sets.items():
            out = SHOTS / "ab_mascot" / name / device / "ja"
            out.mkdir(parents=True, exist_ok=True)
            for i, image in enumerate(images, 1):
                image.save(out / f"{i:02}.png")


main()
