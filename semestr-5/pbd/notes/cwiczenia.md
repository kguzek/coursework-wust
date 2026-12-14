# Ćwiczenia SQL – raporty, funkcje okna i porównania kotów

**Słowa kluczowe:** ćwiczenia, zadania treningowe, ekstrapolacja, pivot, CTE, średnia krocząca, LAG, LEAD, RANK, inne bandy, pierwszy incydent

Punktem wyjścia są trzy wcześniejsze przykłady, rzeczywiste pytania z kartkówki 1 przekazane
przez użytkownika oraz trzy nowe przykłady ze zdjęć
([zadania 4–6](przyklady-zadan.md#4-incydenty-według-gatunku-roku-i-kategorii-wrogości-zdjęcie-1)).
Poniższe pytania są **autorskim zestawem treningowym**, a nie znaną treścią kartkówki 2.
Jedna kartkówka pozwala wskazać sensowne kierunki zmian, ale nie oszacować ich prawdopodobieństwa liczbowo.

## Spis treści

- [1. Co zmieniło się na kartkówce 1](#1-co-zmieniło-się-na-kartkówce-1)
- [2. Jakich zmian oczekiwać w nowych przykładach](#2-jakich-zmian-oczekiwać-w-nowych-przykładach)
- [3. Próbne zadanie 1 – raport band według kategorii wrogości](#3-próbne-zadanie-1--raport-band-według-kategorii-wrogości)
- [4. Próbne zadanie 2 – pierwszy incydent ponad średnią w roku](#4-próbne-zadanie-2--pierwszy-incydent-ponad-średnią-w-roku)
- [5. Próbne zadanie 3 – następca i lepsze koty z innych band](#5-próbne-zadanie-3--następca-i-lepsze-koty-z-innych-band)
- [6. Warianty do przećwiczenia](#6-warianty-do-przećwiczenia)
- [7. Kolejność nauki](#7-kolejność-nauki)

## 1. Co zmieniło się na kartkówce 1

Tematy trzeba dopasować **po treści**, nie po numerze pytania:

| Wcześniejszy przykład | Rzeczywiste zadanie z kartkówki 1 | Zmiana umiejętności potrzebnych do rozwiązania |
| --- | --- | --- |
| Koty jako jedyne w bandzie z incydentem z danym gatunkiem | Koty z incydentami z co najmniej 2 gatunkami; dla każdego tylko najstarszy incydent, funkcja, wróg, poziom, data i dni stażu; sortowanie po `pseudo` | Zmiana warunku kwalifikacji, `COUNT(DISTINCT gatunek)`, wybór jednego wiersza i odejmowanie dat |
| Poddrzewa z co najmniej 2 kotami i sumą przydziałów > 200 | Wszystkie pary przodek–potomek z różnych band, z odległością i nazwami band; sortowanie po odległości malejąco i pseudonimie podwładnego | Hierarchia zostaje, ale zamiast agregatu trzeba zwrócić pary, odległość i dane obu końców relacji |
| Bandy z co najmniej 2 kotami ponad średnią tej samej płci i funkcji | Koty ponad średnią całkowitego przydziału dla tej samej funkcji **w innych bandach**, wynik `pseudo, przydzial` | Zmiana grupy odniesienia, wyłączenie własnej bandy i wynik na poziomie kota |

W trzecim rzeczywistym zadaniu opis wspomina imiona, a struktura wyniku podaje `pseudo`.
Do ćwiczeń przyjmujemy wskazaną strukturę `pseudo, przydzial`.

Wspólna obserwacja: wracają te same dane i główne konstrukcje, lecz zmieniają się **warunek, zbiór porównawczy
lub poziom szczegółowości wyniku**. Pojawia się też łączenie kilku operacji w jednym zadaniu.
Nie ma podstaw, żeby zakładać, że wystarczy podmiana liczb w przykładzie.

## 2. Jakich zmian oczekiwać w nowych przykładach

| Nowy przykład ze zdjęcia | Co przede wszystkim opanować | Uzasadniona ekstrapolacja |
| --- | --- | --- |
| Gatunek × rok, liczba i średnia w kategoriach, zera dla braków | `CROSS JOIN`, `LEFT JOIN`, `COUNT/AVG(CASE ...)`, komplet par wymiarów | Raport po bandach zamiast gatunków, procent zamiast średniej, liczba różnych kotów zamiast incydentów |
| Średnia z 10 poprzednich incydentów, CTE, agregacje i procenty | `AVG OVER`, `ROWS`, etapy `WITH`, właściwy mianownik procentu | Okno tej samej bandy/kota/gatunku, wybór pierwszego lub ostatniego incydentu spełniającego warunek |
| Poprzednik przyjęcia, odstęp dni, liczba lepszych kotów, puste bandy | `LAG/LEAD`, różne sortowania okien, remisy, porównanie skorelowane | Następca zamiast poprzednika; porównanie z tą samą funkcją w innych bandach; ranking lub wybór największej przerwy |

Najmocniej wsparty wcześniejszą kartkówką jest motyw **zmiany zbioru odniesienia** oraz **wyboru pojedynczego
wiersza z grupy**. Zamiana `LAG` na `LEAD` i zmiana miar raportu są dodatkowymi wariantami treningowymi;
nie wynikają bezpośrednio z treści kartkówki 1.

W rozwiązaniach używamy schematu `lista01`: poziom agresji interpretujemy jako `wrogowie.stopien_wrogosci`,
a całkowity przydział jako `przydzial_myszy + COALESCE(myszy_extra, 0)`.
Nie korzystamy z `Historia_incydentow`. Każdy blok poniżej jest samodzielnym zapytaniem.
Logikę rozwiązań sprawdzono w SQLite po dostosowaniu składni dat, na danych z `lista01` i przypadkach
brzegowych; nie uruchamiano zapytań bezpośrednio w Oracle ani PostgreSQL.

## 3. Próbne zadanie 1 – raport band według kategorii wrogości

> Dla każdej bandy i każdego roku 2009, 2010, 2011 wypisz liczbę incydentów o niskim [1–4], średnim [5–8]
> i wysokim [9–10] poziomie wrogości. Dodatkowo podaj liczbę różnych kotów uczestniczących w incydentach
> oraz procent incydentów o wysokim poziomie wrogości. Uwzględnij bandy bez incydentów i bez kotów.
> Brakujące miary zastąp 0. Sortuj po nazwie bandy, następnie roku.
>
> Wynik: nazwa_bandy, rok, niski_liczba, sredni_liczba, wysoki_liczba, liczba_kotow, procent_wysokich.

**Dlaczego taki wariant:** zachowuje raport przestawny i puste grupy z przykładu, a zmienia wymiar oraz miary.
Podobnie na kartkówce 1 zmieniono grupowanie i warunek zliczania gatunków.

Schemat: **bandy × lata** → **incydenty z przypisaną bandą** → **agregacja warunkowa + procent**.
Mianownik procentu to wszystkie incydenty danej bandy w roku; nie liczba kotów i nie suma poziomów.

### Rozwiązanie (Oracle)

```sql
WITH lata (rok) AS (
    SELECT 2009 FROM dual UNION ALL
    SELECT 2010 FROM dual UNION ALL
    SELECT 2011 FROM dual
),
incydenty AS (
    SELECT k.nr_bandy, wk.pseudo, wk.imie_wroga,
           EXTRACT(YEAR FROM wk.data_incydentu) AS rok,
           w.stopien_wrogosci AS poziom
    FROM wrogowie_kocurow wk
    JOIN kocury k ON k.pseudo = wk.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
    WHERE wk.data_incydentu >= DATE '2009-01-01'
      AND wk.data_incydentu < DATE '2012-01-01'
)
SELECT b.nazwa AS nazwa_bandy, l.rok,
       COUNT(CASE WHEN i.poziom BETWEEN 1 AND 4 THEN 1 END) AS niski_liczba,
       COUNT(CASE WHEN i.poziom BETWEEN 5 AND 8 THEN 1 END) AS sredni_liczba,
       COUNT(CASE WHEN i.poziom BETWEEN 9 AND 10 THEN 1 END) AS wysoki_liczba,
       COUNT(DISTINCT i.pseudo) AS liczba_kotow,
       COALESCE(ROUND(
           100.0 * COUNT(CASE WHEN i.poziom BETWEEN 9 AND 10 THEN 1 END)
                 / NULLIF(COUNT(i.imie_wroga), 0), 2
       ), 0) AS procent_wysokich
FROM bandy b
CROSS JOIN lata l
LEFT JOIN incydenty i ON i.nr_bandy = b.nr_bandy AND i.rok = l.rok
GROUP BY b.nr_bandy, b.nazwa, l.rok
ORDER BY b.nazwa, l.rok;
```

PostgreSQL: usuń trzy `FROM dual`.

Pułapki:

- Po `LEFT JOIN` mianownik `COUNT(*)` wynosiłby 1 nawet dla pustej pary. Liczymy klucz incydentu z prawej strony.
- Jeden kot z trzema incydentami zwiększa liczbę incydentów o 3, ale `liczba_kotow` tylko o 1.
- Przy nieznanym poziomie incydent jest w mianowniku, lecz nie należy do żadnej kategorii.
  Jeśli treść każe liczyć procent tylko wśród znanych poziomów, mianownik zmienia się na `COUNT(i.poziom)`.
- Nie przenoś filtra incydentów do końcowego `WHERE`, bo znikną puste grupy.

Kontrola na `lista01`: 15 wierszy. CZARNI RYCERZE w 2009 mają 1 incydent niski, 0 średnich,
2 wysokie, 3 różne koty i `66.67` procent wysokich. ROCKERSI mają wszystkie miary równe 0.

## 4. Próbne zadanie 2 – pierwszy incydent ponad średnią w roku

> Dla każdego incydentu oblicz średnią wrogość z maksymalnie 10 poprzednich incydentów tej samej bandy,
> bez bieżącego. Dla każdej bandy i roku, w którym wystąpił incydent o poziomie większym od tej średniej,
> wypisz tylko pierwszy taki incydent. Dołącz roczną liczbę wszystkich incydentów bandy i procent tych,
> które miały poziom większy od średniej swoich poprzedników. Sortuj po nazwie bandy i roku.
>
> Wynik: nazwa_bandy, rok, pseudo, imie_wroga, data_incydentu, stopien_wrogosci, srednia_10,
> roczna_liczba_incydentow, procent_ponad_srednia.

**Dlaczego taki wariant:** łączy nowe okno kroczące i raport procentowy z wyborem pierwszego incydentu,
który pojawił się na rzeczywistej kartkówce 1. Okno jest teraz ograniczone do bandy.

Pierwszy incydent bandy nie ma średniej, więc nie kwalifikuje się jako ponadprzeciętny,
ale pozostaje w rocznym mianowniku. Remisy dat rozstrzygamy po `pseudo, imie_wroga`.
Okno przechodzi przez granice lat. Dopiero raport i wybór pierwszego incydentu dzielimy po roku.

### Rozwiązanie (Oracle i PostgreSQL)

```sql
WITH okno AS (
    SELECT k.nr_bandy, wk.pseudo, wk.imie_wroga, wk.data_incydentu,
           w.stopien_wrogosci,
           EXTRACT(YEAR FROM wk.data_incydentu) AS rok,
           AVG(w.stopien_wrogosci) OVER (
               PARTITION BY k.nr_bandy
               ORDER BY wk.data_incydentu, wk.pseudo, wk.imie_wroga
               ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING
           ) AS srednia_10
    FROM wrogowie_kocurow wk
    JOIN kocury k ON k.pseudo = wk.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
),
roczne AS (
    SELECT nr_bandy, rok,
           COUNT(*) AS roczna_liczba_incydentow,
           COUNT(CASE WHEN stopien_wrogosci > srednia_10 THEN 1 END) AS liczba_ponad
    FROM okno
    GROUP BY nr_bandy, rok
),
kandydaci AS (
    SELECT o.*,
           ROW_NUMBER() OVER (
               PARTITION BY nr_bandy, rok
               ORDER BY data_incydentu, pseudo, imie_wroga
           ) AS rn
    FROM okno o
    WHERE stopien_wrogosci > srednia_10
)
SELECT b.nazwa AS nazwa_bandy, p.rok, p.pseudo, p.imie_wroga,
       p.data_incydentu, p.stopien_wrogosci, p.srednia_10,
       r.roczna_liczba_incydentow,
       ROUND(100.0 * r.liczba_ponad / NULLIF(r.roczna_liczba_incydentow, 0), 2)
           AS procent_ponad_srednia
FROM kandydaci p
JOIN roczne r ON r.nr_bandy = p.nr_bandy AND r.rok = p.rok
JOIN bandy b ON b.nr_bandy = p.nr_bandy
WHERE p.rn = 1
ORDER BY b.nazwa, p.rok;
```

Kolejność etapów ma znaczenie:

1. `okno`: wszyscy poprzednicy, jeszcze bez filtra na poziom lub rok raportu.
2. `roczne`: licznik i mianownik z pełnego zbioru incydentów.
3. `kandydaci`: filtr na ponadprzeciętne incydenty, a potem numerowanie tych kandydatów.
4. Wynik: `rn = 1` oznacza pierwszy **spełniający warunek**, nie pierwszy dowolny incydent.

`ROW_NUMBER` w `okno`, przed filtrem, wybrałoby pierwszy incydent roku i dopiero potem sprawdziło jego poziom.
To inne zadanie. Z kolei procent liczony wyłącznie na kandydatach zawsze wynosiłby 100%.

Kontrola na `lista01`: 4 wiersze. Dla CZARNYCH RYCERZY w 2009 pierwszy taki incydent to
LASKA–KAZIO z 2009-01-07: poziom 10, średnia poprzedników 5.5, 3 incydenty w roku i `66.67` procent ponad średnią.

## 5. Próbne zadanie 3 – następca i lepsze koty z innych band

> Dla każdego kota podaj nazwę bandy, pseudonim, datę przyjęcia, imię kota przyjętego bezpośrednio po nim
> do tej samej bandy i liczbę dni do tego przyjęcia. Jeśli następcy nie ma, wpisz „Ostatni”.
> Dodatkowo policz koty o tej samej funkcji, należące do innych band, które otrzymują ściśle większy
> całkowity przydział myszy. Uwzględnij puste bandy z napisem „Banda Pusta” w kolumnie pseudonimu.
> Sortuj po nazwie bandy, dacie przyjęcia i pseudonimie.
>
> Wynik: nazwa_bandy, pseudo, w_stadku_od, nastepca, dni_do_nastepnego, liczba_lepszych_w_innych_bandach.

**Dlaczego taki wariant:** odwraca kierunek sąsiedztwa z przykładu (`LAG` → `LEAD`) i wykorzystuje warunek
„ta sama funkcja, inne bandy” z rzeczywistego pytania 3 kartkówki 1.

Zakładamy znaną datę przyjęcia. Kolejność przy równych datach rozstrzyga `pseudo`.
Nieznana banda nie spełnia warunku „inna banda”; `NULL <> nr_bandy` nie daje prawdy.
Pusta banda ma pozostałe kolumny `NULL`; ostatni kot ma `dni_do_nastepnego = NULL`.

### Rozwiązanie (Oracle i PostgreSQL)

```sql
WITH nastepcy AS (
    SELECT k.*,
           LEAD(k.pseudo) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS nastepne_pseudo,
           LEAD(k.imie) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS nastepne_imie,
           LEAD(k.w_stadku_od) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS nastepna_data,
           (SELECT COUNT(*)
            FROM kocury s
            WHERE s.funkcja = k.funkcja
              AND s.nr_bandy <> k.nr_bandy
              AND s.przydzial_myszy + COALESCE(s.myszy_extra, 0)
                  > k.przydzial_myszy + COALESCE(k.myszy_extra, 0)
           ) AS liczba_lepszych
    FROM kocury k
)
SELECT b.nazwa AS nazwa_bandy,
       CASE WHEN n.pseudo IS NULL THEN 'Banda Pusta'
            ELSE n.pseudo END AS pseudo,
       n.w_stadku_od,
       CASE WHEN n.pseudo IS NULL THEN NULL
            WHEN n.nastepne_pseudo IS NULL THEN 'Ostatni'
            ELSE n.nastepne_imie END AS nastepca,
       n.nastepna_data - n.w_stadku_od AS dni_do_nastepnego,
       n.liczba_lepszych AS liczba_lepszych_w_innych_bandach
FROM bandy b
LEFT JOIN nastepcy n ON n.nr_bandy = b.nr_bandy
ORDER BY b.nazwa, n.w_stadku_od, n.pseudo;
```

Pułapki:

- `RANK() - 1` z podziałem po bandzie nie rozwiązuje tego wariantu: porównujemy z kotami **spoza bandy**,
  dodatkowo tylko tej samej funkcji. Podzapytanie skorelowane wyraża te warunki wprost.
- Gdy nie ma kotów spełniających porównanie, `COUNT(*)` zwraca 0. To inny przypadek niż pusta banda,
  dla której `LEFT JOIN` daje brak wiersza kota i `NULL` w miarze.
- W `LEAD` sortujemy rosnąco po dacie. Odejmujemy **datę bieżącą od następnej**, aby otrzymać dodatni odstęp.
- Oracle `DATE - DATE` zwraca dni, także ułamkowe przy zapisanych godzinach; PostgreSQL `date - date` zwraca całe dni.

Kontrola na `lista01`: 19 wierszy, w tym pusta banda ROCKERSI. Następcą TYGRYSA jest CHYTRY,
przyjęty 124 dni później. Ostatnim kotem SZEFOSTWA jest LOLA, więc ma wpis „Ostatni” i odstęp `NULL`.

## 6. Warianty do przećwiczenia

To alternatywne zmiany polecenia, nie dodatkowe wymagania trzech zadań powyżej.

| Zmiana w treści | Co zmienić w SQL | Na co uważać |
| --- | --- | --- |
| Średnia z poprzednich incydentów tego samego kota | `PARTITION BY wk.pseudo` w oknie średniej | Raport nadal może grupować po bandzie i roku |
| Średnia dla tego samego gatunku | `PARTITION BY w.gatunek` | Potrzebne złączenie `wrogowie` przed oknem |
| Dokładnie 10 poprzednich incydentów | Dodać `COUNT(*) OVER` z identycznym oknem i wymagać wyniku 10 | `COUNT(poziom)` liczy tylko znane poziomy, więc stawia inny warunek |
| Ostatni kwalifikujący się incydent roku | W rankingu kandydatów sortować po dacie i kluczu malejąco | Nie zmieniać porządku okna średniej, które nadal patrzy w przeszłość |
| Pierwszy incydent kota mającego co najmniej 2 gatunki wrogów | Osobne CTE `GROUP BY pseudo HAVING COUNT(DISTINCT gatunek) >= 2`, potem `ROW_NUMBER` po incydentach kota | Kwalifikacja dotyczy całej historii kota, a wynik jednego wiersza |
| Procent różnych kotów z incydentem o wysokim poziomie | Licznik `COUNT(DISTINCT CASE WHEN poziom >= 9 THEN pseudo END)`, mianownik `COUNT(DISTINCT pseudo)` | Jeden kot może być w wielu kategoriach, więc ich procenty nie muszą sumować się do 100% |
| Średnia przydziału tej samej funkcji w innych bandach | W podzapytaniu z zadania 3 użyć `AVG(calk)` i porównać przydział bieżącego kota z wynikiem | Brak grupy odniesienia daje `NULL`, więc kot nie przechodzi `>` |
| Kot po największej przerwie w przyjęciach w każdej bandzie | Najpierw `LAG` i różnica dat, potem `RANK` po różnicy malejąco | Założyciela z odstępem `NULL` odfiltrować przed rankingiem; `RANK` zachowa wszystkie remisy |
| Dwa najlepsze koty w bandzie | `RANK() <= 2`, `DENSE_RANK() <= 2` albo `ROW_NUMBER() <= 2`, zależnie od treści | To odpowiednio pierwsze dwie pozycje z remisami, dwa różne przydziały lub dokładnie dwa koty |

## 7. Kolejność nauki

1. **Ustalaj, czym jest jeden wiersz wyniku.** Incydent, kot, banda–rok czy pierwszy kwalifikujący się incydent?
   To rozstrzyga, czy potrzeba agregacji, funkcji okna czy wyboru `rn = 1`.
2. **Umiej zmienić zbiór porównawczy.** Całe stado → ta sama banda → ta sama funkcja w innych bandach.
   `PARTITION BY funkcja, nr_bandy` liczy własną bandę, więc nie zastępuje warunku „inne bandy”.
3. **Przećwicz kolejność CTE.** Pełne dane → okno → flagi / raport → kandydaci → wybór wiersza.
   Filtr okresu raportu nie może przypadkiem usunąć poprzedników okna.
4. **Opanuj puste grupy i mianownik.** Pełny zestaw band/gatunków × okresy, `LEFT JOIN`,
   `COUNT` po kluczu prawej tabeli, `NULLIF`, a dopiero na końcu `COALESCE`.
5. **Rozróżniaj narzędzia sąsiedztwa i rankingu.** `LAG/LEAD` – sąsiad według wybranej kolejności;
   `ROW_NUMBER` – jeden reprezentant; `RANK` – pozycja z remisami; podzapytanie – dowolny zbiór porównawczy.

Do samodzielnej próby najpierw rozwiąż trzy zadania bez zaglądania do SQL, a potem dla każdego zmień
jeden warunek z tabeli wariantów. Celem jest umieć przebudować zapytanie po zmianie treści.
