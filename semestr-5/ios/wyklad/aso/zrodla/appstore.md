# zmykamy.pl w App Store

<p class="lead">Materiały do publikacji aplikacji: analiza rynku, metadane, grafiki i strategia ASO</p>

<p class="meta">Konrad Guzek · Aplikacje mobilne na platformę iOS, wykład · grudzień 2026</p>

<div class="hero">
<img src="../app-icon.png" class="icon-lg">
<div>
<div class="hero-name">Zmykamy: planer podróży</div>
<div class="hero-sub">Wspólne wydatki i plan wyjazdu</div>
<div class="hero-cat">Podróże · Finanse</div>
</div>
</div>

## Aplikacja w skrócie

Zmykamy to aplikacja na iPhone'a do planowania wspólnych wyjazdów, zaprojektowana i zbudowana w zadaniu 1 (projekt zespołowy). Zastępuje zestaw narzędzi, którego grupy używają dziś na wyjazdach: czat, arkusz z wydatkami, osobną aplikację do rozliczeń, notatki z kodami i rezerwacjami oraz kilka miejsc ze zdjęciami.

W wersji 1.0 aplikacja ma:

- **plan dzień po dniu** z godzinami, miejscami, prognozą pogody i nawigacją;
- **wspólne wydatki** w wielu walutach z kursem NBP, skanowanie paragonów i rozliczenie najmniejszą liczbą przelewów, z numerem BLIK albo kontem odbiorcy;
- **przygotowanie do wyjazdu:** odliczanie, zadania z terminami, prywatną i wspólną listę pakowania;
- **dokumenty i notatki** z możliwością przypięcia;
- **wspólną galerię** zdjęć i filmów z importem z Google Photos;
- **głosowania**, kalkulator walut i przelicznik jednostek;
- **zaproszenia** linkiem, kodem QR i e-mailem;
- **globus z inspiracjami** do losowania celu podróży.

Wszystko, co opisują ten dokument i grafiki, jest zaimplementowane. Zrzuty ekranu pochodzą z działającej aplikacji uruchomionej z przykładowymi danymi.

## Analiza rynku i grupy docelowej

### Grupa docelowa

Główna grupa to **Polacy w wieku 19–35 lat, którzy wyjeżdżają w grupach 3–8 osób**: na city break tanimi liniami, majówkę, narty, sylwestra albo wakacje ze znajomymi. W takiej grupie zwykle jest jedna osoba, która „wszystko ogarnia”, i to ona najczęściej instaluje aplikację, a potem zaprasza resztę.

| Persona | Sytuacja | Najważniejsze potrzeby |
|---|---|---|
| **Organizatorka Ola**, 24 lata, studentka | Organizuje wyjazd na narty dla 6 osób; plan jest w notatkach, rezerwacje w mailach, a ustalenia giną w czacie | Jedno miejsce na plan i rezerwacje, łatwe zaproszenie reszty, wspólne decyzje bez kłótni |
| **Rozliczający Michał**, 29 lat, pracuje | Na każdym wyjeździe płaci za wszystko, a potem tydzień wylicza w arkuszu, kto ile oddaje; część płatności jest w euro | Uczciwy podział, przeliczenie walut, jak najmniej przelewów, szybka płatność BLIK |
| **Uczestniczka Zosia**, 21 lat | Nie planuje, ale chce na miejscu wiedzieć, gdzie i o której jest zbiórka, mieć bilety i kod do mieszkania pod ręką, nawet bez internetu | Szybki podgląd planu, dokumenty i notatki offline, nawigacja jednym stuknięciem, wspólne zdjęcia |

Wspólne potrzeby całej grupy:

1. **Mniej narzędzi.** Dziś plan, pieniądze i zdjęcia leżą w trzech albo czterech aplikacjach.
2. **Spokój z pieniędzmi.** Rozliczenia po wyjeździe to najczęstsze źródło niezręcznych sytuacji.
3. **Dostęp na miejscu.** Bilety, adresy i kody muszą być dostępne od razu, także bez zasięgu.
4. **Wspólne decyzje.** Restauracja, skipass czy atrakcja powinny dać się ustalić bez długiej dyskusji w czacie.

Sygnały z wyszukiwań to potwierdzają. W Google Trends dla Polski z ostatnich 5 lat „splitwise” ma średnio 22 punkty, czyli wyraźnie więcej niż ogólne frazy typu „podział kosztów” (2 pkt.). Ludzie szukają więc konkretnego narzędzia do rozliczeń, którego używają obok planowania. Z kolei fraza „plan podróży” (28 pkt.) wyraźnie wygrywa z „planer podróży” (bliskim zeru), co wpłynęło na dobór słów w nazwie i podtytule (zob. rozdział o strategii ASO).

### Konkurencja w App Store

Przeanalizowałem sześć aplikacji z dwóch grup: planerów podróży i aplikacji do rozliczeń. Dane pochodzą z polskiego App Store (stan na 16.12.2026). Domyślnie polski sklep wyświetla metadane w języku English (U.K.), więc dodatkowo sprawdziłem, czy aplikacja ma polską wersję strony.

<div class="wide">

| Aplikacja | Nazwa i podtytuł (w PL) | Kategoria | Ocena (PL) | Polska strona | Pierwsze grafiki |
|---|---|---|---|---|---|
| **Splitwise** | „Splitwise” / „Split expenses with friends” | Finanse | 4,2 (1,3 tys.) | Nie (sama aplikacja ma PL) | Ramka iPhone'a z notchem, biały nagłówek nad zrzutem, tło low-poly: „Track balances”, „Organize expenses”, „Add expenses easily” |
| **tricount** | „tricount - Wspólne wydatki” / „Ze znajomymi i na wakacje” | Finanse | 4,9 (3,2 tys.) | Tak, pełna | Niebieskie tło, zdjęcia ludzi i pływające karty interfejsu: „Najłatwiejszy sposób, żeby podzielić rachunki” z plakietką „Za darmo. Bez limitów. Bez reklam.” |
| **Settle Up** | „Settle Up - Group Expenses” / brak | Finanse | 4,9 (834) | Opis i grafiki tak, nazwa nie | Pastelowe gradienty, ramka z Dynamic Island: „Sprawdź, kto teraz płaci”, „Błyskawicznie dodawaj wydatki” |
| **Wanderlog** | „Wanderlog - Planer Podróży” / „Wakacje i Planowanie” | Podróże | 4,8 (385) | Częściowa: tekst PL, grafiki EN, aplikacja tylko EN | Jednolite koralowe, czerwone i niebieskie tła, przycięta ramka: „Your travel plans and itinerary, simplified” |
| **TripIt** | „TripIt: Travel Planner” / „Trip & Holiday Organiser” | Podróże | 4,8 (797) | Nie | Niebieskie ilustracje, przechylona ramka, wstęga „20 Years of TripIt”, na 3. grafice „4.8 Stars – 200k+ ratings” i loga mediów |
| **Polarsteps** | „Polarsteps” / „Travel Planner & Tracker” | Podróże | 4,9 (295) | Nie | Zdjęcie dłoni z telefonem i odznaka „App of the Day”, potem „AI-powered itinerary planner” na beżowym tle |

</div>

**Co robią dobrze:**

- **tricount** ma najlepszą polską stronę: polską frazę w nazwie („Wspólne wydatki”), konkretne korzyści na grafikach i wyraźne „za darmo, bez reklam”, które rozwiewa najczęstszą obawę. Ma też najwięcej ocen w Polsce.
- **TripIt** i **Polarsteps** wykorzystują dowód społeczny: liczbę ocen, nagrody Apple i wzmianki w mediach.
- **Wanderlog** wpisał do polskiej nazwy dokładnie frazę „Planer Podróży” i ma kategorię Podróże, więc zajmuje polskie zapytania o planowanie.
- Wszyscy pokazują na grafikach prawdziwe ekrany z realistycznymi danymi i krótkimi nagłówkami.

**Słabe strony, które może wykorzystać zmykamy.pl:**

- **Nikt nie łączy planu z rozliczeniami.** Planery nie liczą wspólnych wydatków, a aplikacje do rozliczeń nie mają planu ani dokumentów. Grupa musi instalować dwie aplikacje.
- **Słaba polska lokalizacja.** Trzy z sześciu aplikacji nie mają polskiej strony. Wanderlog ma polski opis z błędami („na mapa podróży”, „dla turysta”), który wygląda na tłumaczenie maszynowe, zrzuty po angielsku i interfejs tylko po angielsku. tricount zostawił w polskim opisie nieprzetłumaczony nagłówek „Why Choose tricount”.
- **Brak polskich realiów.** Nikt nie pokazuje kursu NBP, BLIK-a ani złotówek na grafikach (wyjątkiem są salda w zł u Settle Up).
- **Zrzuty z jednego kraju.** Splitwise, TripIt i Polarsteps pokazują amerykańskie albo uniwersalne przykłady, z którymi polski użytkownik się nie utożsamia.

### Wyróżniki zmykamy.pl

1. **Cały wyjazd w jednej aplikacji:** plan, pieniądze, dokumenty, pakowanie i zdjęcia dla całej grupy, bez drugiej aplikacji do rozliczeń.
2. **Rozliczenie dopasowane do Polski:** kurs NBP z dnia wydatku, saldo w złotówkach, BLIK lub numer konta odbiorcy przy każdym przelewie i najmniejsza liczba przelewów („3 zamiast 28”).
3. **Plan, który pomaga na miejscu:** pogoda dla każdego dnia i miejsca, nawigacja w Apple Maps, Google Maps albo Waze, przypięte kody i notatki, działanie bez internetu.
4. **Decyzje razem:** głosowania, których wynik trafia prosto do planu dnia.
5. **Po polsku od początku:** interfejs, teksty i potoczny ton („Zmykamy”, „ekipa”, „Kto komu ile?”).

## Metadane App Store

Metadane przygotowałem dla lokalizacji polskiej. Długości policzył skrypt `narzedzia/limity.py`, który pole słów kluczowych liczy w bajtach UTF-8, tak jak App Store Connect.

| Pole | Treść | Długość | Limit |
|---|---|---|---|
| Nazwa | **Zmykamy: planer podróży** | 23 znaki | 30 znaków |
| Podtytuł | **Wspólne wydatki i plan wyjazdu** | 30 znaków | 30 znaków |
| Tekst promocyjny | Narty, sylwester albo majówka ze znajomymi? Zaplanujcie wyjazd razem: plan dnia z pogodą, wspólna kasa i galeria zdjęć. Bez arkuszy i chaosu na czacie. | 151 znaków | 170 znaków |
| Słowa kluczowe | `rozliczenia,podział,kosztów,dzielenie,rachunków,kto,komu,ile,wycieczka,wakacje,pakowanie,znajomi` | 99 bajtów (96 znaków) | 100 bajtów |
| Kategoria główna | **Podróże** (Travel) | | |
| Kategoria dodatkowa | **Finanse** (Finance) | | |
| Opis | poniżej | 2662 znaki | 4000 znaków |

**Kategorie.** Główna kategoria to Podróże, bo według definicji Apple obejmuje aplikacje do „planowania, kupowania lub śledzenia” podróży, a planowanie jest rdzeniem aplikacji. Tu są też planery, z którymi aplikacja konkuruje o pozycje w rankingach i na karcie Podróże. Dodatkowa kategoria to Finanse, w której są Splitwise, tricount i Settle Up. Tę kategorię wybiorą osoby, które szukają przede wszystkim rozliczeń.

**Lokalizacja English (U.K.).** Polski sklep uwzględnia w wyszukiwaniu także domyślną lokalizację English (U.K.), więc przygotowałem dla niej drugi zestaw pól:

| Pole | Treść | Długość |
|---|---|---|
| Nazwa | Zmykamy: Group Trip Planner | 27/30 |
| Podtytuł | Split costs & plan together | 27/30 |
| Słowa kluczowe | `travel,itinerary,holiday,expense,bill,splitter,settle,debts,packing,friends,currency,weather` | 92/100 bajtów |

### Opis aplikacji

<div class="desc">

<!-- include-opis -->

</div>

## Materiały graficzne

### Ikona

<div class="icons">
<figure><img src="../app-icon.png"><figcaption>Domyślna (<code>app-icon.png</code>)</figcaption></figure>
<figure><img src="../ikona/app-icon-dark.png"><figcaption>Ciemna</figcaption></figure>
<figure><img src="../ikona/app-icon-tinted.png"><figcaption>Tinted (system nakłada kolor)</figcaption></figure>
</div>

Ikona to litera „Z” narysowana jak trasa. Dolna kreska przechodzi w kropki, które prowadzą do pomarańczowej pinezki, czyli celu podróży. Znak łączy markę (Z jak Zmykamy) z tym, co robi aplikacja (wspólna droga do jednego miejsca). Założenia projektu:

- **Jeden prosty znak bez tekstu.** Zgodnie z wytycznymi Apple ikona nie zawiera nazwy ani drobnych detali, więc jest czytelna nawet przy 29 pt w ustawieniach.
- **Kolory marki.** Niebieski gradient (#3D7BEA → #1747B8) pochodzi z palety aplikacji. Pomarańczowa pinezka (#FF7A4D) jest kolorem dopełniającym, który odróżnia ikonę od innych niebieskich ikon w kategorii Podróże.
- **Duże, proste kształty.** W iOS 26 system nakłada na ikony efekt Liquid Glass i sam wydziela warstwy z płaskiego PNG. Duże jednolite kształty dobrze to znoszą.
- **Warianty.** Ciemny i tinted są przygotowane, żeby ikona dobrze wyglądała przy każdym wyglądzie ekranu początkowego.

Ikona rozwija dotychczasowy znak z projektu zespołowego. Poprzednia wersja przy małych rozmiarach czytała się jak „Zo”, bo pinezka stała obok litery jak kolejny znak. Nowa wersja łączy literę z pinezką trasą i wyróżnia pinezkę kolorem:

<div class="compare">
<div><img src="../ikona/poprzednia-ikona.png" style="width:120px"><img src="../ikona/poprzednia-ikona.png" style="width:60px"><img src="../ikona/poprzednia-ikona.png" style="width:40px"><div class="cap">Poprzednia ikona (wariant A do testu A/B)</div></div>
<div><img src="../app-icon.png" style="width:120px"><img src="../app-icon.png" style="width:60px"><img src="../app-icon.png" style="width:40px"><div class="cap">Nowa ikona (wariant B)</div></div>
</div>

### Grafiki prezentacyjne

Przygotowałem 8 grafik (Apple pozwala na 1–10). Każda pokazuje prawdziwy ekran aplikacji w ramce telefonu z krótkim nagłówkiem o korzyści i jednym zdaniem rozwinięcia. Kolejność odpowiada ważności. Trzy pierwsze grafiki pokazują oba filary aplikacji, plan i pieniądze, i to je użytkownik widzi w wynikach wyszukiwania.

<div class="shots">
<figure><img src="../screenshots/01-caly-wyjazd.png"><figcaption>1. Cały wyjazd w jednej aplikacji</figcaption></figure>
<figure><img src="../screenshots/02-rozliczenia.png"><figcaption>2. Kto komu ile? Policzone.</figcaption></figure>
<figure><img src="../screenshots/03-plan-z-pogoda.png"><figcaption>3. Plan dzień po dniu z pogodą</figcaption></figure>
<figure><img src="../screenshots/04-wydatki-w-walutach.png"><figcaption>4. Płacicie w euro, liczycie w złotówkach</figcaption></figure>
</div>
<div class="shots">
<figure><img src="../screenshots/05-wspolna-galeria.png"><figcaption>5. Wszystkie zdjęcia w jednej galerii</figcaption></figure>
<figure><img src="../screenshots/06-odliczanie.png"><figcaption>6. Odliczanie do wyjazdu</figcaption></figure>
<figure><img src="../screenshots/07-pakowanie.png"><figcaption>7. Wiadomo, kto co bierze</figcaption></figure>
<figure><img src="../screenshots/08-inspiracje.png"><figcaption>8. Nie wiecie dokąd? Zakręćcie globusem</figcaption></figure>
</div>

| # | Nagłówek | Rozwinięcie | Ekran | Dlaczego w tym miejscu |
|---|---|---|---|---|
| 1 | Cały wyjazd w jednej aplikacji | Plan, wydatki, zdjęcia i ekipa – zawsze pod ręką | Przegląd wyjazdu w trakcie (dzień 3/7) | Główna obietnica i wyróżnik; z logo dla rozpoznawalności |
| 2 | Kto komu ile? Policzone. | Najmniej przelewów, żeby wyrównać rachunki | Rozliczenie: 3 przelewy zamiast 28 | Największy problem grupy; przyciąga użytkowników aplikacji do rozliczeń |
| 3 | Plan dzień po dniu z pogodą | Godziny, miejsca i nawigacja jednym stuknięciem | Plan dnia z prognozą | Drugi filar, czyli planowanie; domyka trójkę widoczną w wynikach wyszukiwania |
| 4 | Płacicie w euro, liczycie w złotówkach | Kurs NBP z dnia wydatku, przeliczony za was | Lista wydatków w EUR przeliczonych na PLN | Polski wyróżnik, którego nie pokazuje konkurencja |
| 5 | Wszystkie zdjęcia w jednej galerii | Koniec z przesyłaniem plików na czacie | Galeria pogrupowana według dni i miejsc | Emocjonalna wartość wyjazdu |
| 6 | Odliczanie do wyjazdu | Pogoda, dojazd i lista spraw przed startem | Przegląd wyjazdu za 38 dni | Pokazuje, że aplikacja przydaje się już przed wyjazdem |
| 7 | Wiadomo, kto co bierze | Wspólna lista pakowania z przypisanymi osobami | Wspólna lista pakowania | Konkretny, codzienny problem grupy |
| 8 | Nie wiecie dokąd? Zakręćcie globusem | Inspiracje z pogodą i czasem lotu | Globus z losowaniem celu | Element zaskoczenia na końcu, punkt wejścia dla osób bez planu |

<div class="keep">
<p><strong>Podgląd w wynikach wyszukiwania</strong> (tak wygląda pierwsze wrażenie, zanim ktoś otworzy stronę aplikacji):</p>
<div class="search">
<div class="row"><img src="../app-icon.png" class="ic"><div class="txt"><div class="n">Zmykamy: planer podróży</div><div class="s">Wspólne wydatki i plan wyjazdu</div></div><div class="get">Pobierz</div></div>
<div class="row3"><img src="../screenshots/01-caly-wyjazd.png"><img src="../screenshots/02-rozliczenia.png"><img src="../screenshots/03-plan-z-pogoda.png"></div>
</div>
</div>

**Dane na zrzutach.** Zrzuty zrobiłem w symulatorze iPhone'a 17 Pro Max w działającej aplikacji, połączonej z lokalnym backendem z przykładowymi danymi. Osoby (Kuba, Ola, Michał, Zosia) są fikcyjne. Pogoda pochodzi z prawdziwej prognozy, a kursy walut z prawdziwej tabeli NBP. Zdjęcia w galerii i na okładkach to zdjęcia z Wikimedia Commons na licencjach Creative Commons; autorzy są wymienieni w załączniku. Pasek statusu ma ujednoliconą godzinę 9:41 i pełną baterię, zgodnie z praktyką Apple. Grafiki nie pokazują żadnej funkcji, której nie ma w aplikacji.

### Wymagania techniczne Apple

| Element | Wymaganie Apple | Przygotowany materiał |
|---|---|---|
| Zrzuty iPhone | Grupa „iPhone with Dynamic Island (large)”: 1320×2868, 1290×2796 lub 1260×2736 px. Bez niej wymagana jest grupa „Face ID (large)” (1284×2778 lub 1242×2688), a pozostałe rozmiary Apple skaluje | 8 plików PNG 1320×2868 (iPhone 17 Pro Max), które Apple przeskaluje dla mniejszych ekranów |
| Format zrzutów | JPEG lub PNG, bez kanału alfa i przezroczystości, 1–10 na rozmiar urządzenia | PNG RGB bez kanału alfa (sprawdzone na plikach) |
| Treść zrzutów | Aplikacja w użyciu, a nie sam ekran tytułowy czy logowania; nakładki tekstowe dozwolone (2.3.3) | Ekrany z danymi, nagłówki nad ramką telefonu |
| Ikona | 1024×1024 px, kwadrat bez zaokrąglonych rogów (system sam nakłada maskę), bez kanału alfa; warianty dark i tinted | `app-icon.png` 1024×1024 RGB bez alfy, z wariantami ciemnym i tinted |
| iPad | Jeśli aplikacja działa na iPadzie, wymagane są zrzuty 13″ (2064×2752 lub 2048×2732) | Wersję 1.0 publikujemy tylko na iPhone'a, zob. niżej |
| iPhone Duo | Zrzuty wymagane od kwietnia 2027 dla aplikacji budowanych na iOS 27.1 SDK | Nie dotyczy wersji 1.0. Przy aktualizacji na nowe SDK trzeba dodać zrzuty 1398×2034 i 2007×2853 |

**iPad.** Projekt w Xcode ma ustawione `TARGETED_DEVICE_FAMILY = 1,2` (iPhone i iPad), a interfejs jest projektowany pod telefon. Proponuję przed publikacją zmienić to ustawienie na `1` (tylko iPhone). App Store nie będzie wtedy wymagał zrzutów z iPada, a na iPadzie aplikacja i tak uruchomi się w trybie zgodności. Wersję na iPada warto przygotować osobno, z dopasowanym interfejsem i zrzutami 13″.

<div class="pagebreak"></div>

<!-- include-aso -->

## Załącznik: źródła

**Wymagania i zasady Apple:**

- App Store Connect, informacje o aplikacji i limity pól: developer.apple.com/help/app-store-connect/reference/app-information/app-information oraz …/platform-version-information
- Wyszukiwanie w App Store: developer.apple.com/app-store/search/
- App Review Guidelines (2.3.1, 2.3.3, 2.3.7): developer.apple.com/app-store/review/guidelines/
- Specyfikacja zrzutów ekranu: developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications
- Ikony (Human Interface Guidelines): developer.apple.com/design/human-interface-guidelines/app-icons
- Lokalizacje w poszczególnych sklepach: developer.apple.com/help/app-store-connect/reference/app-store-localizations
- Product Page Optimization: developer.apple.com/app-store/product-page-optimization/
- Custom Product Pages: developer.apple.com/app-store/custom-product-pages/
- Wskaźniki w App Store Connect: developer.apple.com/help/app-store-connect/reference/app-metrics
- Kategorie: developer.apple.com/app-store/categories/

**Konkurencja** (polski App Store, 16.12.2026):

- Splitwise: apps.apple.com/pl/app/splitwise/id458023433
- tricount: apps.apple.com/pl/app/tricount/id349866256
- Settle Up: apps.apple.com/pl/app/settle-up/id737534985
- Wanderlog: apps.apple.com/pl/app/wanderlog-travel-planner/id1476732439
- TripIt: apps.apple.com/pl/app/tripit-travel-planner/id311035142
- Polarsteps: apps.apple.com/pl/app/polarsteps/id947925763

**Popularność fraz:** Google Trends, Polska, ostatnie 5 lat, pobrane 16.12.2026.

## Załącznik: licencje zdjęć użytych w danych demo

Wszystkie zdjęcia pochodzą z Wikimedia Commons i są widoczne na zrzutach w galerii oraz na okładkach wyjazdów.

<div class="small">

| Plik | Autor | Licencja |
|---|---|---|
| Castelo de Sao Jorge - Lisbon - 02.jpg (okładka „Lizbona z ekipą”) | NorbertNagel | CC BY-SA 4.0 |
| Gruppo del Sella.JPG (okładka „Narty w Dolomitach”) | Vincenzo Gianferrari Pini | CC BY-SA 2.5 IT |
| Torre Belém April 2009-4a.jpg | Alvesgaspar | CC BY-SA 3.0 |
| Canoa Tejo May 2015-1.jpg | Alvesgaspar | CC BY-SA 4.0 |
| Monasterio de los Jerónimos, Lisboa, Portugal, 2022-07-24, DD 38-40 HDR.jpg | Diego Delso | CC BY-SA 4.0 |
| Arco Triunfal da Rua Augusta, Plaza del Comercio, Lisboa, Portugal, 2012-05-12, DD 02.JPG | Diego Delso | CC BY-SA 3.0 |
| Azulejo facade in Rua de São Bento - Lisbon - Portugal.jpg | NorbertNagel | CC BY-SA 4.0 |
| Convento do Carmo - Lisbon - Portugal - 02.jpg | NorbertNagel | CC BY-SA 4.0 |
| Graffiti - Lisbon - Portugal.jpg | NorbertNagel | CC BY-SA 4.0 |
| Jacaranda (Jacaranda mimosifolia) at Penafiel Palace - Lisbon - Portugal.jpg | NorbertNagel | CC BY-SA 4.0 |
| Lisbon (Lisboa) historic elevator Santa Justa Luca Galuzzi 2006.jpg | Luca Galuzzi (Lucag) | CC BY-SA 2.5 |
| Lissabon - Praca do Comercio - Arcades.jpg | Ingo Mehling | CC BY-SA 4.0 |
| Old Arsenal da Marinha and Doca da Caldeirinha, Cais do Sodré, Lisbon, Portugal julesvernex2.jpg | Jules Verne Times Two | CC BY-SA 4.0 |
| Ponte Vasco da Gama 25.jpg | F Mira | CC BY-SA 2.0 |

</div>
