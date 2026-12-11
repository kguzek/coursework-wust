-- Lista 5 - PostgreSQL, zadania 1-16
-- Wartosci interaktywne: psql pyta o nie, chyba ze podano -v pseudo=... -v n=...
\if :{?pseudo}
\else
\prompt 'Podaj pseudonim kota: ' pseudo
\endif
\if :{?n}
\else
\prompt 'Prosze podac wartosc dla n: ' n
\endif

-- Zadanie 1
-- LASKA ma dwa takie incydenty, wiec drugie CTE usuwa powtorzenia (DISTINCT).
WITH kotki AS (
  SELECT pseudo FROM kocury WHERE plec = 'D'
), zadziorne AS (
  SELECT DISTINCT wk.pseudo
  FROM wrogowie_kocurow wk
  JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
  WHERE w.stopien_wrogosci > 5
)
SELECT k.pseudo AS "Zadziorne kotki"
FROM kotki k
JOIN zadziorne z ON z.pseudo = k.pseudo
ORDER BY k.pseudo;

-- Zadanie 2
-- Rekurencja przechodzi tez przez kotki (KURKA), plec filtrujemy na koncu.
-- SEARCH DEPTH FIRST porzadkuje wiersze zgodnie z drzewem podleglosci.
WITH RECURSIVE podlegli AS (
  SELECT pseudo, plec, funkcja, nr_bandy, 1 AS poziom
  FROM kocury
  WHERE plec = 'M' AND funkcja = 'BANDZIOR'
  UNION ALL
  SELECT k.pseudo, k.plec, k.funkcja, k.nr_bandy, p.poziom + 1
  FROM kocury k
  JOIN podlegli p ON k.szef = p.pseudo
) SEARCH DEPTH FIRST BY pseudo SET kolejnosc
SELECT poziom AS "Poziom", pseudo AS "Pseudonim", funkcja AS "Funkcja",
       nr_bandy AS "Nr bandy"
FROM podlegli
WHERE plec = 'M'
ORDER BY kolejnosc;

-- Zadanie 3
-- Drzewo budujemy od kota bez szefa; filtr dodatku dziala po zbudowaniu,
-- zeby poziom odpowiadal miejscu w pelnej hierarchii.
WITH RECURSIVE drzewo AS (
  SELECT pseudo, imie, funkcja, szef, myszy_extra, 0 AS poziom
  FROM kocury
  WHERE szef IS NULL
  UNION ALL
  SELECT k.pseudo, k.imie, k.funkcja, k.szef, k.myszy_extra, d.poziom + 1
  FROM kocury k
  JOIN drzewo d ON k.szef = d.pseudo
) SEARCH DEPTH FIRST BY pseudo SET kolejnosc
SELECT rpad(lpad(poziom::text, poziom * 4 + 1, '===>'), 16) || imie AS "Hierarchia",
       COALESCE(szef, 'Sam sobie panem') AS "Pseudo szefa",
       funkcja AS "Funkcja"
FROM drzewo
WHERE myszy_extra IS NOT NULL
ORDER BY kolejnosc;

-- Zadanie 4
-- Przydzial podstawowy, jak w przykladzie: z dodatkiem doszlaby MALA.
SELECT k.pseudo AS "Pseudonim", b.nazwa AS "Nazwa bandy"
FROM kocury k
JOIN funkcje f ON f.funkcja = k.funkcja
LEFT JOIN bandy b ON b.nr_bandy = k.nr_bandy
WHERE NOT EXISTS (SELECT 1 FROM kocury p WHERE p.szef = k.pseudo)
  AND EXISTS (SELECT 1 FROM wrogowie_kocurow w WHERE w.pseudo = k.pseudo)
  AND k.przydzial_myszy >= f.min_myszy + (f.max_myszy - f.min_myszy) / 3
ORDER BY b.nazwa, k.pseudo;

-- Zadanie 5
-- Widok tymczasowy znika z koncem sesji; na bazie kursowej wystarcza SELECT.
-- Statystyki dotycza przydzialu podstawowego, jak w przykladzie.
CREATE OR REPLACE TEMP VIEW v_statystyki_band AS
SELECT b.nazwa AS nazwa_bandy,
       ROUND(AVG(k.przydzial_myszy), 2) AS sre_spoz,
       MAX(k.przydzial_myszy) AS max_spoz,
       MIN(k.przydzial_myszy) AS min_spoz,
       COUNT(*) AS koty,
       COUNT(k.myszy_extra) AS koty_z_dod
FROM bandy b
JOIN kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nr_bandy, b.nazwa;

SELECT * FROM v_statystyki_band ORDER BY nazwa_bandy;

SELECT k.pseudo AS "PSEUDONIM", k.imie AS "IMIE", k.funkcja AS "FUNKCJA",
       k.przydzial_myszy AS "ZJADA",
       'OD ' || v.min_spoz || ' DO ' || v.max_spoz AS "GRANICE SPOZYCIA",
       k.w_stadku_od AS "LOWI OD"
FROM kocury k
JOIN bandy b ON b.nr_bandy = k.nr_bandy
JOIN v_statystyki_band v ON v.nazwa_bandy = b.nazwa
WHERE k.pseudo = upper(:'pseudo');

-- Zadanie 6
-- Miejsce = liczba roznych wartosci spozycia >= spozyciu kota, wiec koty
-- o rownym spozyciu dziela miejsce, a kolejne miejsce nie jest pomijane.

-- Zadanie 6a: podzapytanie skorelowane
SELECT k.pseudo AS "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS "ZJADA"
FROM kocury k
WHERE (SELECT COUNT(DISTINCT m.przydzial_myszy + COALESCE(m.myszy_extra, 0))
       FROM kocury m
       WHERE m.przydzial_myszy + COALESCE(m.myszy_extra, 0)
             >= k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) <= :n
ORDER BY 2 DESC, 1;

-- Zadanie 6b: PostgreSQL nie ma ROWNUM; jego role pelni LIMIT
-- na posortowanej liscie roznych wartosci spozycia.
SELECT k.pseudo AS "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS "ZJADA"
FROM kocury k
WHERE k.przydzial_myszy + COALESCE(k.myszy_extra, 0) IN (
  SELECT DISTINCT przydzial_myszy + COALESCE(myszy_extra, 0) AS zjada
  FROM kocury
  ORDER BY zjada DESC
  LIMIT :n)
ORDER BY 2 DESC, 1;

-- Zadanie 6c: zlaczenie Kocury z Kocury
SELECT k.pseudo AS "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS "ZJADA"
FROM kocury k
JOIN kocury m ON m.przydzial_myszy + COALESCE(m.myszy_extra, 0)
                 >= k.przydzial_myszy + COALESCE(k.myszy_extra, 0)
GROUP BY k.pseudo, k.przydzial_myszy, k.myszy_extra
HAVING COUNT(DISTINCT m.przydzial_myszy + COALESCE(m.myszy_extra, 0)) <= :n
ORDER BY 2 DESC, 1;

-- Zadanie 6d: funkcja analityczna
SELECT pseudo AS "PSEUDO", zjada AS "ZJADA"
FROM (
  SELECT pseudo, przydzial_myszy + COALESCE(myszy_extra, 0) AS zjada,
         DENSE_RANK() OVER (ORDER BY przydzial_myszy + COALESCE(myszy_extra, 0) DESC)
           AS miejsce
  FROM kocury
) t
WHERE miejsce <= :n
ORDER BY 2 DESC, 1;

-- Zadanie 7
-- PostgreSQL nie ma PIVOT: kolumny tworzy SUM ... FILTER. LEFT JOIN zachowuje
-- ROCKERSOW, a kolumny HONOROWA i pusta ROCKERSI maja wartosci NULL.
CREATE OR REPLACE TEMP VIEW v_bandy_funkcje AS
SELECT b.nazwa,
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) FILTER (WHERE k.funkcja = 'SZEFUNIO') AS szefunio,
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) FILTER (WHERE k.funkcja = 'BANDZIOR') AS bandzior,
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) FILTER (WHERE k.funkcja = 'LOWCZY') AS lowczy,
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) FILTER (WHERE k.funkcja = 'LAPACZ') AS lapacz,
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) FILTER (WHERE k.funkcja = 'KOT') AS kot,
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) FILTER (WHERE k.funkcja = 'MILUSIA') AS milusia,
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) FILTER (WHERE k.funkcja = 'DZIELCZY') AS dzielczy,
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) FILTER (WHERE k.funkcja = 'HONOROWA') AS honorowa
FROM bandy b
LEFT JOIN kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nr_bandy, b.nazwa;

SELECT * FROM v_bandy_funkcje ORDER BY nazwa;

-- Zadanie 8
-- Odpowiednik UNPIVOT: LATERAL z lista VALUES daje 8 wierszy na bande.
-- Warunek IS NOT NULL odpowiada UNPIVOT (EXCLUDE NULLS): 14 wierszy.
SELECT v.nazwa AS "NAZWA", u.funkcja AS "FUNKCJA", u.zjada AS "ZJADA"
FROM v_bandy_funkcje v
CROSS JOIN LATERAL (VALUES
  ('SZEFUNIO', v.szefunio), ('BANDZIOR', v.bandzior), ('LOWCZY', v.lowczy),
  ('LAPACZ', v.lapacz), ('KOT', v.kot), ('MILUSIA', v.milusia),
  ('DZIELCZY', v.dzielczy), ('HONOROWA', v.honorowa)
) AS u(funkcja, zjada)
WHERE u.zjada IS NOT NULL
ORDER BY 1, 2;

-- Bez warunku (INCLUDE NULLS): 5 band x 8 funkcji = 40 wierszy.
SELECT v.nazwa AS "NAZWA", u.funkcja AS "FUNKCJA", u.zjada AS "ZJADA"
FROM v_bandy_funkcje v
CROSS JOIN LATERAL (VALUES
  ('SZEFUNIO', v.szefunio), ('BANDZIOR', v.bandzior), ('LOWCZY', v.lowczy),
  ('LAPACZ', v.lapacz), ('KOT', v.kot), ('MILUSIA', v.milusia),
  ('DZIELCZY', v.dzielczy), ('HONOROWA', v.honorowa)
) AS u(funkcja, zjada)
ORDER BY 1, 2;

-- Zadanie 9
-- v_szefostwo czyta jedna tabele bez agregacji, wiec kazdy wiersz widoku
-- odpowiada jednemu kotu i PostgreSQL przenosi DML automatycznie na kocury.
-- v_bandy_funkcje grupuje (GROUP BY, SUM): wiersz widoku to suma wielu kotow,
-- wiec zmiany nie da sie jednoznacznie przeniesc na tabele bazowa
-- (PostgreSQL: "Views containing GROUP BY are not automatically updatable").
CREATE OR REPLACE TEMP VIEW v_szefostwo AS
SELECT pseudo, imie, plec, funkcja, szef, w_stadku_od,
       przydzial_myszy, myszy_extra, nr_bandy
FROM kocury
WHERE nr_bandy = 1
WITH CHECK OPTION;

SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od
FROM v_szefostwo ORDER BY pseudo;

BEGIN;
UPDATE v_szefostwo SET przydzial_myszy = 120 WHERE pseudo = 'TYGRYS';
INSERT INTO v_szefostwo (pseudo, imie, plec, funkcja, szef, w_stadku_od,
                         przydzial_myszy, nr_bandy)
VALUES ('FELUS', 'FELIKS', 'D', 'KOT', 'TYGRYS', DATE '2012-02-02', 45, 1);
DELETE FROM v_szefostwo WHERE pseudo = 'LOLA';
SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od
FROM v_szefostwo ORDER BY pseudo;
ROLLBACK;

SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od
FROM v_szefostwo ORDER BY pseudo;

-- WITH CHECK OPTION odrzuca przeniesienie kota do innej bandy. Po bledzie
-- PostgreSQL przerywa transakcje: kolejne polecenia sa ignorowane,
-- a zakonczyc ja mozna tylko przez ROLLBACK (COMMIT tez wycofuje zmiany).
BEGIN;
UPDATE v_szefostwo SET przydzial_myszy = 120 WHERE pseudo = 'TYGRYS';
UPDATE v_szefostwo SET nr_bandy = 2 WHERE pseudo = 'BOLEK';
SELECT pseudo, przydzial_myszy, nr_bandy FROM v_szefostwo ORDER BY pseudo;
ROLLBACK;

-- Zadanie 10
-- GROUPING odroznia wiersz podsumowania od wartosci NULL w danych.
-- Kocury JOIN bandy pomija pusta bande ROCKERSI, jak w przykladzie.
SELECT CASE WHEN GROUPING(b.nazwa) = 1 THEN 'CALE STADO' ELSE b.nazwa END
         AS "NAZWA_BANDY",
       CASE WHEN GROUPING(k.funkcja) = 1 THEN 'WSZYSTKIE' ELSE k.funkcja END
         AS "FUNKCJA",
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) AS "ZJADA",
       GROUPING(b.nazwa) AS "GR_BANDY", GROUPING(k.funkcja) AS "GR_FUNKCJI"
FROM kocury k
JOIN bandy b ON b.nr_bandy = k.nr_bandy
GROUP BY ROLLUP (b.nazwa, k.funkcja)
ORDER BY GROUPING(b.nazwa), b.nazwa, GROUPING(k.funkcja), k.funkcja;

-- Zadanie 11
-- Dla pustej bandy STRING_AGG zwraca NULL, ktory COALESCE zamienia na BRAK.
SELECT b.nazwa AS "NAZWA",
       COALESCE(string_agg(k.pseudo, ', ' ORDER BY k.pseudo), 'BRAK') AS "SKLAD"
FROM bandy b
LEFT JOIN kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nr_bandy, b.nazwa
ORDER BY b.nazwa;

-- Zadanie 12a: NTILE dzieli 18 kotow na grupy 5, 5, 4, 4 wedlug pozycji.
SELECT NTILE(4) OVER (ORDER BY przydzial_myszy + COALESCE(myszy_extra, 0) DESC, pseudo)
         AS "KWARTYL",
       pseudo AS "PSEUDO", przydzial_myszy + COALESCE(myszy_extra, 0) AS "ZJADA"
FROM kocury
ORDER BY 1, 3 DESC, 2;

-- Zadanie 12b: PERCENT_RANK = (RANK - 1) / (liczba kotow - 1); kwartyl to
-- przedzial [0; 0,25), [0,25; 0,5) itd. Remisy zawsze trafiaja razem.
SELECT LEAST(floor(pr * 4)::int + 1, 4) AS "KWARTYL", pseudo AS "PSEUDO",
       zjada AS "ZJADA", round(pr::numeric, 4) AS "PERCENT_RANK"
FROM (
  SELECT pseudo, przydzial_myszy + COALESCE(myszy_extra, 0) AS zjada,
         PERCENT_RANK() OVER (ORDER BY przydzial_myszy + COALESCE(myszy_extra, 0) DESC)
           AS pr
  FROM kocury
) t
ORDER BY 1, 3 DESC, 2;

-- Zadanie 13
-- FULL JOIN zachowuje wrogow tylko jednej grupy; gatunek z relacji wrogowie.
WITH z_kocurami AS (
  SELECT DISTINCT wk.imie_wroga
  FROM wrogowie_kocurow wk JOIN kocury k ON k.pseudo = wk.pseudo
  WHERE k.plec = 'M'
), z_kotkami AS (
  SELECT DISTINCT wk.imie_wroga
  FROM wrogowie_kocurow wk JOIN kocury k ON k.pseudo = wk.pseudo
  WHERE k.plec = 'D'
)
SELECT w.imie_wroga AS "IMIE_WROGA", w.gatunek AS "GATUNEK",
       CASE WHEN m.imie_wroga IS NOT NULL THEN 'T' END AS "Z_KOCURAMI",
       CASE WHEN d.imie_wroga IS NOT NULL THEN 'T' END AS "Z_KOTKAMI"
FROM z_kocurami m
FULL JOIN z_kotkami d ON d.imie_wroga = m.imie_wroga
JOIN wrogowie w ON w.imie_wroga = COALESCE(m.imie_wroga, d.imie_wroga)
ORDER BY 1;

SELECT wk.imie_wroga AS "IMIE_WROGA"
FROM wrogowie_kocurow wk JOIN kocury k ON k.pseudo = wk.pseudo
WHERE k.plec = 'M'
INTERSECT
SELECT wk.imie_wroga
FROM wrogowie_kocurow wk JOIN kocury k ON k.pseudo = wk.pseudo
WHERE k.plec = 'D'
ORDER BY 1;

-- Zadanie 14
-- Polrocze to okres konkretnego roku (np. 2006/2). TOP-2 uwzglednia remisy:
-- kot jest w czolowce, gdy wiecej zjadaja najwyzej 1 kot z jego polrocza.

-- Zadanie 14a: podzapytanie skorelowane
SELECT to_char(k.w_stadku_od, 'YYYY') ||
         CASE WHEN EXTRACT(MONTH FROM k.w_stadku_od) <= 6 THEN '/1' ELSE '/2' END
         AS "POLROCZE",
       k.pseudo AS "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS "ZJADA"
FROM kocury k
WHERE (SELECT COUNT(*)
       FROM kocury m
       WHERE EXTRACT(YEAR FROM m.w_stadku_od) = EXTRACT(YEAR FROM k.w_stadku_od)
         AND (EXTRACT(MONTH FROM m.w_stadku_od) <= 6)
             = (EXTRACT(MONTH FROM k.w_stadku_od) <= 6)
         AND m.przydzial_myszy + COALESCE(m.myszy_extra, 0)
             > k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) < 2
ORDER BY 1, 3 DESC, 2;

-- Zadanie 14b: CTE i RANK() OVER, ta sama semantyka remisow
WITH koty AS (
  SELECT to_char(w_stadku_od, 'YYYY') ||
           CASE WHEN EXTRACT(MONTH FROM w_stadku_od) <= 6 THEN '/1' ELSE '/2' END
           AS polrocze,
         pseudo, przydzial_myszy + COALESCE(myszy_extra, 0) AS zjada
  FROM kocury
), ranking AS (
  SELECT polrocze, pseudo, zjada,
         RANK() OVER (PARTITION BY polrocze ORDER BY zjada DESC) AS miejsce
  FROM koty
)
SELECT polrocze AS "POLROCZE", miejsce AS "MIEJSCE", pseudo AS "PSEUDO",
       zjada AS "ZJADA"
FROM ranking
WHERE miejsce <= 2
ORDER BY 1, 2, 3;

-- Zadanie 15
-- Suma narasta w obrebie pary (banda, kwartal konkretnego roku). Dla
-- porownania ostatnia kolumna nie jest zerowana na poczatku kwartalu.
SELECT b.nazwa AS "NAZWA", to_char(k.w_stadku_od, 'YYYY"/Q"Q') AS "KWARTAL",
       k.w_stadku_od AS "W_STADKU_OD", k.pseudo AS "PSEUDO",
       k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS "ZJADA",
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) OVER (
         PARTITION BY b.nr_bandy, date_trunc('quarter', k.w_stadku_od)
         ORDER BY k.w_stadku_od, k.pseudo
         ROWS UNBOUNDED PRECEDING) AS "NARASTAJACO",
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) OVER (
         PARTITION BY b.nr_bandy
         ORDER BY k.w_stadku_od, k.pseudo
         ROWS UNBOUNDED PRECEDING) AS "NARASTAJACO W BANDZIE"
FROM kocury k
JOIN bandy b ON b.nr_bandy = k.nr_bandy
ORDER BY 1, 3, 4;

-- Zadanie 16
-- Ramka RANGE z przesunieciem czasowym: biezacy dzien i 364 poprzednie,
-- razem 365 dni. Koty z tego samego dnia naleza do ramki wzajemnie.
SELECT funkcja AS "FUNKCJA", w_stadku_od AS "W_STADKU_OD", pseudo AS "PSEUDO",
       przydzial_myszy + COALESCE(myszy_extra, 0) AS "ZJADA",
       round(AVG(przydzial_myszy + COALESCE(myszy_extra, 0)) OVER okno, 2)
         AS "SREDNIA_365",
       COUNT(*) OVER okno AS "KOTY_W_OKNIE"
FROM kocury
WINDOW okno AS (
  PARTITION BY funkcja
  ORDER BY w_stadku_od
  RANGE BETWEEN INTERVAL '364 days' PRECEDING AND CURRENT ROW)
ORDER BY 1, 2, 3;
