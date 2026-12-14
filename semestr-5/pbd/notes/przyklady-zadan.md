# Przykładowe zadania

Przykładowe zadania z rozwiązaniami. Przy zadaniach, których treść można rozumieć na kilka sposobów, jest zapisana
przyjęta interpretacja. Zadania 1–3 sprawdzono w PostgreSQL na danych z `lista01`. Zadania 4–6 opracowano na podstawie zdjęć;
różnice składni Oracle i PostgreSQL wskazano przy rozwiązaniach. Ich logikę i podane wyniki sprawdzono
w SQLite po dostosowaniu składni dat; nie uruchamiano ich bezpośrednio w Oracle ani PostgreSQL.
`COALESCE` działa w obu bazach, w Oracle można też użyć `NVL`.

Przydział całkowity = `przydzial_myszy + COALESCE(myszy_extra, 0)`. Bez `COALESCE` kot z `myszy_extra IS NULL` ma
przydział `NULL` i wypada z każdego porównania.

Na podstawie porównania dawnych przykładów z rzeczywistą kartkówką 1 powstały też
[ćwiczenia SQL](cwiczenia.md), z osobnym zestawem treningowym i wariantami zadań.

## Spis treści

- [1. Bandy z co najmniej dwoma ponadprzeciętnymi kotami](#1-bandy-z-co-najmniej-dwoma-ponadprzeciętnymi-kotami)
- [2. Poddrzewa hierarchii z sumą przydziałów > 200](#2-poddrzewa-hierarchii-z-sumą-przydziałów--200)
- [3. Koty, które jako jedyne w bandzie miały incydent z danym gatunkiem](#3-koty-które-jako-jedyne-w-bandzie-miały-incydent-z-danym-gatunkiem)
- [4. Incydenty według gatunku, roku i kategorii wrogości (zdjęcie 1)](#4-incydenty-według-gatunku-roku-i-kategorii-wrogości-zdjęcie-1)
- [5. Agresja a średnia z 10 poprzednich incydentów (zdjęcie 2)](#5-agresja-a-średnia-z-10-poprzednich-incydentów-zdjęcie-2)
- [6. Przyjęcia do band: poprzednik, dni spokoju i lepsze koty (zdjęcie 3)](#6-przyjęcia-do-band-poprzednik-dni-spokoju-i-lepsze-koty-zdjęcie-3)
- [Schematy do zapamiętania](#schematy-do-zapamiętania)

## 1. Bandy z co najmniej dwoma ponadprzeciętnymi kotami

**Słowa kluczowe:** zadanie 1, bandy, ponadprzeciętne, ponadprzecietne, powyżej średniej, powyzej sredniej, przydział całkowity, przydzial calkowity, ta sama płeć i funkcja, plec, funkcja, co najmniej dwa, HAVING COUNT(*) >= 2, AVG, COALESCE, CZARNI RYCERZE, SZEFOSTWO

> Wypisać bandy, w których występują co najmniej dwa koty, których całkowity przydział myszy jest większy niż średni
> przydział całkowity kotów tej samej płci i funkcji.

Schemat: **podzapytanie skorelowane** (średnia dla „mojej” grupy) → **GROUP BY banda** → **HAVING COUNT(\*) >= 2**.

Średnią liczymy po **wszystkich** kotach o tej płci i funkcji (z całego stada, nie tylko z bandy).

### Wariant A – podzapytanie skorelowane

**Słowa kluczowe:** podzapytanie skorelowane, correlated subquery, AVG w podzapytaniu, s.plec = k.plec, s.funkcja = k.funkcja, JOIN bandy, GROUP BY nazwa

```sql
SELECT b.nazwa, COUNT(*) AS "Ile ponadprzecietnych"
FROM kocury k
JOIN bandy b ON b.nr_bandy = k.nr_bandy
WHERE k.przydzial_myszy + COALESCE(k.myszy_extra, 0) >
      (SELECT AVG(s.przydzial_myszy + COALESCE(s.myszy_extra, 0))
       FROM kocury s
       WHERE s.plec = k.plec
         AND s.funkcja = k.funkcja)
GROUP BY b.nazwa
HAVING COUNT(*) >= 2;
```

### Wariant B – funkcja okna

**Słowa kluczowe:** funkcja okna, window function, AVG OVER, PARTITION BY plec, funkcja, podzapytanie w FROM, srednia

`AVG(...) OVER (PARTITION BY plec, funkcja)` dokleja średnią grupy do każdego wiersza bez zwijania go.
Funkcji okna nie można użyć w `WHERE`, dlatego jest zagnieżdżona w `FROM`.

```sql
SELECT b.nazwa, COUNT(*) AS "Ile ponadprzecietnych"
FROM (SELECT nr_bandy,
             przydzial_myszy + COALESCE(myszy_extra, 0) AS calk,
             AVG(przydzial_myszy + COALESCE(myszy_extra, 0))
                 OVER (PARTITION BY plec, funkcja) AS srednia
      FROM kocury) k
JOIN bandy b ON b.nr_bandy = k.nr_bandy
WHERE k.calk > k.srednia
GROUP BY b.nazwa
HAVING COUNT(*) >= 2;
```

Wynik na danych z listy:

| nazwa          | Ile |
| -------------- | --- |
| CZARNI RYCERZE | 4   |
| SZEFOSTWO      | 2   |

Pułapki:

- Kot, który jest jedyny w swojej grupie (np. TYGRYS – jedyny `M`/`SZEFUNIO`), ma przydział **równy** średniej, więc
  przy `>` nigdy się nie liczy.
- Jeśli treść mówi „bandy”, wypisz nazwę bandy (`JOIN bandy`), nie tylko `nr_bandy`.

## 2. Poddrzewa hierarchii z sumą przydziałów > 200

**Słowa kluczowe:** zadanie 2, drzewa, drzewo, poddrzewo, poddrzewa, hierarchia, suma > 200, suma przydziałów, suma przydzialow, co najmniej dwa koty, podwładni, podwladni, TYGRYS, LYSY, RAFA, ZOMBI 199

> Wypisać drzewa z hierarchii kotów, które mają co najmniej dwa koty i suma ich przydziałów jest większa niż 200.

Interpretacja: każdy kot jest korzeniem swojego poddrzewa (on + wszyscy podwładni, także pośredni).
„Co najmniej dwa koty” = korzeń ma przynajmniej jednego podwładnego.

Schemat: **hierarchia startująca z każdego kota** → **grupowanie po korzeniu** → **HAVING**.

### Oracle – CONNECT BY bez START WITH

**Słowa kluczowe:** CONNECT BY, bez START WITH, brak START WITH, CONNECT_BY_ROOT, PRIOR pseudo = szef, GROUP BY korzen, HAVING SUM, Oracle

Bez `START WITH` każdy wiersz zostaje korzeniem, a `CONNECT_BY_ROOT` mówi, z którego drzewa pochodzi wiersz.

```sql
SELECT korzen, COUNT(*) AS "Ile kotow", SUM(przydzial_myszy) AS "Suma"
FROM (SELECT CONNECT_BY_ROOT pseudo AS korzen, przydzial_myszy
      FROM kocury
      CONNECT BY PRIOR pseudo = szef)
GROUP BY korzen
HAVING COUNT(*) >= 2
   AND SUM(przydzial_myszy) > 200
ORDER BY 3 DESC;
```

### Rekurencyjne WITH (PostgreSQL i Oracle)

**Słowa kluczowe:** WITH RECURSIVE, rekurencyjne WITH, recursive CTE, kotwica, UNION ALL, korzen, Postgres, PostgreSQL

W Postgresie `WITH RECURSIVE`, w Oracle samo `WITH` (lista kolumn jest wymagana).

```sql
WITH RECURSIVE drzewo (korzen, pseudo, przydzial) AS (
    SELECT pseudo, pseudo, przydzial_myszy
    FROM kocury                               -- każdy kot jest korzeniem
    UNION ALL
    SELECT d.korzen, k.pseudo, k.przydzial_myszy
    FROM kocury k
    JOIN drzewo d ON k.szef = d.pseudo         -- schodzimy do podwładnych
)
SELECT korzen, COUNT(*) AS "Ile kotow", SUM(przydzial) AS "Suma"
FROM drzewo
GROUP BY korzen
HAVING COUNT(*) >= 2
   AND SUM(przydzial) > 200
ORDER BY 3 DESC;
```

Wynik na danych z listy (sam `przydzial_myszy`):

| korzen | Ile kotow | Suma |
| ------ | --------- | ---- |
| TYGRYS | 18        | 930  |
| LYSY   | 5         | 284  |
| RAFA   | 5         | 247  |

Z przydziałem całkowitym dochodzi ZOMBI (4 koty, 247). Bez myszy extra ZOMBI ma 199, więc jest tuż pod progiem –
dobrze sprawdzić, o który przydział chodzi w treści.

Pułapki:

- Ze `START WITH szef IS NULL` wyjdzie tylko jedno drzewo (TYGRYS), bo w stadzie jest jeden korzeń.
- Warunek „co najmniej dwa koty” to `COUNT(*) >= 2` po złączeniu, a nie `CONNECT_BY_ISLEAF = 0`.

## 3. Koty, które jako jedyne w bandzie miały incydent z danym gatunkiem

**Słowa kluczowe:** zadanie 3, jedyny, jako jedyny, jedyne, żaden inny, zaden inny, incydent, incydenty, gatunek, gatunek wroga, wrogowie, wrogowie_kocurow, banda, trzy tabele, złączenie, zlaczenie

> Wypisać koty, które jako jedyne ze swojej bandy miały incydent z danym gatunkiem wroga.

Gatunek siedzi w `wrogowie`, incydent w `wrogowie_kocurow`, banda w `kocury` – potrzebne złączenie trzech tabel.

### Wariant A – NOT EXISTS

**Słowa kluczowe:** NOT EXISTS, k2.pseudo <> k.pseudo, inny kot, DISTINCT, ta sama banda, ten sam gatunek

„Jako jedyny” = **nie istnieje inny kot** z tej samej bandy z incydentem z tym samym gatunkiem.

```sql
SELECT DISTINCT k.pseudo, k.nr_bandy, w.gatunek
FROM kocury k
JOIN wrogowie_kocurow wk ON wk.pseudo = k.pseudo
JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
WHERE NOT EXISTS (
    SELECT 1
    FROM kocury k2
    JOIN wrogowie_kocurow wk2 ON wk2.pseudo = k2.pseudo
    JOIN wrogowie w2 ON w2.imie_wroga = wk2.imie_wroga
    WHERE k2.nr_bandy = k.nr_bandy
      AND w2.gatunek = w.gatunek
      AND k2.pseudo <> k.pseudo
)
ORDER BY 2, 3;
```

`DISTINCT` jest potrzebne, bo kot może mieć dwa incydenty z różnymi wrogami tego samego gatunku.

### Wariant B – GROUP BY + HAVING

**Słowa kluczowe:** GROUP BY nr_bandy gatunek, HAVING COUNT(DISTINCT) = 1, COUNT(DISTINCT pseudo), MIN(pseudo), jeden kot w grupie

Grupujemy po (banda, gatunek) i zostawiamy grupy z jednym kotem; skoro kot jest jeden, `MIN(pseudo)` to on.

```sql
SELECT MIN(k.pseudo) AS pseudo, k.nr_bandy, w.gatunek
FROM kocury k
JOIN wrogowie_kocurow wk ON wk.pseudo = k.pseudo
JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
GROUP BY k.nr_bandy, w.gatunek
HAVING COUNT(DISTINCT k.pseudo) = 1
ORDER BY 2, 3;
```

Wynik na danych z listy:

| pseudo   | nr_bandy | gatunek  |
| -------- | -------- | -------- |
| MALA     | 1        | LIS      |
| PLACEK   | 2        | KOGUT    |
| ZOMBI    | 3        | CZLOWIEK |
| KURKA    | 3        | PIES     |
| PUSZYSTA | 3        | SOSNA    |
| MALY     | 4        | LIS      |
| MAN      | 4        | PIES     |

Pułapki:

- `COUNT(*) = 1` zamiast `COUNT(DISTINCT pseudo) = 1` odrzuci kota, który ma dwa incydenty z tym samym gatunkiem.
- W wariancie B `pseudo` nie jest w `GROUP BY`, więc musi być w agregacie – dlatego `MIN(pseudo)`, a nie samo `pseudo`.

## 4. Incydenty według gatunku, roku i kategorii wrogości (zdjęcie 1)

**Słowa kluczowe:** zadanie ze zdjęcia 1, wszystkie gatunki, lata 2009 2010 2011, CROSS JOIN, LEFT JOIN, pivot, kategorie wrogości, COUNT CASE, AVG CASE, brakujące wartości, COALESCE

> Dla wszystkich gatunków wrogów przygotuj liczbę incydentów i średni poziom wrogości w latach 2009, 2010, 2011.
> Kategorie: Niski [1–4], Sredni [5–8], Wysoki [9–10]. Kategorie mają być w kolumnach, braki zastąp przez 0.
> Nie korzystaj z `Historia_incydentow`.
>
> Wynik: gatunek, rok, Niski_liczba, Sredni_liczba, Wysoki_liczba, Niski_srednia, Sredni_srednia, Wysoki_srednia.

Interpretacja: wypisujemy **każdy gatunek z `wrogowie` × każdy z trzech lat**, również pary bez incydentów.
Poziom pochodzi z `wrogowie.stopien_wrogosci`; średnia dotyczy incydentów, więc wróg z trzema incydentami
wnosi swoją wartość trzy razy. Nie liczymy średniej po unikalnych wrogach.

Schemat: **gatunki × lata** → **LEFT JOIN incydentów** → **agregacja warunkowa**.

### Rozwiązanie (Oracle)

```sql
WITH lata (rok) AS (
    SELECT 2009 FROM dual UNION ALL
    SELECT 2010 FROM dual UNION ALL
    SELECT 2011 FROM dual
),
gatunki AS (
    SELECT DISTINCT gatunek FROM wrogowie
),
incydenty AS (
    SELECT w.gatunek,
           EXTRACT(YEAR FROM wk.data_incydentu) AS rok,
           w.stopien_wrogosci AS poziom,
           CASE
               WHEN w.stopien_wrogosci BETWEEN 1 AND 4 THEN 'Niski'
               WHEN w.stopien_wrogosci BETWEEN 5 AND 8 THEN 'Sredni'
               WHEN w.stopien_wrogosci BETWEEN 9 AND 10 THEN 'Wysoki'
           END AS kategoria
    FROM wrogowie_kocurow wk
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
    WHERE wk.data_incydentu >= DATE '2009-01-01'
      AND wk.data_incydentu <  DATE '2012-01-01'
)
SELECT g.gatunek, l.rok,
       COUNT(CASE WHEN i.kategoria = 'Niski' THEN 1 END) AS Niski_liczba,
       COUNT(CASE WHEN i.kategoria = 'Sredni' THEN 1 END) AS Sredni_liczba,
       COUNT(CASE WHEN i.kategoria = 'Wysoki' THEN 1 END) AS Wysoki_liczba,
       COALESCE(AVG(CASE WHEN i.kategoria = 'Niski' THEN i.poziom END), 0) AS Niski_srednia,
       COALESCE(AVG(CASE WHEN i.kategoria = 'Sredni' THEN i.poziom END), 0) AS Sredni_srednia,
       COALESCE(AVG(CASE WHEN i.kategoria = 'Wysoki' THEN i.poziom END), 0) AS Wysoki_srednia
FROM gatunki g
CROSS JOIN lata l
LEFT JOIN incydenty i
  ON (i.gatunek = g.gatunek OR (i.gatunek IS NULL AND g.gatunek IS NULL))
 AND i.rok = l.rok
GROUP BY g.gatunek, l.rok
ORDER BY g.gatunek, l.rok;
```

W PostgreSQL usuń trzy wystąpienia `FROM dual`; reszta zapytania jest taka sama.
Warunek dla `NULL` w złączeniu uwzględnia też nieokreślony gatunek, dopuszczony przez schemat z `lista01`.

Dlaczego tak:

- Samo `GROUP BY gatunek, rok` na incydentach nie utworzy brakujących par gatunek–rok.
- `COUNT(CASE ... THEN 1 END)` zwraca 0 przy braku danej kategorii, bez dodatkowego `COALESCE`.
- `AVG(CASE ... THEN poziom END)` pomija pozostałe kategorie. **Nie dodawaj `ELSE 0`**: zera z innych
  kategorii zaniżyłyby średnią. Dopiero gotową średnią opakuj w `COALESCE(..., 0)`.
- Filtr dat jest w CTE incydentów. Filtr na `i.rok` w końcowym `WHERE` usunąłby puste pary po `LEFT JOIN`.
- „Zgodnie z procedurą” na zdjęciu określa przedziały kategorii; do tego podziału wystarcza `CASE`.

Kontrola na danych z `lista01`: **15 wierszy** (5 gatunków × 3 lata), razem **10 incydentów**.
Dla `PIES`, 2009: `Niski_liczba = 2`, `Niski_srednia = 1.5`, `Wysoki_liczba = 1`, `Wysoki_srednia = 10`.
Dla `SOSNA`, 2009 wszystkie sześć miar ma wartość 0.

## 5. Agresja a średnia z 10 poprzednich incydentów (zdjęcie 2)

**Słowa kluczowe:** zadanie ze zdjęcia 2, bazowe CTE, rozszerzone CTE, średnia krocząca, AVG OVER, ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING, flaga, pivot band, procent miesięczny

> Dla incydentów wyznacz flagę: 1, gdy poziom agresji jest wyższy od średniej z 10 ostatnich incydentów,
> 0, gdy jest niższy. Następnie dla band policz roczną liczbę incydentów oraz liczbę tych, dla których
> średnia jest wyższa od poziomu incydentu.
>
> W rozszerzeniu pokaż rok i trzy kolumny band: CZARNI RYCERZE, BIALI LOWCY, LACIACI MYSLIWI.
> Wartości: liczba incydentów o agresji wyższej od średniej z 10 poprzednich incydentów.
>
> Finalnie pokaż procent takich incydentów dla każdej bandy i każdego miesiąca (miesiąc, rok).

### Założenia i niejednoznaczności

W `lista01` nie ma osobnego poziomu agresji incydentu. Przyjmujemy, że jest to
**`wrogowie.stopien_wrogosci`**, dołączony przez `wrogowie_kocurow.imie_wroga`.
Jeżeli w bazie z egzaminu incydent ma własną kolumnę agresji, należy użyć jej zamiast tej wartości.

- **Poprzednie 10 = bez bieżącego incydentu**, zgodnie z dalszą częścią zdjęcia.
- Okno obejmuje incydenty **całego stada**; tekst nie określa podziału okna. Jeśli chodzi o poprzednie incydenty
  **tej samej bandy**, dodaj `PARTITION BY k.nr_bandy` wewnątrz `OVER`, przed `ORDER BY`.
- Kolejność to `data_incydentu, pseudo, imie_wroga`: data i klucz incydentu rozstrzygają remisy jednoznacznie.
  Incydenty z tą samą datą mają więc ustaloną kolejność pomocniczą; brak godziny nie pozwala odtworzyć ich rzeczywistej kolejności.
- Jeśli poprzedników jest mniej niż 10, liczymy średnią z dostępnych. Pierwszy incydent ma średnią `NULL`.
- Flaga `ponad_srednia`: 1 dla `>`, 0 dla `<=`, `NULL` przy braku średniej lub poziomu.
  Równość zaliczamy do „nie wyższy”; tekst nie przypisuje jej wartości.
- W części bazowej liczymy **`poziom < średnia`**, a w rozszerzeniu i procencie **`poziom > średnia`**.
  To zmiana kierunku porównania w treści zdjęcia, dlatego potrzebujemy dwóch flag.

Schemat: **incydenty + AVG OVER** → **CTE z flagami** → **agregacja roczna / pivot / procent miesięczny**.

### Wspólny początek: okno i flagi (Oracle i PostgreSQL)

Poniższy blok to **prefiks `WITH`**, nie samodzielne zapytanie. Dołącz do niego **jedną** z trzech końcówek
A, B lub C poniżej (bez średnika między prefiksem a końcówką).

```sql
WITH okno AS (
    SELECT k.nr_bandy, wk.pseudo, wk.imie_wroga, wk.data_incydentu,
           w.stopien_wrogosci AS poziom,
           AVG(w.stopien_wrogosci) OVER (
               ORDER BY wk.data_incydentu, wk.pseudo, wk.imie_wroga
               ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING
           ) AS srednia_10
    FROM wrogowie_kocurow wk
    JOIN kocury k ON k.pseudo = wk.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
),
flagi AS (
    SELECT o.*,
           EXTRACT(YEAR FROM data_incydentu) AS rok,
           EXTRACT(MONTH FROM data_incydentu) AS miesiac,
           CASE
               WHEN poziom IS NULL OR srednia_10 IS NULL THEN NULL
               WHEN poziom > srednia_10 THEN 1
               ELSE 0
           END AS ponad_srednia,
           CASE
               WHEN poziom IS NULL OR srednia_10 IS NULL THEN NULL
               WHEN poziom < srednia_10 THEN 1
               ELSE 0
           END AS ponizej_sredniej
    FROM okno o
)
```

`ROWS` oznacza **liczbę wierszy**, a nie liczbę dni. `1 PRECEDING` kończy okno przed aktualnym wierszem.
`CURRENT ROW` włączyłoby aktualny poziom do jego własnej średniej.
`AVG` pomija poziomy `NULL`: okno nadal ma do 10 incydentów, lecz średnia dotyczy tylko znanych poziomów.

Aby obejrzeć wynik bazowego CTE przed agregacją, jako końcówkę można użyć
`SELECT * FROM flagi ORDER BY data_incydentu, pseudo, imie_wroga;`.

### A. Roczne liczby dla band – część bazowa

Zdjęcie nie wymienia roku w strukturze wyniku, ale do rozróżnienia rocznych zestawień trzeba go wyświetlić.

```sql
SELECT b.nazwa AS nazwa_bandy, f.rok,
       COUNT(*) AS roczna_liczba_incydentow,
       COUNT(CASE WHEN f.ponizej_sredniej = 1 THEN 1 END) AS liczba_szukanych_incydentow
FROM flagi f
JOIN bandy b ON b.nr_bandy = f.nr_bandy
GROUP BY b.nr_bandy, b.nazwa, f.rok
ORDER BY b.nazwa, f.rok;
```

Nie licz przez `ponad_srednia = 0`: obejmuje to także równość, a szukamy ściśle niższego poziomu.
Wynik zawiera pary banda–rok z przynajmniej jednym incydentem; zadanie 2 nie wymaga pustych par.

### B. Rozszerzenie – trzy bandy w kolumnach

```sql
SELECT f.rok,
       COUNT(CASE WHEN b.nazwa = 'CZARNI RYCERZE' AND f.ponad_srednia = 1
                  THEN 1 END) AS liczba_CZARNI_RYCERZE,
       COUNT(CASE WHEN b.nazwa = 'BIALI LOWCY' AND f.ponad_srednia = 1
                  THEN 1 END) AS liczba_BIALI_LOWCY,
       COUNT(CASE WHEN b.nazwa = 'LACIACI MYSLIWI' AND f.ponad_srednia = 1
                  THEN 1 END) AS liczba_LACIACI_MYSLIWI
FROM flagi f
JOIN bandy b ON b.nr_bandy = f.nr_bandy
GROUP BY f.rok
ORDER BY f.rok;
```

To pivot przez agregację warunkową. Każdy rok występujący w danych pozostaje w wyniku,
również z trzema zerami. Filtr na trzy bandy przed obliczeniem okna zmieniłby zbiór poprzedników.

### C. Finalne zapytanie – procent miesięczny dla bandy

```sql
SELECT b.nazwa AS nazwa_bandy, f.rok, f.miesiac,
       COUNT(*) AS liczba_incydentow,
       COUNT(CASE WHEN f.ponad_srednia = 1 THEN 1 END) AS liczba_ponad_srednia,
       ROUND(
           100.0 * COUNT(CASE WHEN f.ponad_srednia = 1 THEN 1 END)
                 / NULLIF(COUNT(*), 0),
           2
       ) AS procent_ponad_srednia
FROM flagi f
JOIN bandy b ON b.nr_bandy = f.nr_bandy
GROUP BY b.nr_bandy, b.nazwa, f.rok, f.miesiac
ORDER BY b.nazwa, f.rok, f.miesiac;
```

Mianownik to **wszystkie incydenty danej bandy w danym miesiącu i roku**, także pierwszy incydent bez średniej.
Przykład: 3 ponad średnią na 8 incydentów daje `37.50` (%). `100.0` zapobiega dzieleniu całkowitemu.
`NULLIF` zabezpiecza dzielenie przez zero; tutaj każda istniejąca grupa ma przynajmniej jeden wiersz.
Miesiące bez incydentów nie pojawiają się w wyniku. Nie filtrujemy do trzech band, bo część finalna mówi „dla danej bandy”.

Pułapki i warianty:

- Nie resetuj okna na granicy roku ani miesiąca: grupowanie po okresie następuje **po** wyznaczeniu średniej.
- Jeśli raport ma dotyczyć wybranych lat, filtruj je dopiero po obliczeniu okna, aby zachować wcześniejsze incydenty.
- Jeśli wymagane jest **dokładnie 10 poprzedników**, w CTE `okno` dodaj
  `COUNT(*) OVER (ORDER BY wk.data_incydentu, wk.pseudo, wk.imie_wroga ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING) AS ile_poprzednich`
  i w obu flagach ustaw `NULL`, gdy `ile_poprzednich < 10`.
  Mianownik procentu nadal liczy wszystkie incydenty, chyba że polecenie ogranicza go do porównywalnych.

Kontrola na `lista01` (okno globalne, dostępni poprzednicy): 18 incydentów, 8 ponad średnią, 9 poniżej,
0 równych średniej i 1 bez poprzednika. Dla CZARNYCH RYCERZY w 2009: 3 incydenty, 1 poniżej średniej.
W rozszerzeniu dla 2011: odpowiednio `0, 0, 1`.

## 6. Przyjęcia do band: poprzednik, dni spokoju i lepsze koty (zdjęcie 3)

**Słowa kluczowe:** zadanie ze zdjęcia 3, w_stadku_od, poprzednik, LAG, dni spokoju, założyciel, Banda Pusta, LEFT JOIN, RANK, liczba lepszych kotów, remisy, myszy_extra

> Dla każdej bandy wyświetl koty z datą wstąpienia, imieniem poprzednika przyjętego do tej samej bandy
> oraz liczbą dni od jego przyjęcia. Pierwszy kot ma poprzednika „Założyciel”. Uwzględnij bandy bez kotów
> z opisem „Banda Pusta”. Dla każdego kota podaj liczbę kotów w bandzie o wyższym całkowitym przydziale myszy.
>
> Wynik: nazwa_bandy, imie_kota, w_stadku_od, poprzednik, dni_spokoju, liczba_lepszych_kotow_w_bandzie.

Interpretacja: przy jednakowych datach przyjęcia kolejność rozstrzyga `pseudo`; następny kot z tą samą datą
ma 0 dni spokoju. Założyciel nie ma poprzednika, więc jego `dni_spokoju` pozostają `NULL`.
Napis „Banda Pusta” wpisujemy do `imie_kota`, a miary i data pustej bandy pozostają `NULL`.
Zakładamy znany `w_stadku_od` i podstawowy przydział każdego kota (tak jest w danych z `lista01`).

Schemat: **LAG w każdej bandzie** + **RANK według przydziału** → **LEFT JOIN od wszystkich band**.

### Rozwiązanie (Oracle i PostgreSQL)

```sql
WITH przyjecia AS (
    SELECT k.*,
           LAG(k.pseudo) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS poprzednie_pseudo,
           LAG(k.imie) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS poprzednie_imie,
           LAG(k.w_stadku_od) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS poprzednia_data,
           RANK() OVER (
               PARTITION BY k.nr_bandy
               ORDER BY k.przydzial_myszy + COALESCE(k.myszy_extra, 0) DESC
           ) - 1 AS liczba_lepszych
    FROM kocury k
)
SELECT b.nazwa AS nazwa_bandy,
       CASE WHEN p.pseudo IS NULL THEN 'Banda Pusta'
            ELSE p.imie END AS imie_kota,
       p.w_stadku_od,
       CASE WHEN p.pseudo IS NULL THEN NULL
            WHEN p.poprzednie_pseudo IS NULL THEN 'Założyciel'
            ELSE p.poprzednie_imie END AS poprzednik,
       p.w_stadku_od - p.poprzednia_data AS dni_spokoju,
       p.liczba_lepszych AS liczba_lepszych_kotow_w_bandzie
FROM bandy b
LEFT JOIN przyjecia p ON p.nr_bandy = b.nr_bandy
ORDER BY b.nr_bandy, p.w_stadku_od, p.pseudo;
```

Dlaczego `RANK() - 1`?

| Przydział całkowity | RANK malejąco | Liczba kotów z większym przydziałem |
| --- | --- | --- |
| 100 | 1 | 0 |
| 100 | 1 | 0 |
| 80 | 3 | 2 |
| 70 | 4 | 3 |

`DENSE_RANK() - 1` policzyłoby różne **wartości** przydziału, a nie koty.
`ROW_NUMBER() - 1` uznałoby jednego z remisujących za lepszego. Do `ORDER BY` wewnątrz `RANK`
nie dodawaj `pseudo`, bo zlikwiduje remisy przydziałów.

Alternatywa bez rankingu: w CTE zamiast `RANK() OVER (...) - 1` można wstawić podzapytanie skorelowane:

```sql
(SELECT COUNT(*)
 FROM kocury s
 WHERE s.nr_bandy = k.nr_bandy
   AND s.przydzial_myszy + COALESCE(s.myszy_extra, 0)
       > k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) AS liczba_lepszych
```

Ten wariant obsługuje też nieznany podstawowy przydział: porównanie z `NULL` nie jest prawdziwe,
więc taki kot nie jest liczony jako lepszy. W rankingu należałoby najpierw ustalić sposób traktowania braków.

Pułapki:

- `LAG` i `RANK` mają **inne sortowanie**: poprzednik według daty, lepsze koty według przydziału.
- `LAG(imie)` zwraca imię, nie pseudonim. Do rozpoznania pierwszego kota służy `LAG(pseudo)` (klucz nie ma `NULL`).
- Najpierw liczymy okna na kotach, dopiero potem dołączamy puste bandy. Wiersz pustej bandy nie jest kotem.
- Oracle: odejmowanie `DATE` zwraca liczbę dni (z ułamkiem, jeśli zapisano godziny). Dla pełnych dni kalendarzowych
  można użyć `TRUNC(p.w_stadku_od) - TRUNC(p.poprzednia_data)`.
  PostgreSQL: `date - date` daje całkowitą liczbę dni.

Kontrola na `lista01`: **19 wierszy** (18 kotów + pusta banda ROCKERSI).
W SZEFOSTWIE kolejność imion to MRUCZEK → CHYTRY → RUDA → MICKA; dni spokoju: `NULL`, 124, 1596, 1123;
liczby lepszych kotów: 0, 3, 2, 1.

## Schematy do zapamiętania

**Słowa kluczowe:** schematy, ściąga, sciaga, wzorce, większy niż średnia, co najmniej N, drzewa, jako jedyny, przydział całkowity

| Treść zadania                                     | Konstrukcja                                                   |
| ------------------------------------------------- | ------------------------------------------------------------- |
| „większy niż średnia dla tej samej X”             | podzapytanie skorelowane `WHERE s.x = k.x` albo `AVG() OVER (PARTITION BY x)` |
| „bandy, w których co najmniej N kotów …”          | filtr w `WHERE`, potem `GROUP BY banda HAVING COUNT(*) >= N`  |
| „drzewa / poddrzewa hierarchii”                   | `CONNECT BY` bez `START WITH` + `CONNECT_BY_ROOT`, albo rekurencyjne `WITH` od każdego kota |
| „jako jedyny / żaden inny”                        | `NOT EXISTS (… AND inny.pk <> ja.pk)` albo `HAVING COUNT(DISTINCT …) = 1` |
| „przydział całkowity”                             | `przydzial_myszy + COALESCE(myszy_extra, 0)`                  |
| „wszystkie gatunki w każdym roku, także bez incydentów” | `CROSS JOIN` wymiarów + `LEFT JOIN` faktów |
| „średnia z 10 poprzednich incydentów” | `AVG(...) OVER (ORDER BY ... ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING)` |
| „poprzedni kot w bandzie” | `LAG(...) OVER (PARTITION BY nr_bandy ORDER BY w_stadku_od, pseudo)` |
| „liczba kotów o większym przydziale” | `RANK() OVER (PARTITION BY nr_bandy ORDER BY calk DESC) - 1` |
