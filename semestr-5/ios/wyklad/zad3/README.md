# Strategia rozwoju zawodowego (career roadmap)

Indywidualna strategia rozwoju zawodowego na 1, 3 i 10 lat, oparta na Thoughtworks Technology Radar (vol. 34 i 35), Mapie Trendów infuture.institute (edycja 2026) i raportach rynku pracy. Docelowa rola to Platform Engineer / SRE, a w perspektywie 10 lat Principal Platform Engineer albo Head of Platform. Treść zadania jest w pliku [`zadanie.txt`](zadanie.txt).

## Do oddania

| Wymaganie z zadania | Plik |
|---|---|
| `career-roadmap.pdf` (4–7 stron): analiza trendów, docelowa rola, ocena kompetencji, plan rozwoju, refleksja i ryzyko | [`career-roadmap.pdf`](career-roadmap.pdf) (7 stron) |
| Graficzna mapa drogowa z celami i kamieniami milowymi na 1, 3 i 10 lat | w PDF (rozdział 3) oraz osobno: [`roadmap.png`](roadmap.png) |
| Wykaz źródeł z odnośnikami | w PDF (ostatni rozdział, 17 pozycji z klikalnymi linkami) |

## Pozostałe pliki

- [`zrodla/career-roadmap.md`](zrodla/career-roadmap.md): źródło dokumentu w Markdownie
- [`zrodla/roadmap.html`](zrodla/roadmap.html): mapa drogowa w HTML/CSS, wstawiana do PDF-a i eksportowana do PNG
- [`narzedzia/pdf.py`](narzedzia/pdf.py): składa PDF i PNG

## Jak odtworzyć

Z katalogu `wyklad/zad3`:

```sh
uv run narzedzia/pdf.py    # career-roadmap.pdf i roadmap.png (Google Chrome w trybie headless)
```
