# Strategia ASO i plan pomiaru

Ten rozdział uzasadnia wybory z poprzednich części: nazwę, słowa kluczowe, opis i grafiki. Opisuje też, jak sprawdzić, czy te wybory działają. Odpowiada kolejno na pytania z treści zadania, a na końcu zbiera propozycje dalszej optymalizacji.

## Dlaczego taka nazwa i takie słowa kluczowe

### Nazwa: „Zmykamy: planer podróży”

App Store indeksuje słowa z nazwy, podtytułu, pola słów kluczowych i kategorii, a słowa z nazwy mają największą wagę. Nazwa składa się z dwóch części, bo każda pełni inną funkcję:

- **„Zmykamy”** to marka. Potoczne „zmykamy” („spadamy stąd, jedziemy”) brzmi jak wiadomość na grupowym czacie przed wyjazdem, łatwo je zapamiętać i jest zgodne z domeną zmykamy.pl. Nowa marka nie ma jednak żadnego wolumenu wyszukiwań, więc sama nazwa nie przyprowadzi użytkowników.
- **„planer podróży”** to deskryptor kategorii. Pokrywa zapytania „planer podróży” i, razem ze słowem „plan” z podtytułu, „plan podróży”. W Google Trends dla Polski fraza „plan podróży” ma średnio 28 punktów i jest jedną z najczęściej wpisywanych fraz w tej dziedzinie. Wanderlog, najmocniejszy konkurent w tej kategorii, ma w polskiej nazwie dokładnie „Planer Podróży”. To potwierdza, że fraza jest warta miejsca w nazwie.

Nazwa ma 23 z 30 znaków. Celowo nie dopychałem jej do limitu: krótsza nazwa nie zostanie ucięta w wynikach wyszukiwania na mniejszych iPhone'ach, a resztę fraz przejmuje podtytuł.

### Podtytuł: „Wspólne wydatki i plan wyjazdu”

Podtytuł widać w wynikach wyszukiwania pod nazwą, dlatego mówi to, czego nie mówi nazwa: aplikacja łączy **plan** z **rozliczeniami**. „Wspólne wydatki” to fraza, którą w Polsce zajmuje tricount (jest w jego nazwie), więc użytkownicy jej szukają. „Plan wyjazdu” dodaje drugie popularne sformułowanie, bo „wyjazd” w polszczyźnie mówionej znaczy często to samo co „podróż”. Podtytuł ma 30 z 30 znaków.

### Słowa kluczowe

`rozliczenia,podział,kosztów,dzielenie,rachunków,kto,komu,ile,wycieczka,wakacje,pakowanie,znajomi` (99 ze 100 bajtów)

App Store łączy słowa z nazwy, podtytułu i pola słów kluczowych w frazy. Dlatego pole zawiera pojedyncze słowa, które razem z innymi polami tworzą zapytania:

| Słowa w polu | Zapytania, które pokrywają (razem z nazwą i podtytułem) | Dlaczego |
|---|---|---|
| podział, kosztów | „podział kosztów”, „podział kosztów wyjazdu” | W Google Trends ta fraza ma więcej wyszukiwań niż „wspólne wydatki” i „dzielenie rachunków” |
| dzielenie, rachunków | „dzielenie rachunków”, „podział rachunków” | Tak nazywają się aplikacje, które pojawiają się na te zapytania w polskim sklepie (np. Splitt, Splitko) |
| rozliczenia | „rozliczenia wyjazdu”, „rozliczenia ze znajomymi” | Słowo, którym użytkownicy opisują problem, a nie funkcję |
| kto, komu, ile | „kto komu ile” | Potoczne pytanie, które pada po każdym wyjeździe; RoveLedger ma je w nazwie |
| wycieczka | „plan wycieczki”, „planer wycieczki” | Słowo „plan” jest już w podtytule; „plan wycieczki” ma w Trends 7 punktów |
| wakacje | „planer wakacji”, „wspólne wakacje” | Szerokie zapytanie sezonowe, rośnie przed latem |
| pakowanie | „pakowanie na wyjazd”, „lista pakowania” | Funkcja, której szukają ludzie przed wyjazdem (Trends: „co spakować” 8 pkt.) |
| znajomi | „wyjazd ze znajomymi”, „wydatki ze znajomymi” | Wyróżnia aplikację grupową od planerów dla jednej osoby |

Przy wyborze stosowałem zasady Apple i ograniczenie bajtowe:

- **Bez powtórzeń.** Słowa z nazwy i podtytułu („planer”, „podróży”, „wspólne”, „wydatki”, „plan”, „wyjazdu”) są już indeksowane, więc nie ma ich w polu. Ich powtórzenie zmarnowałoby bajty, które wykorzystałem na nowe frazy.
- **Bez spacji, liczby mnogiej tych samych słów i słów-wypełniaczy** typu „aplikacja” czy „app”.
- **Polskie znaki kosztują dwa bajty.** „podział” ma 7 znaków, ale 8 bajtów. Limit wynosi 100 bajtów, a nie 100 znaków, więc pole liczy skrypt `narzedzia/limity.py`, a nie licznik znaków w edytorze.
- **Bez nazw konkurentów.** „splitwise” ma w Google Trends najwięcej wyszukiwań w całej kategorii (22 pkt.), ale wytyczna App Review 2.3.7 zabrania używania nazw innych aplikacji i znaków towarowych w metadanych. Taka aplikacja mogłaby zostać odrzucona.
- **Świadomie pominięte frazy.** „kalkulator walut” ma w Trends najwyższy wynik (53 pkt.), ale wpisują ją ludzie, którzy chcą szybkiego przelicznika, a nie aplikacji do planowania wyjazdów. Wysokie pozycje na takie zapytania dałyby wyświetlenia bez pobrań, a niski współczynnik konwersji osłabia pozycję aplikacji w wyszukiwaniu.

Ryzyko: Apple nie dokumentuje, jak wyszukiwarka radzi sobie z polską odmianą (np. „rachunków” i „rachunki”). Dlatego w polu są formy, które najczęściej występują w całych frazach („podział kosztów”, „dzielenie rachunków”). Po publikacji trzeba sprawdzić w praktyce, na które formy aplikacja się pojawia (zob. pomiar skuteczności).

### Druga lokalizacja: angielski (Wielka Brytania)

Według tabeli lokalizacji App Store Connect polski sklep ma domyślny język **English (U.K.)** i dodatkowy **polski**. Obie lokalizacje są brane pod uwagę w wyszukiwaniu, a słowa z nich nie łączą się ze sobą. Lokalizacja angielska daje więc drugi zestaw nazwy, podtytułu i słów kluczowych: „Zmykamy: Group Trip Planner”, „Split costs & plan together” i 92 bajty angielskich słów kluczowych. Trafia do osób, które mają telefon po angielsku albo szukają po angielsku, np. „trip planner” czy „expense splitter”.

## Jakie funkcje i korzyści są wyeksponowane

Zarówno opis, jak i grafiki opierają się na dwóch filarach, które razem odróżniają aplikację od konkurencji: **wspólnym planie** i **wspólnych pieniądzach**. Pozostałe funkcje są dodatkami, które pokazują, że w aplikacji jest cały wyjazd.

**Kolejność grafik.** Na stronie aplikacji kolejność grafik jest kolejnością ważności. Pierwsze zrzuty widać także w wynikach wyszukiwania, często zanim ktokolwiek otworzy stronę aplikacji.

1. **„Cały wyjazd w jednej aplikacji”**: ekran wyjazdu w trakcie trwania. Na jednym zrzucie jest dzień wyjazdu, przypięta notatka z kodem do mieszkania, pogoda, nawigacja, dokumenty i pakowanie. To główna obietnica aplikacji.
2. **„Kto komu ile? Policzone.”**: rozliczenie. Pieniądze to najczęstsze źródło konfliktów na wyjazdach i główny powód instalowania aplikacji typu Splitwise czy tricount. Ekran pokazuje konkretną korzyść: 3 przelewy zamiast 28.
3. **„Plan dzień po dniu z pogodą”**: oś dnia z prognozą i przyciskami nawigacji.

Dzięki takiej kolejności trzy zrzuty widoczne w wynikach wyszukiwania pokazują oba filary. Dalej są: wydatki w wielu walutach z kursem NBP (polski wyróżnik), wspólna galeria, odliczanie przed wyjazdem, wspólna lista pakowania i globus z inspiracjami jako zabawny element na końcu.

**Teksty na grafikach** stosują te same zasady:

- Nagłówek ma 2–5 słów i opisuje korzyść, a nie nazwę funkcji („Wiadomo, kto co bierze” zamiast „Lista pakowania”).
- Ton jest potoczny i mówi do grupy („płacicie”, „zakręćcie”), tak jak sama aplikacja.
- Nagłówki mają 112 px przy szerokości grafiki 1320 px, więc są czytelne nawet na miniaturze w wynikach wyszukiwania.

**Opis** zaczyna się od zdania „Jedziecie razem? Zaplanujcie razem.” i krótkiego akapitu z obietnicą. Tylko te pierwsze linijki są widoczne przed rozwinięciem „więcej”. Dalej są sekcje z nagłówkami pisanymi wersalikami, ułożone w tej samej kolejności co grafiki. Opis nie wpływa na pozycję w wyszukiwaniu App Store, za to Apple używa go w wynikach wyszukiwarek internetowych. Dlatego zawiera naturalne frazy („kto komu ile”, „kurs NBP”, „lista pakowania”), ale bez upychania słów kluczowych.

**Tekst promocyjny** (151 ze 170 znaków) wymienia sezonowe okazje: narty, sylwestra i majówkę. Można go zmieniać bez wydawania nowej wersji aplikacji, więc nadaje się do akcji sezonowych. Na pozycję w wyszukiwaniu nie wpływa.

## Co wyróżnia tę prezentację na tle konkurencji

1. **Jedyna oferta, która łączy plan z rozliczeniami.** Konkurencja dzieli się na dwie grupy: planery (Wanderlog, TripIt i Polarsteps w kategorii Podróże) oraz aplikacje do rozliczeń (Splitwise, tricount, Settle Up w kategorii Finanse). Dzięki podtytułowi i pierwszym trzem grafikom widać to połączenie już w wynikach wyszukiwania.
2. **Całość po polsku.** Splitwise, TripIt i Polarsteps nie mają polskiej strony w App Store. Wanderlog ma polski tekst, który wygląda na tłumaczenie maszynowe, oraz zrzuty po angielsku. Zmykamy ma polski interfejs, opis i zrzuty z polskimi danymi (Kuba, Ola, złotówki, „Lizbona z ekipą”), więc użytkownik od razu widzi w nich swoją sytuację.
3. **Lokalne szczegóły jako argument.** Kurs NBP, BLIK i złotówki to rzeczy, których zagraniczna konkurencja nie pokazuje, a polska grupa docelowa ich potrzebuje.
4. **Prawdziwe ekrany z realistycznymi danymi.** Zrzuty pochodzą z działającej aplikacji, a nie z makiet. Nie ma na nich pustych stanów ani wymyślonych funkcji. Funkcji, której jeszcze nie ma (logowanie przez Apple jest oznaczone w aplikacji jako „wkrótce”), nie ma ani w opisie, ani na grafikach. To zgodne z wytyczną 2.3.1 i chroni przed rozczarowaniem po instalacji.
5. **Spójny wygląd.** Wszystkie grafiki są w kolorach marki, a niebieski z ikony powtarza się na zrzutach. Pomarańczowa pinezka na ikonie odróżnia ją od innych niebieskich ikon w kategorii Podróże (TripIt, Wanderlog).

Słaby punkt w porównaniu z konkurencją: nowa aplikacja nie ma ocen. tricount ma 4,9 przy ponad 3000 ocen, a TripIt pokazuje na trzecim zrzucie „4.8 Stars – 200k+ ratings”. Pierwszym zadaniem po publikacji jest więc zbieranie ocen (zob. propozycje dalszej optymalizacji).

## Jak zweryfikować skuteczność

### Wskaźniki

App Store Connect (zakładka Analytics) pokazuje cały lejek:

| Etap | Wskaźnik | Co mówi |
|---|---|---|
| Widoczność | **Wyświetlenia** (*Impressions*), z podziałem na źródła: wyszukiwanie, przeglądanie sklepu, linki z aplikacji i stron | Czy nazwa, podtytuł i słowa kluczowe dają widoczność |
| Zainteresowanie | **Wyświetlenia strony produktu** | Czy ikona, nazwa i pierwsze zrzuty zachęcają do kliknięcia |
| Konwersja | **Współczynnik konwersji** = pobrania / unikalne wyświetlenia | Czy grafiki i opis przekonują do instalacji |
| Jakość ruchu | Sesje, aktywne urządzenia, retencja po 1 i 7 dniach, oceny | Czy przychodzą właściwi użytkownicy, a opis nie obiecuje za dużo |

Do tego dochodzą pozycje na wybrane frazy, sprawdzane co tydzień w AppTweak albo MobileAction. Przez pierwsze 2–4 tygodnie po publikacji zbieram punkt odniesienia i niczego nie zmieniam.

### Testy A/B (Product Page Optimization)

App Store Connect pozwala porównać oryginalną stronę z maksymalnie trzema wariantami ikony, zrzutów i wideo. Ruch dzieli się w zadanych proporcjach, test trwa do 90 dni, a jednocześnie może działać tylko jeden. Wynik pokazuje zmianę konwersji i poziom ufności. Apple zaleca decydować przy co najmniej 90%. Proponowana kolejność testów:

1. **Ikona.** Wariant A to dotychczasowa ikona z projektu zespołowego, wariant B to nowa ikona z tego opracowania. Ikona jest widoczna wszędzie, więc wpływa też na klikalność w wynikach wyszukiwania. Alternatywna ikona musi być zawarta w opublikowanej wersji aplikacji.
2. **Pierwszy zrzut.** Wariant A zaczyna się od „Cały wyjazd w jednej aplikacji”, wariant B od „Kto komu ile? Policzone.”. Test pokaże, czy lepiej sprzedaje się obietnica całości, czy konkretny ból.
3. **Styl grafik.** Obecne niebieskie tło kontra jasne tło w kolorze aplikacji z pomarańczowym akcentem.

Wielkość próby: przy wyjściowej konwersji p = 30% i oczekiwanej różnicy Δ = 3 punkty procentowe każdy wariant potrzebuje około n ≈ 16·p(1−p)/Δ² ≈ 3700 wyświetleń strony. Przy małym ruchu po starcie lepiej więc testować duże zmiany (ikona, kolejność), a nie drobne poprawki tekstu.

### Strony produktu dopasowane do zapytań (Custom Product Pages)

Można utworzyć do 70 dodatkowych stron z innymi zrzutami i tekstem promocyjnym oraz przypisać je do słów kluczowych:

- strona **„Rozliczenia”** z wydatkami i rozliczeniem na pierwszych grafikach, przypisana do fraz „podział kosztów” i „dzielenie rachunków”;
- strona **„Narty”** z zimowym wyjazdem na pierwszym zrzucie, do kampanii sezonowych (Apple Ads, Instagram w grupach narciarskich).

Porównanie konwersji tych stron ze stroną domyślną pokaże, które przesłanie działa dla której grupy.

### Słowa kluczowe

- Przed publikacją i po niej sprawdzić popularność fraz w Apple Ads. W polskim sklepie to skala 1–5, a przez API 1–100.
- Co tydzień śledzić pozycje na frazy z tabeli słów kluczowych.
- Pole słów kluczowych zmienia się tylko z nową wersją aplikacji. Przy każdej wersji podmieniam więc 2–3 słowa, które nie dają wyświetleń, na nowe kandydaty („urlop”, „majówka”, „narty”, „budżet”) i porównuję wyniki przed i po.

## Jak AI może wspierać ASO i co trzeba sprawdzić samemu

Narzędzia AI najlepiej sprawdzają się w powtarzalnej pracy z tekstem, gdzie łatwo ocenić wynik i poprawić go ręcznie:

- **Warianty tekstów.** Kilkanaście propozycji podtytułu, nagłówków grafik czy tekstu promocyjnego, spośród których wybiera się najlepsze albo kandydatów do testu A/B.
- **Synonimy i odmiany słów kluczowych.** Lista podobnych fraz („podział kosztów”, „dzielenie rachunków”, „rozliczenia”) jako punkt wyjścia, którą potem weryfikuje się w danych o popularności.
- **Skracanie do limitów.** Przeredagowanie zdania, które ma 34 znaki, tak żeby zmieściło się w 30, bez zmiany sensu.
- **Korekta językowa.** Literówki, powtórzenia i interpunkcja w opisie.
- **Pierwsza wersja tłumaczenia** metadanych do kolejnej lokalizacji, np. English (U.K.).
- **Streszczanie recenzji.** Pogrupowanie opinii o konkurencji według powtarzających się problemów, które można zamienić na przesłania grafik.

**Co wymaga samodzielnej weryfikacji:**

- **Fakty o aplikacji.** Model językowy chętnie dopisuje funkcje, które „pasują” do kategorii. Każde zdanie opisu trzeba porównać z tym, co aplikacja naprawdę robi. Opis obiecujący nieistniejące funkcje grozi odrzuceniem (wytyczna 2.3.1) i złymi recenzjami.
- **Dane o wyszukiwaniach.** AI nie zna wolumenów wyszukiwań w App Store i potrafi podać wiarygodnie brzmiące, ale zmyślone liczby. Popularność fraz trzeba brać z Apple Ads, Google Trends albo narzędzi typu AppTweak, a dane o konkurencji sprawdzać na samych stronach App Store.
- **Limity i reguły techniczne.** Długość pól, a zwłaszcza bajty w słowach kluczowych, trzeba policzyć dokładnie (tu robi to skrypt `narzedzia/limity.py`). Rozmiary i formaty grafik sprawdza się w specyfikacji Apple i na samych plikach.
- **Prawo i licencje.** Nazwy konkurentów w słowach kluczowych (2.3.7), licencje zdjęć i prawo do grafik.
- **Język i ton.** Polska odmiana, naturalność zdań i to, czy hasło brzmi jak coś, co ktoś powiedziałby znajomym. Błędy w polskim opisie Wanderloga („na mapa podróży”) pokazują, czym kończy się brak takiej weryfikacji.
- **Decyzje strategiczne.** Pozycjonowanie, wybór grupy docelowej, kolejność grafik i interpretacja wyników testu (czy różnica jest istotna i czy nie wynika z sezonu) zależą od celów produktu i wymagają oceny człowieka.

## Propozycje dalszej optymalizacji

1. **Oceny.** Prośba o ocenę (`SKStoreReviewController`) w dobrym momencie: po oznaczeniu ostatniego przelewu jako opłaconego albo po powrocie z wyjazdu. Do tego odpowiadanie na recenzje.
2. **Wideo podglądowe (15–30 s)** pokazujące przebieg „dodaj wydatek w euro → rozliczenie w złotówkach”. Wideo odtwarza się automatycznie w wynikach wyszukiwania.
3. **Wydarzenia w aplikacji (In-App Events)** pod sezony: „Zaplanuj majówkę” w kwietniu, „Wyjazd na narty” w grudniu i styczniu. Wydarzenia pojawiają się w wyszukiwaniu i na kartach App Store.
4. **Sezonowy tekst promocyjny**, zmieniany co miesiąc bez nowej wersji, zgodnie z kalendarzem z Google Trends.
5. **iPad.** W wersji 1.0 publikacja tylko na iPhone'a (zob. wymagania techniczne). Wersja na iPada razem z zrzutami 13″, jeśli analityka pokaże zainteresowanie.
6. **Strona zmykamy.pl** z Smart App Banner i tymi samymi hasłami co w App Store. Ruch z linków z zaproszeniami (`/j/...`) to bezpłatne źródło instalacji, które warto mierzyć osobno jako *Web referrer*.
7. **Kolejne lokalizacje** (np. niemiecka i czeska) dopiero po przetłumaczeniu samej aplikacji, żeby strona w App Store nie obiecywała języka, którego nie ma w interfejsie.
