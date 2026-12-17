# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==12.0.0"]
# ///
"""Składa grafiki do App Store (1320×2868, iPhone 6,9″) z surowych zrzutów symulatora.

Uruchomienie: uv run narzedzia/screenshoty.py   (z katalogu wyklad/zad2)
"""

import html
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "narzedzia" / "zrzuty-surowe"
OUT = ROOT / "screenshots"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
W, H = 1320, 2868

# Kolejność = kolejność w App Store. Pierwsze trzy widać w wynikach wyszukiwania.
SLIDES = [
    ("01-caly-wyjazd", "overview", "Cały wyjazd\nw jednej aplikacji", "Plan, wydatki, zdjęcia i ekipa – zawsze pod ręką", "blue"),
    ("02-rozliczenia", "settlement", "Kto komu ile?\nPoliczone.", "Najmniej przelewów, żeby wyrównać rachunki", "navy"),
    ("03-plan-z-pogoda", "plan", "Plan dzień po dniu\nz pogodą", "Godziny, miejsca i nawigacja jednym stuknięciem", "blue"),
    ("04-wydatki-w-walutach", "expenses", "Płacicie w euro,\nliczycie w złotówkach", "Kurs NBP z dnia wydatku, przeliczony za was", "navy"),
    ("05-wspolna-galeria", "gallery", "Wszystkie zdjęcia\nw jednej galerii", "Koniec z przesyłaniem plików na czacie", "blue"),
    ("06-odliczanie", "ski-overview", "Odliczanie\ndo wyjazdu", "Pogoda, dojazd i lista spraw przed startem", "navy"),
    ("07-pakowanie", "packing-shared", "Wiadomo,\nkto co bierze", "Wspólna lista pakowania z przypisanymi osobami", "blue"),
    ("08-inspiracje", "globe", "Nie wiecie dokąd?\nZakręćcie globusem", "Inspiracje z pogodą i czasem lotu", "navy"),
]

BACKGROUNDS = {
    "blue": "linear-gradient(160deg, #3D7BEA 0%, #1F5FD1 45%, #1747B8 100%)",
    "navy": "linear-gradient(160deg, #1F5FD1 0%, #1747B8 40%, #0F2E7A 100%)",
}

CSS = f"""
* {{ margin: 0; padding: 0; box-sizing: border-box; }}
html, body {{ width: {W}px; height: {H}px; overflow: hidden; }}
body {{ font-family: -apple-system, 'SF Pro Display', 'Helvetica Neue', sans-serif; color: #fff; position: relative; }}
.glow {{ position: absolute; border-radius: 50%; filter: blur(40px); opacity: .35; }}
.glow.a {{ width: 900px; height: 900px; left: -380px; top: -260px; background: #7FB0FF; }}
.glow.b {{ width: 700px; height: 700px; right: -300px; top: 900px; background: #FF7A4D; opacity: .18; }}
.head {{ position: absolute; top: 190px; left: 0; right: 0; padding: 0 90px; text-align: center; }}
.brand {{ display: inline-flex; align-items: center; gap: 22px; font-size: 46px; font-weight: 700; letter-spacing: -0.5px; margin-bottom: 44px; opacity: .95; }}
.brand img {{ width: 84px; height: 84px; border-radius: 19px; box-shadow: 0 8px 24px rgba(0,0,0,.25); }}
h1 {{ font-size: 112px; line-height: 1.04; font-weight: 800; letter-spacing: -3.5px; white-space: pre-line; }}
p {{ margin-top: 34px; font-size: 48px; line-height: 1.25; font-weight: 500; opacity: .88; letter-spacing: -0.3px; }}
.phone {{ position: absolute; left: 50%; transform: translateX(-50%); width: 1010px; border-radius: 132px; padding: 22px;
          background: #0B0D12; box-shadow: 0 60px 120px rgba(0,0,0,.45), inset 0 0 0 4px #2A2E38; }}
.phone img {{ display: block; width: 100%; border-radius: 112px; }}
"""


def slide_html(shot: Path, title: str, subtitle: str, background: str, first: bool) -> str:
    brand = (
        f'<div class="brand"><img src="{(ROOT / "app-icon.png").as_uri()}">zmykamy.pl</div>' if first else ""
    )
    phone_top = 900 if first else 830
    return f"""<!doctype html><html lang="pl"><head><meta charset="utf-8"><style>{CSS}</style></head>
<body style="background:{BACKGROUNDS[background]}">
<div class="glow a"></div><div class="glow b"></div>
<div class="head">{brand}<h1>{html.escape(title)}</h1><p>{html.escape(subtitle)}</p></div>
<div class="phone" style="top:{phone_top}px"><img src="{shot.as_uri()}"></div>
</body></html>"""


def render(page: str, out: Path) -> None:
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp) / "slide.html"
        src.write_text(page, encoding="utf-8")
        raw = Path(tmp) / "raw.png"
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
             "--allow-file-access-from-files", f"--window-size={W},{H}", f"--screenshot={raw}", src.as_uri()],
            check=True, capture_output=True,
        )
        image = Image.open(raw).convert("RGB")  # bez kanału alfa, zgodnie z wymaganiami Apple
        assert image.size == (W, H), image.size
        image.save(out, optimize=True)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for old in OUT.glob("*.png"):
        old.unlink()
    for index, (name, shot, title, subtitle, background) in enumerate(SLIDES):
        render(slide_html(RAW / f"{shot}.png", title, subtitle, background, index == 0), OUT / f"{name}.png")
        print("✓", name)
