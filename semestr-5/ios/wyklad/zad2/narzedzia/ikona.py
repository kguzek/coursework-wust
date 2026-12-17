# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==12.0.0"]
# ///
"""Rysuje ikonę aplikacji (SVG -> PNG przez Chrome headless) w wariantach: jasnym, ciemnym i tinted.

Uruchomienie: uv run narzedzia/ikona.py   (z katalogu wyklad/zad2)
"""

import math
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SIZE = 1024


def pin_path(cx: float, cy: float, r: float, tip: float) -> str:
    """Kształt pinezki: okrąg o środku (cx, cy) i promieniu r, zwężający się do czubka w (cx, cy + tip)."""
    theta = math.acos(r / tip)  # kąt między osią w dół a punktem styczności
    lx, ly = cx - r * math.sin(theta), cy + r * math.cos(theta)
    rx, ry = cx + r * math.sin(theta), ly
    tx, ty = cx, cy + tip
    # Proste boki styczne do okręgu, czubek lekko zaokrąglony.
    t = 0.9  # gdzie na bokach zaczyna się zaokrąglenie czubka
    ax, ay = rx + (tx - rx) * t, ry + (ty - ry) * t
    bx, by = lx + (tx - lx) * t, ly + (ty - ly) * t
    return (
        f"M{lx:.1f},{ly:.1f} "
        f"A{r},{r} 0 1 1 {rx:.1f},{ry:.1f} "
        f"L{ax:.1f},{ay:.1f} Q{tx:.1f},{ty:.1f} {bx:.1f},{by:.1f} Z"
    )


def svg(variant: str) -> str:
    if variant == "light":
        bg = '<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3D7BEA"/><stop offset="1" stop-color="#1747B8"/></linearGradient>'
        background, glyph, pin, hole, route = "url(#bg)", "#FFFFFF", "#FF7A4D", "#FFFFFF", "#FFFFFF"
    elif variant == "dark":
        bg = '<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1B1F2A"/><stop offset="1" stop-color="#0B0D12"/></linearGradient>'
        background, glyph, pin, hole, route = "url(#bg)", "#4D8DFF", "#FF7A4D", "#0F1219", "#4D8DFF"
    else:  # tinted: skala szarości, system nakłada kolor
        bg = '<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1A1A1A"/><stop offset="1" stop-color="#000000"/></linearGradient>'
        background, glyph, pin, hole, route = "url(#bg)", "#D9D9D9", "#FFFFFF", "#000000", "#D9D9D9"

    stroke = 118
    # „Z” jako trasa: górna belka, przekątna i dolna belka, która przechodzi w kropki prowadzące do pinezki.
    z = f'<path d="M222,300 H610 L252,712 H480" fill="none" stroke="{glyph}" stroke-width="{stroke}" stroke-linecap="round" stroke-linejoin="round"/>'
    dots = "".join(
        f'<circle cx="{x}" cy="712" r="26" fill="{route}"/>' for x in (588, 664)
    )
    pin_shape = pin_path(cx=752, cy=500, r=136, tip=232)
    pin_el = (
        f'<path d="{pin_shape}" fill="{pin}"/>'
        f'<circle cx="752" cy="500" r="54" fill="{hole}"/>'
    )
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" viewBox="0 0 {SIZE} {SIZE}">
<defs>{bg}</defs>
<rect width="{SIZE}" height="{SIZE}" fill="{background}"/>
{z}{dots}{pin_el}
</svg>"""


def render(svg_text: str, out: Path) -> None:
    with tempfile.TemporaryDirectory() as tmp:
        html = Path(tmp) / "icon.html"
        html.write_text(
            f'<!doctype html><html><body style="margin:0;background:#000">{svg_text}</body></html>',
            encoding="utf-8",
        )
        raw = Path(tmp) / "raw.png"
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
             f"--window-size={SIZE},{SIZE}", f"--screenshot={raw}", html.as_uri()],
            check=True, capture_output=True,
        )
        # App Store odrzuca ikony z kanałem alfa, więc zapisujemy czyste RGB.
        Image.open(raw).convert("RGB").crop((0, 0, SIZE, SIZE)).save(out, optimize=True)


if __name__ == "__main__":
    (ROOT / "ikona").mkdir(exist_ok=True)
    for variant in ("light", "dark", "tinted"):
        (ROOT / "ikona" / f"app-icon-{variant}.svg").write_text(svg(variant), encoding="utf-8")
        render(svg(variant), ROOT / "ikona" / f"app-icon-{variant}.png")
    render(svg("light"), ROOT / "app-icon.png")
    print("Zapisano app-icon.png i warianty w ikona/")
