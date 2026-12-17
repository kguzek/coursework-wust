# /// script
# requires-python = ">=3.11"
# dependencies = ["Markdown==3.10.2"]
# ///
"""Składa career-roadmap.pdf i roadmap.png z plików w zrodla/ (Markdown -> HTML -> Chrome headless).

Uruchomienie: uv run narzedzia/pdf.py   (z katalogu wyklad/zad3)
"""

import re
import subprocess
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "zrodla"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
BRAND = "#0F766E"

CSS = """
@page { size: A4; margin: 15mm 16mm 16mm;
  @bottom-left { content: "Konrad Guzek · Aplikacje mobilne na platformę iOS, wykład · grudzień 2026"; font: 7.5pt -apple-system, sans-serif; color: #8E8E93; }
  @bottom-right { content: counter(page) " / " counter(pages); font: 8pt -apple-system, sans-serif; color: #8E8E93; } }
* { box-sizing: border-box; }
body { font-family: -apple-system, 'SF Pro Text', 'Helvetica Neue', sans-serif; font-size: 9.6pt; line-height: 1.45; color: #1C1C1E; }
h1 { font-size: 23pt; letter-spacing: -0.6px; margin: 0 0 2px; color: BRAND; }
h2 { font-size: 14.5pt; letter-spacing: -0.2px; margin: 16px 0 6px; color: BRAND; border-bottom: 2px solid #E5E5EA; padding-bottom: 3px; break-after: avoid; }
h3 { font-size: 11pt; margin: 11px 0 4px; break-after: avoid; }
p { margin: 5px 0; }
ul, ol { margin: 4px 0; padding-left: 18px; }
li { margin: 1.5px 0; }
a { color: BRAND; text-decoration: none; }
code { font-family: 'SF Mono', Menlo, monospace; font-size: 8.2pt; background: #F2F2F7; padding: 1px 3px; border-radius: 3px; }
table { width: 100%; border-collapse: collapse; margin: 6px 0 8px; font-size: 8.3pt; line-height: 1.35; }
th { background: #E6F4F1; color: BRAND; text-align: left; font-weight: 600; }
th, td { border: 1px solid #D5DCDB; padding: 4px 6px; vertical-align: top; }
tr { break-inside: avoid; }
.lead { font-size: 12pt; color: #3C3C43; margin: 0; }
.meta { color: #6C6C70; font-size: 9pt; margin: 3px 0 10px; }
.box { background: #F4F8F7; border: 1px solid #D5E6E2; border-radius: 10px; padding: 7px 13px; margin: 8px 0; }
.small table { font-size: 7.9pt; }
.refs { font-size: 7.9pt; line-height: 1.35; }
.refs li { margin: 1px 0; word-break: break-word; }
.pagebreak { break-after: page; }
.keep { break-inside: avoid; }
""".replace("BRAND", BRAND)

ROADMAP_PAGE_CSS = "@page { size: A4 landscape; margin: 0; } body { margin: 0; padding: 18px; background: #fff; }"


def to_html(md_text: str, title: str) -> str:
    md_text = re.sub(r'<div class="([\w ]+)">', r'<div class="\1" markdown="1">', md_text)
    body = markdown.markdown(md_text, extensions=["tables", "md_in_html", "sane_lists"])
    return f'<!doctype html><html lang="pl"><head><meta charset="utf-8"><title>{title}</title><style>{CSS}</style></head><body>{body}</body></html>'


def chrome(*args: str) -> None:
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files", *args],
                   check=True, capture_output=True)


if __name__ == "__main__":
    roadmap = (SRC / "roadmap.html").read_text(encoding="utf-8")

    # Graficzna mapa drogowa jako osobny PNG (2x, do slajdów i README)
    tmp = SRC / ".roadmap.html"
    tmp.write_text(f'<!doctype html><html lang="pl"><head><meta charset="utf-8"><style>{CSS}{ROADMAP_PAGE_CSS}</style></head>'
                   f'<body>{roadmap}</body></html>', encoding="utf-8")
    try:
        chrome("--window-size=1240,425", "--force-device-scale-factor=2", f"--screenshot={ROOT / 'roadmap.png'}", tmp.as_uri())
    finally:
        tmp.unlink()

    # Dokument
    doc = (SRC / "career-roadmap.md").read_text(encoding="utf-8").replace("<!-- include-roadmap -->", roadmap)
    tmp = SRC / ".career-roadmap.html"
    tmp.write_text(to_html(doc, "Strategia rozwoju zawodowego: Konrad Guzek"), encoding="utf-8")
    try:
        chrome("--no-pdf-header-footer", f"--print-to-pdf={ROOT / 'career-roadmap.pdf'}", tmp.as_uri())
    finally:
        tmp.unlink()
    print("Zapisano career-roadmap.pdf i roadmap.png")
