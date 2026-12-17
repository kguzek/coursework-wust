# /// script
# requires-python = ">=3.11"
# dependencies = ["Markdown==3.10.2"]
# ///
"""Składa appstore.pdf i aso-analysis.pdf z plików w zrodla/ (Markdown -> HTML -> PDF przez Chrome headless).

Uruchomienie: uv run narzedzia/pdf.py   (z katalogu wyklad/zad2)
"""

import html
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "zrodla"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

CSS = """
@page { size: A4; margin: 16mm 17mm 18mm;
  @bottom-right { content: counter(page); font: 8.5pt -apple-system, sans-serif; color: #8E8E93; } }
* { box-sizing: border-box; }
body { font-family: -apple-system, 'SF Pro Text', 'Helvetica Neue', sans-serif; font-size: 10pt; line-height: 1.5; color: #1C1C1E; }
h1 { font-size: 26pt; letter-spacing: -0.8px; margin: 0 0 4px; color: #1747B8; }
h2 { font-size: 16pt; letter-spacing: -0.3px; margin: 22px 0 8px; color: #1747B8; border-bottom: 2px solid #E5E5EA; padding-bottom: 4px; break-after: avoid; }
h3 { font-size: 12pt; margin: 16px 0 6px; break-after: avoid; }
h4 { font-size: 10.5pt; margin: 12px 0 4px; break-after: avoid; }
p { margin: 6px 0; }
ul, ol { margin: 6px 0; padding-left: 20px; }
li { margin: 2px 0; }
code { font-family: 'SF Mono', Menlo, monospace; font-size: 8.6pt; background: #F2F2F7; padding: 1px 4px; border-radius: 4px; word-break: break-all; }
table { width: 100%; border-collapse: collapse; margin: 8px 0 10px; font-size: 8.8pt; break-inside: auto; }
th { background: #EEF3FD; color: #1747B8; text-align: left; font-weight: 600; }
th, td { border: 1px solid #DADDE3; padding: 5px 7px; vertical-align: top; }
tr { break-inside: avoid; }
.lead { font-size: 13pt; color: #3C3C43; margin: 0; }
.meta { color: #6C6C70; font-size: 9.5pt; margin: 4px 0 16px; }
.hero { display: flex; gap: 22px; align-items: center; background: linear-gradient(135deg, #3D7BEA, #1747B8); color: #fff; border-radius: 18px; padding: 22px 26px; margin: 10px 0 8px; }
.icon-lg { width: 96px; height: 96px; border-radius: 22px; box-shadow: 0 6px 18px rgba(0,0,0,.25); }
.hero-name { font-size: 20pt; font-weight: 700; letter-spacing: -0.4px; }
.hero-sub { font-size: 12pt; opacity: .92; }
.hero-cat { font-size: 9pt; opacity: .75; margin-top: 4px; }
.wide table { font-size: 8pt; }
.small table { font-size: 7.8pt; }
.desc { background: #F7F7FA; border: 1px solid #E5E5EA; border-radius: 12px; padding: 10px 16px; font-size: 9.2pt; line-height: 1.45; }
.desc p { margin: 7px 0; }
.icons { display: flex; gap: 26px; margin: 10px 0; }
.icons figure { margin: 0; text-align: center; font-size: 8.5pt; color: #6C6C70; }
.icons img { width: 118px; height: 118px; border-radius: 26px; display: block; margin: 0 auto 5px; box-shadow: 0 3px 10px rgba(0,0,0,.18); }
.compare { display: flex; gap: 20px; margin: 8px 0 12px; break-inside: avoid; }
.compare > div { flex: 1; background: #F2F2F7; border-radius: 12px; padding: 12px 16px; display: flex; align-items: flex-end; gap: 14px; flex-wrap: wrap; }
.compare img { border-radius: 22.5%; }
.compare .cap { width: 100%; font-size: 8.5pt; color: #6C6C70; }
.shots { display: flex; gap: 10px; margin: 8px 0; break-inside: avoid; }
.shots figure { margin: 0; flex: 1; text-align: center; font-size: 7.8pt; color: #3C3C43; }
.shots img { width: 100%; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,.18); display: block; margin-bottom: 4px; }
.search { background: #fff; border: 1px solid #E5E5EA; border-radius: 16px; padding: 14px; width: 420px; margin: 8px 0 12px; box-shadow: 0 4px 16px rgba(0,0,0,.08); break-inside: avoid; }
.search .row { display: flex; align-items: center; gap: 10px; }
.search .ic { width: 52px; height: 52px; border-radius: 12px; }
.search .txt { flex: 1; }
.search .n { font-weight: 600; font-size: 10pt; }
.search .s { color: #6C6C70; font-size: 8.5pt; }
.search .get { background: #EEF3FD; color: #1F5FD1; font-weight: 700; font-size: 8.5pt; padding: 4px 12px; border-radius: 12px; }
.search .row3 { display: flex; gap: 6px; margin-top: 10px; }
.search .row3 img { width: 33%; border-radius: 6px; border: 1px solid #E5E5EA; }
.pagebreak { break-after: page; }
.keep { break-inside: avoid; }
"""


def fields() -> dict[str, str]:
    text = (ROOT / "metadane.md").read_text(encoding="utf-8")
    return {m[1]: m[2].strip() for m in re.finditer(r"<!-- pole:([\w-]+) -->\n(.*?)\n<!-- /pole -->", text, re.S)}


def description_html(text: str) -> str:
    paragraphs = []
    for block in text.split("\n\n"):
        lines = [html.escape(line) for line in block.split("\n")]
        if lines[0].isupper():
            lines[0] = f"<strong>{lines[0]}</strong>"
        paragraphs.append("<p>" + "<br>".join(lines) + "</p>")
    return "\n".join(paragraphs)


def to_html(md_text: str, title: str) -> str:
    md_text = re.sub(r'<div class="(wide|small|desc)">', r'<div class="\1" markdown="1">', md_text)
    body = markdown.markdown(md_text, extensions=["tables", "md_in_html", "sane_lists"])
    return f'<!doctype html><html lang="pl"><head><meta charset="utf-8"><title>{title}</title><style>{CSS}</style></head><body>{body}</body></html>'


def downscale_screenshots(page: str, tmpdir: Path) -> str:
    """Podmienia pełnowymiarowe zrzuty na mniejsze JPEG-i, żeby PDF nie ważył kilkunastu MB."""
    def replace(match: re.Match) -> str:
        source = ROOT / "screenshots" / match[1]
        small = tmpdir / (source.stem + ".jpg")
        if not small.exists():
            subprocess.run(["sips", "-Z", "900", "-s", "format", "jpeg", "-s", "formatOptions", "82",
                            str(source), "--out", str(small)], check=True, capture_output=True)
        return f'src="{small.as_uri()}"'
    return re.sub(r'src="\.\./screenshots/([\w-]+\.png)"', replace, page)


def print_pdf(page: str, out: Path) -> None:
    tmp = SRC / f".{out.stem}.html"  # w zrodla/, żeby działały względne ścieżki do obrazów
    tmpdir = Path(tempfile.mkdtemp())
    tmp.write_text(downscale_screenshots(page, tmpdir), encoding="utf-8")
    try:
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--allow-file-access-from-files",
             f"--print-to-pdf={out}", tmp.as_uri()],
            check=True, capture_output=True,
        )
    finally:
        tmp.unlink()
        shutil.rmtree(tmpdir)


def demote(md_text: str) -> str:
    """Obniża nagłówki o jeden poziom, żeby rozdział pasował do większego dokumentu."""
    return re.sub(r"^(#+) ", lambda m: "#" + m[1] + " ", md_text, flags=re.M)


if __name__ == "__main__":
    meta = fields()
    aso = (SRC / "aso-analysis.md").read_text(encoding="utf-8")

    main = (SRC / "appstore.md").read_text(encoding="utf-8")
    main = main.replace("<!-- include-opis -->", description_html(meta["opis"]))
    main = main.replace("<!-- include-aso -->", demote(aso))
    print_pdf(to_html(main, "zmykamy.pl w App Store"), ROOT / "appstore.pdf")

    standalone = aso.replace(
        "# Strategia ASO i plan pomiaru\n",
        "# Strategia ASO i plan pomiaru\n\n<p class=\"lead\">zmykamy.pl: analiza dobrych praktyk, doboru słów kluczowych i propozycje dalszej optymalizacji</p>\n\n"
        "<p class=\"meta\">Konrad Guzek · Aplikacje mobilne na platformę iOS, wykład · grudzień 2026 · rozdział dokumentu appstore.pdf</p>\n",
        1,
    )
    print_pdf(to_html(standalone, "Strategia ASO: zmykamy.pl"), ROOT / "aso-analysis.pdf")
    print("Zapisano appstore.pdf i aso-analysis.pdf")
