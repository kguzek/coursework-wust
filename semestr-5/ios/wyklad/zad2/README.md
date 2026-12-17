# zmykamy.pl w App Store (ASO)

Materiały do publikacji aplikacji [zmykamy.pl](../../zmykamy.pl) w App Store, przygotowane zgodnie z zasadami App Store Optimization.

## Do oddania

| Plik | Zawartość |
|---|---|
| [`appstore.pdf`](appstore.pdf) | Pełny dokument: grupa docelowa, analiza konkurencji, metadane, ikona, grafiki, wymagania techniczne i rozdział o strategii ASO |
| [`aso-analysis.pdf`](aso-analysis.pdf) | Sam rozdział o strategii ASO: nazwa i słowa kluczowe, wyeksponowane funkcje, wyróżniki, pomiar skuteczności, wsparcie narzędzi AI, dalsza optymalizacja |
| [`app-icon.png`](app-icon.png) | Ikona 1024×1024, RGB bez kanału alfa |
| [`screenshots/`](screenshots) | 8 grafik 1320×2868 (iPhone 6,9″), PNG RGB bez kanału alfa |

## Pozostałe pliki

- [`metadane.md`](metadane.md): metadane gotowe do wklejenia do App Store Connect (wersja polska i English U.K.)
- [`ikona/`](ikona): warianty ikony (ciemny, tinted), źródła SVG i poprzednia ikona do porównania
- [`zrodla/`](zrodla): źródła PDF-ów w Markdownie
- [`narzedzia/`](narzedzia): skrypty i surowe zrzuty z symulatora

## Jak odtworzyć

Z katalogu `wyklad/zad2`:

```sh
python3 narzedzia/limity.py          # sprawdza limity pól (bajty dla słów kluczowych)
uv run narzedzia/ikona.py            # rysuje app-icon.png i warianty w ikona/
uv run narzedzia/screenshoty.py      # składa screenshots/ z narzedzia/zrzuty-surowe/
uv run narzedzia/pdf.py              # składa appstore.pdf i aso-analysis.pdf
```

Skrypty do grafik i PDF-ów używają Google Chrome w trybie headless.

Surowe zrzuty pochodzą z aplikacji uruchomionej w symulatorze iPhone'a 17 Pro Max, połączonej z lokalnym backendem. Przykładowe dane (4 konta, wyjazdy, plan, wydatki, galeria) wgrywa `bun narzedzia/seed.ts <katalog ze zdjęciami>`. Konto do logowania: `kuba@demo.zmykamy.pl` / `Zmykamy-demo-2026`. Zdjęcia pochodzą z Wikimedia Commons, a ich licencje są wymienione w załączniku do `appstore.pdf`.
