"""Sprawdza limity App Store dla pól w metadane.md (znaki, a dla słów kluczowych bajty UTF-8).

Uruchomienie: python3 narzedzia/limity.py   (z katalogu wyklad/zad2)
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIMITS = {
    "nazwa": ("znaki", 30),
    "podtytul": ("znaki", 30),
    "promo": ("znaki", 170),
    "opis": ("znaki", 4000),
    "keywords": ("bajty", 100),
    "nazwa-en": ("znaki", 30),
    "podtytul-en": ("znaki", 30),
    "keywords-en": ("bajty", 100),
}

text = (ROOT / "metadane.md").read_text(encoding="utf-8")
fields = {m[1]: m[2].strip() for m in re.finditer(r"<!-- pole:([\w-]+) -->\n(.*?)\n<!-- /pole -->", text, re.S)}

ok = True
for name, (unit, limit) in LIMITS.items():
    value = fields[name]
    size = len(value.encode("utf-8")) if unit == "bajty" else len(value)
    status = "OK" if size <= limit else "ZA DŁUGIE"
    ok &= size <= limit
    extra = f" ({len(value)} znaków)" if unit == "bajty" else ""
    print(f"{name:12} {size:4} / {limit} {unit}{extra}  {status}")

# Słowa kluczowe nie powinny powtarzać słów z nazwy i podtytułu, bo Apple i tak je indeksuje.
for suffix in ("", "-en"):
    taken = set(re.findall(r"\w+", (fields["nazwa" + suffix] + " " + fields["podtytul" + suffix]).lower()))
    keywords = fields["keywords" + suffix].split(",")
    repeated = [k for k in keywords if k.lower() in taken]
    if " " in fields["keywords" + suffix]:
        print(f"keywords{suffix}: spacje po przecinkach marnują bajty")
        ok = False
    if repeated:
        print(f"keywords{suffix}: powtórzone z nazwy/podtytułu: {repeated}")
        ok = False
    if len(set(keywords)) != len(keywords):
        print(f"keywords{suffix}: duplikaty")
        ok = False

sys.exit(0 if ok else 1)
