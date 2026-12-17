"""ストアの A/B テスト用の1枚目（B: レベルに合う例文、C: タイ文字の読み方。ja のみ）を描く。

    uv run --no-project --with pillow python3 tools/store_screenshots/ab_first.py

B の例文は本番の例文プールの文。スコアは学習単語の頻度順位に合わせた見本の値。
C の分解カードは素材 raw/iphone/ja/08_word_dialog.png から切り抜く。
2枚目以降は現行の5枚（1枚目＝ab_notify、残り＝out）を使い、C だけ3枚目を現行の1枚目に替える
（C の1枚目と現行の3枚目が同じ綴りの分解になるため）。

出力: build/store_shots/ab_level/<device>/ja/01.png … 、build/store_shots/ab_script/<device>/ja/01.png …
"""
import pathlib
import subprocess
import tempfile

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
SHOTS = ROOT / "build/store_shots"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
# 出力の寸法と、幅 1320 で組んだ図にかける倍率。
DEVICES = {"iphone": (1320, 2868, 1.0), "ipad": (2064, 2752, 1.12), "android": (1080, 1920, 0.8)}

CSS = """
@font-face{font-family:J;font-weight:900;src:url(FONTS/NotoSansJP-Black.otf)}
@font-face{font-family:J;font-weight:700;src:url(FONTS/NotoSansJP-Bold.otf)}
@font-face{font-family:J;font-weight:500;src:url(FONTS/NotoSansJP-Medium.otf)}
@font-face{font-family:T;src:url(GF/Sarabun-Medium.ttf)}
@font-face{font-family:R;src:url(GF/NotoSans-Medium.ttf)}
*{box-sizing:border-box;margin:0}
html,body{width:100%;height:100%;overflow:hidden}
body{background:linear-gradient(#22355A,#101A2E);color:#F6F2EA;font-family:J;font-weight:700}
main{zoom:ZOOM;width:1200px;height:HEIGHTpx;margin:0 auto;text-align:center;
 display:flex;flex-direction:column;justify-content:space-evenly;padding:40px 0}
h2{font-size:88px;font-weight:900;line-height:1.3}h1{font-size:148px;font-weight:900;line-height:1.25;color:#E7BE6A;white-space:nowrap}
.c{background:#16243F;border:7px solid #E7BE6A;border-radius:56px;padding:48px 60px;text-align:left}
.p{display:inline-block;background:#F6F2EA;color:#16243F;border-radius:44px;padding:4px 36px;font-size:46px}
.p b{font-size:64px;font-weight:900;margin-left:10px}
.t{font-family:T;line-height:1.55;margin-top:18px}.r{font-family:R;font-size:52px;color:#AEB9D0;line-height:1.5}
.l{height:3px;background:linear-gradient(90deg,#E7BE6A,transparent);margin:26px 0}.j{font-size:56px;font-weight:500;line-height:1.45}
.a{width:0;margin:0 auto;border:64px solid transparent;border-top:72px solid #E7BE6A;border-bottom:0}
i{font-style:normal;color:#E7BE6A}p{font-size:58px}img{display:block;width:1200px;border-radius:48px;border:7px solid #E7BE6A}
"""


def card(score, thai, reading, ja, size):
    return (f'<div class=c><span class=p>語彙スコア<b>{score}</b></span><div class=t style="font-size:{size}px">{thai}</div>'
            f'<div class=r>{reading}</div><div class=l></div><div class=j>{ja}</div></div>')


LEVEL = (
    "<div><h2>難しすぎて続かない人へ</h2><h1>レベルに合う例文</h1></div>"
    + card(60, "มา<i>ถึง</i>ที่นี่แล้ว", "maa <i>thʉ̌ng</i> thîi-nîi lɛ́ɛw", "ここに着いたよ。", 120)
    + "<div class=a></div>"
    + card(660, "<i>โรงแรม</i>ที่จองไว้<br>ไกลจากสนามบินมาก",
           "<i>roong-rɛɛm</i> thîi jɔɔng wái<br>klai jàak sà-nǎam-bin mâak",
           "予約しておいたホテルは<br>空港からとても遠いです。", 84)
    + "<p>スコアに合わせて、例文の難しさが変わる</p>"
)
SCRIPT = (
    "<div><h2>タイ文字、なぜそう読む？</h2><h1>押せばわかる</h1></div>"
    '<div class=c style="text-align:center;border:3px solid #55617A"><div class=t style="font-size:320px;line-height:1.45;margin:0">ร้าน</div>'
    '<div class=r style="font-size:84px"><i>ráan</i>　<span style="font-family:J;font-size:68px;color:#F6F2EA">店</span></div></div>'
    "<div class=a></div><img src=spell.png><p>子音・母音・声調を、単語ごとに分解</p>"
)


def main():
    tmp = pathlib.Path(tempfile.mkdtemp())
    Image.open(SHOTS / "raw/iphone/ja/08_word_dialog.png").convert("RGB").crop((62, 1165, 1258, 1950)).save(tmp / "spell.png")
    for name, body in (("ab_level", LEVEL), ("ab_script", SCRIPT)):
        for device, (w, h, zoom) in DEVICES.items():
            out = SHOTS / name / device / "ja"
            out.mkdir(parents=True, exist_ok=True)
            css = (CSS.replace("FONTS", (ROOT / "tools/store_screenshots/fonts").as_uri())
                   .replace("GF", (ROOT / "google_fonts").as_uri()).replace("ZOOM", str(zoom)).replace("HEIGHT", str(round(h / zoom))))
            page = tmp / "page.html"
            page.write_text(f"<!doctype html><meta charset=utf-8><style>{css}</style><main>{body}</main>")
            subprocess.run([CHROME, "--headless", "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars",
                            "--force-device-scale-factor=1", f"--window-size={w},{h}", f"--user-data-dir={tmp}/prof",
                            f"--screenshot={tmp}/shot.png", page.as_uri()], check=True, capture_output=True)
            # ストアは透過つきの PNG を受け付けない。
            image = Image.open(tmp / "shot.png").convert("RGB")
            assert image.size == (w, h), image.size
            image.save(out / "01.png")
            for i in range(2, 6):
                src = 1 if name == "ab_script" and i == 3 else i
                folder = "ab_notify" if src == 1 else "out"
                Image.open(SHOTS / folder / device / "ja" / f"{src:02}.png").convert("RGB").save(out / f"{i:02}.png")


main()
