"""ストア用スクショを、素材（build/store_shots/raw）と見出しから組む。

    flutter test test/screenshots/store_mock_screens.dart   # 先に素材を描く
    uv run --no-project --with pillow python3 tools/store_screenshots/compose.py [iphone|ipad|android] [ja|en|ko]

背景は例文の画面と同じ、テーマごとの色（lib/presentation/widgets/topic_style.dart）。
並び・見出し・色は shots.json。出力: build/store_shots/v2/<device>/<lang>/01.png …
"""
import json
import pathlib
import subprocess
import sys
import tempfile

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
SHOTS = ROOT / "build/store_shots"
CONFIG = json.loads((ROOT / "tools/store_screenshots/shots.json").read_text())
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

# 出力の寸法、端末の幅（出力の幅に対する割合）、見出しの大きさ。
DEVICES = {
    "iphone": dict(size=(1320, 2868), phone=0.84, font=132, top=150, gap=90),
    "ipad": dict(size=(2064, 2752), phone=0.86, font=176, top=130, gap=80),
    "android": dict(size=(1080, 1920), phone=0.74, font=104, top=80, gap=56),
}

CSS = """
@font-face{font-family:C;font-weight:900;src:url(FONTS/NotoSansJP-Black.otf)}
@font-face{font-family:C;font-weight:700;src:url(FONTS/NotoSansJP-Bold.otf)}
@font-face{font-family:K;font-weight:900;src:url(FONTS/NotoSansKR-Black.otf)}
@font-face{font-family:K;font-weight:700;src:url(FONTS/NotoSansKR-Bold.otf)}
*{box-sizing:border-box;margin:0}
html,body{width:100%;height:100%;overflow:hidden}
body{font-family:FAMILY;text-align:center;position:relative}
h1,h2{white-space:nowrap}h2{font-weight:700;line-height:1.35}h1{font-weight:900;line-height:1.2;letter-spacing:-.01em}
.ph{position:absolute;background:#0E0F13;box-shadow:0 40px 110px rgba(0,0,0,.42)}
.ph img{display:block;width:100%}
.is{position:absolute;left:50%;transform:translateX(-50%);background:#000;border-radius:99px}
.su{position:absolute}
"""


def phone(src, w, left, top, device, rotate=0.0, z=1):
    pad, radius = (w * 0.018, w * 0.045) if device == "ipad" else (w * 0.022, w * 0.135)
    pill = (f'<div class=is style="top:{w*.045}px;width:{w*.28}px;height:{w*.078}px"></div>' if device == "iphone" else "")
    return (f'<div class=ph style="width:{w}px;left:{left}px;top:{top}px;padding:{pad}px;border-radius:{radius}px;'
            f'transform:rotate({rotate}deg);z-index:{z}"><img src="{src.as_uri()}" style="border-radius:{radius-pad}px">{pill}</div>')


def crop(src, box, w, left, top, radius, style):
    """素材の一部（左・上・幅・高さを素材に対する割合で）を、幅 w に拡大して置く。"""
    iw, ih = Image.open(src).size
    x, y, bw, bh = box
    full = w / bw
    return (f'<div style="position:absolute;z-index:4;overflow:hidden;left:{left}px;top:{top}px;width:{w}px;'
            f'height:{full*ih/iw*bh}px;border-radius:{radius}px;box-shadow:0 40px 110px rgba(0,0,0,.45);{style}">'
            f'<img src="{src.as_uri()}" style="position:absolute;width:{full}px;left:{-full*x}px;top:{-full*ih/iw*y}px"></div>')


def page(shot, device, lang):
    d = DEVICES[device]
    w, h = d["size"]
    raw = SHOTS / "raw" / device / lang
    small, big = shot[lang]
    ink, accent = shot["ink"], shot["accent"]
    font = d["font"] * shot.get("scale", {}).get(lang, 1)
    sub = font * 0.5
    caption = (f'<div style="position:absolute;z-index:5;left:0;right:0;top:{d["top"]}px">'
               f'<h2 style="font-size:{sub}px;color:{accent}">{small}</h2><h1 style="font-size:{font}px;color:{ink}">{big}</h1></div>')
    top = d["top"] + sub * 1.35 + font * 1.2 + d["gap"]
    body = caption
    if "fan" in shot:
        side, main = w * d["phone"] * 0.68, w * d["phone"] * 0.70
        body += phone(raw / f'{shot["fan"][0]}.png', side, -side * 0.10, top + h * 0.13, device, -6)
        body += phone(raw / f'{shot["fan"][1]}.png', side, w - side * 0.90, top + h * 0.13, device, 6)
        body += phone(raw / f'{shot["id"]}.png', main, (w - main) / 2, top, device, 0, 2)
    elif "sheet" in shot:
        cw = w * 0.9
        body += crop(raw / f'{shot["id"]}.png', shot["sheet"][device], cw, (w - cw) / 2, top, cw * 0.06, "")
    else:
        pw = w * d["phone"]
        body += phone(raw / f'{shot["id"]}.png', pw, (w - pw) / 2, top, device)
        if "zoom" in shot:
            z = shot["zoom"][device]
            zw = w * z["width"]
            body += crop(raw / f'{shot["zoom"]["src"]}.png', z["crop"], zw, (w - zw) / 2, top + h * z["down"], zw * 0.05,
                         f'border:{w*.007}px solid {shot["accent"]};')
    if "mascot" in shot:
        m = shot["mascot"]
        size = w * 0.27
        body += (f'<img class=su src="{(ROOT / "assets/mascot" / f"betta_{m}.png").as_uri()}" '
                 f'style="width:{size}px;right:{w*.02}px;bottom:{h*.015}px;z-index:6">')
    css = CSS.replace("FONTS", (ROOT / "tools/store_screenshots/fonts").as_uri()).replace("FAMILY", "K" if lang == "ko" else "C")
    bg = f'linear-gradient({shot["bg"][0]},{shot["bg"][1]})'
    return f"<!doctype html><meta charset=utf-8><style>{css}</style><body style='background:{bg}'>{body}"


def render(html, size, out):
    with tempfile.TemporaryDirectory() as tmp:
        tmp = pathlib.Path(tmp)
        (tmp / "page.html").write_text(html)
        subprocess.run([CHROME, "--headless", "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars",
                        "--force-device-scale-factor=1", f"--window-size={size[0]},{size[1]}", f"--user-data-dir={tmp}/prof",
                        f"--screenshot={tmp}/shot.png", (tmp / "page.html").as_uri()], check=True, capture_output=True)
        image = Image.open(tmp / "shot.png").convert("RGB")  # ストアは透過つきを受け付けない
    assert image.size == size, image.size
    out.parent.mkdir(parents=True, exist_ok=True)
    image.save(out)


def main():
    args = sys.argv[1:]
    for device in [a for a in args if a in DEVICES] or DEVICES:
        for lang in [a for a in args if a in ("ja", "en", "ko")] or ("ja", "en", "ko"):
            for i, shot in enumerate(CONFIG["shots"], 1):
                out = SHOTS / "v2" / device / lang / f"{i:02}.png"
                render(page(shot, device, lang), DEVICES[device]["size"], out)
                print(out.relative_to(ROOT))


if __name__ == "__main__":
    main()
