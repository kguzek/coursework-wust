# /// script
# requires-python = ">=3.11"
# dependencies = ["Markdown==3.10.2"]
# ///
"""Rysuje roadmap.svg/roadmap.png i składa career-roadmap.pdf z career-roadmap.md.

Uruchomienie z katalogu zad3: uv run zrodla/generuj.py
"""

import subprocess
from html import escape
from pathlib import Path

import markdown

SRC = Path(__file__).resolve().parent
OUT = SRC.parent
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

HORIZONS = [
    ("Najbliższy rok", "2027", "#9CC3E6", "#4F86B8", [
        ("III 2027", "temat pracy\ninżynierskiej"),
        ("VI 2027", "certyfikat CKA"),
        ("IX 2027", "homelab na\nKubernetesie"),
        ("XII 2027", "operator\nw Go"),
    ]),
    ("Do 3 lat", "2028–2029", "#4A87BF", "#336FA6", [
        ("II 2028", "obrona pracy\ninżynierskiej"),
        ("2028", "pierwszy etat\n(Platform / SRE)"),
        ("X 2028", "studia\nII stopnia"),
        ("2029", "CKS, RHCSA,\nopen source"),
    ]),
    ("Do 10 lat", "2030–2036", "#1F5A8F", "#1F5A8F", [
        ("2030", "dyplom\nmagisterski"),
        ("2031", "Senior"),
        ("2033", "Staff\nEngineer"),
        ("2036", "Principal Platform\nEngineer albo\nHead of Platform"),
    ]),
]

W, H = 1000, 335


def roadmap_svg() -> str:
    axis, left, seg = 205, 40, 300
    font = "font-family=\"'Helvetica Neue', Helvetica, Arial, sans-serif\""
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" {font}>',
           f'<rect width="{W}" height="{H}" fill="#fff"/>']
    for i, (name, years, color, dark, items) in enumerate(HORIZONS):
        x0 = left + i * seg
        out.append(f'<path d="M{x0 + 5} 58 v-7 H{x0 + seg - 5} v7" fill="none" stroke="#999" stroke-width="1.2"/>')
        out.append(f'<text x="{x0 + seg / 2}" y="38" text-anchor="middle" font-size="17" fill="#222">'
                   f'<tspan font-weight="600">{name}</tspan><tspan fill="#666"> · {years}</tspan></text>')
        out.append(f'<line x1="{x0}" y1="{axis}" x2="{x0 + seg}" y2="{axis}" stroke="{color}" stroke-width="7"/>')
        for j, (date, text) in enumerate(items):
            x = x0 + 38 + j * 75
            up = j % 2 == 0
            lines = text.split("\n")
            if up:
                y_end, y_text = axis - 36, axis - 44 - 19 * len(lines)
            else:
                y_end, y_text = axis + 36, axis + 56
            last = i == len(HORIZONS) - 1 and j == len(items) - 1
            out.append(f'<line x1="{x}" y1="{axis}" x2="{x}" y2="{y_end}" stroke="#bbb" stroke-width="1"/>')
            out.append(f'<circle cx="{x}" cy="{axis}" r="{8 if last else 6.5}" fill="{color if last else "#fff"}" '
                       f'stroke="{color}" stroke-width="3"/>')
            out.append(f'<text x="{x}" y="{y_text}" text-anchor="middle" font-size="15" fill="#222">'
                       f'<tspan x="{x}" font-weight="600" fill="{dark}">{date}</tspan>'
                       + "".join(f'<tspan x="{x}" dy="19">{escape(l)}</tspan>' for l in lines) + "</text>")
    out.append("</svg>")
    return "\n".join(out)


CSS = """
@page { size: A4; margin: 22mm 22mm 20mm;
  @bottom-center { content: counter(page); font: 9.5pt Charter, Georgia, serif; color: #444; } }
body { font-family: Charter, Georgia, serif; font-size: 10.8pt; line-height: 1.42; color: #111; }
.header { margin-bottom: 18px; }
.header h1 { font-size: 17pt; margin: 0 0 4px; font-weight: bold; }
.header p { margin: 0; color: #333; }
h2 { font-size: 13pt; margin: 20px 0 6px; break-after: avoid; }
h3 { font-size: 11pt; margin: 14px 0 4px; break-after: avoid; }
p { margin: 0 0 7px; text-align: justify; hyphens: auto; }
ul, ol { margin: 4px 0 8px; padding-left: 22px; }
li { margin: 2px 0; }
a { color: inherit; text-decoration: none; }
table { width: 100%; border-collapse: collapse; margin: 8px 0 12px; font-size: 9.4pt; line-height: 1.32;
  border-top: 1.2px solid #111; border-bottom: 1.2px solid #111; }
thead th { border-bottom: 0.7px solid #111; text-align: left; font-weight: bold; }
th, td { padding: 4px 7px 4px 0; vertical-align: top; }
tr { break-inside: avoid; }
figure { margin: 10px 0 14px; break-inside: avoid; }
figure img { width: 100%; }
figcaption { font-size: 9.4pt; color: #333; margin-top: 4px; text-align: center; }
.zrodla { font-size: 9.2pt; line-height: 1.35; }
.zrodla li { word-break: break-word; }
.zrodla a { color: #1F4E8C; }
"""


def chrome(*args: str) -> None:
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files",
                    *args], check=True, capture_output=True)


if __name__ == "__main__":
    svg = SRC / "roadmap.svg"
    svg.write_text(roadmap_svg(), encoding="utf-8")
    chrome(f"--window-size={W},{H}", "--force-device-scale-factor=3", f"--screenshot={OUT / 'roadmap.png'}", svg.as_uri())

    md = (SRC / "career-roadmap.md").read_text(encoding="utf-8")
    body = markdown.markdown(md, extensions=["tables", "md_in_html", "sane_lists"])
    page = SRC / ".career-roadmap.html"
    page.write_text(f'<!doctype html><html lang="pl"><head><meta charset="utf-8"><title>Strategia rozwoju zawodowego'
                    f'</title><style>{CSS}</style></head><body>{body}</body></html>', encoding="utf-8")
    try:
        chrome("--no-pdf-header-footer", f"--print-to-pdf={OUT / 'career-roadmap.pdf'}", page.as_uri())
    finally:
        page.unlink()
    print("roadmap.png, career-roadmap.pdf")
