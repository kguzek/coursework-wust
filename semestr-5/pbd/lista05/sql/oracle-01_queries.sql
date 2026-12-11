-- Lista 5 - Oracle, zadania 5-13
-- &pseudo i &&n sa podstawiane przez SQL*Plus / SQL Developer; jesli nie
-- zdefiniowano ich wczesniej (DEFINE), klient pyta o wartosc.

-- Zadanie 5
-- Statystyki dotycza przydzialu podstawowego, jak w przykladzie.
-- Na koncie kursowym (bez CREATE VIEW) wynik daje samo zapytanie z definicji.
CREATE OR REPLACE VIEW v_statystyki_band
  (nazwa_bandy, sre_spoz, max_spoz, min_spoz, koty, koty_z_dod) AS
SELECT b.nazwa, ROUND(AVG(k.przydzial_myszy), 2), MAX(k.przydzial_myszy),
       MIN(k.przydzial_myszy), COUNT(*), COUNT(k.myszy_extra)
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
WHERE k.pseudo = UPPER('&pseudo');

-- Zadanie 6
-- Miejsce = liczba roznych wartosci spozycia >= spozyciu kota, wiec koty
-- o rownym spozyciu dziela miejsce. &&n pyta o wartosc tylko raz.

-- Zadanie 6a: podzapytanie skorelowane
SELECT k.pseudo AS "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS "ZJADA"
FROM kocury k
WHERE (SELECT COUNT(DISTINCT m.przydzial_myszy + COALESCE(m.myszy_extra, 0))
       FROM kocury m
       WHERE m.przydzial_myszy + COALESCE(m.myszy_extra, 0)
             >= k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) <= &&n
ORDER BY 2 DESC, 1;

-- Zadanie 6b: ROWNUM
-- ROWNUM jest nadawany przed ORDER BY, dlatego sortowanie jest w podzapytaniu.
SELECT k.pseudo AS "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS "ZJADA"
FROM kocury k
WHERE k.przydzial_myszy + COALESCE(k.myszy_extra, 0) IN (
  SELECT zjada
  FROM (SELECT DISTINCT przydzial_myszy + COALESCE(myszy_extra, 0) AS zjada
        FROM kocury
        ORDER BY zjada DESC)
  WHERE ROWNUM <= &&n)
ORDER BY 2 DESC, 1;

-- Zadanie 6c: zlaczenie Kocury z Kocury
SELECT k.pseudo AS "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS "ZJADA"
FROM kocury k
JOIN kocury m ON m.przydzial_myszy + COALESCE(m.myszy_extra, 0)
                 >= k.przydzial_myszy + COALESCE(k.myszy_extra, 0)
GROUP BY k.pseudo, k.przydzial_myszy, k.myszy_extra
HAVING COUNT(DISTINCT m.przydzial_myszy + COALESCE(m.myszy_extra, 0)) <= &&n
ORDER BY 2 DESC, 1;

-- Zadanie 6d: funkcja analityczna
SELECT pseudo AS "PSEUDO", zjada AS "ZJADA"
FROM (
  SELECT pseudo, przydzial_myszy + COALESCE(myszy_extra, 0) AS zjada,
         DENSE_RANK() OVER (ORDER BY przydzial_myszy + COALESCE(myszy_extra, 0) DESC)
           AS miejsce
  FROM kocury
)
WHERE miejsce <= &&n
ORDER BY 2 DESC, 1;

-- Zadanie 7
-- PIVOT grupuje po pozostalej kolumnie (nazwa). LEFT JOIN zachowuje ROCKERSOW,
-- a lista funkcji w IN musi byc stala, takze HONOROWA bez kotow.
CREATE OR REPLACE VIEW v_bandy_funkcje AS
SELECT *
FROM (
  SELECT b.nazwa, k.funkcja, k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS zjada
  FROM bandy b
  LEFT JOIN kocury k ON k.nr_bandy = b.nr_bandy
)
PIVOT (
  SUM(zjada) FOR funkcja IN (
    'SZEFUNIO' AS szefunio, 'BANDZIOR' AS bandzior, 'LOWCZY' AS lowczy,
    'LAPACZ' AS lapacz, 'KOT' AS kot, 'MILUSIA' AS milusia,
    'DZIELCZY' AS dzielczy, 'HONOROWA' AS honorowa
  )
);

SELECT * FROM v_bandy_funkcje ORDER BY nazwa;

-- Zadanie 8
-- UNPIVOT domyslnie pomija komorki NULL (EXCLUDE NULLS): 14 wierszy.
SELECT nazwa AS "NAZWA", funkcja AS "FUNKCJA", zjada AS "ZJADA"
FROM v_bandy_funkcje
UNPIVOT (
  zjada FOR funkcja IN (
    szefunio AS 'SZEFUNIO', bandzior AS 'BANDZIOR', lowczy AS 'LOWCZY',
    lapacz AS 'LAPACZ', kot AS 'KOT', milusia AS 'MILUSIA',
    dzielczy AS 'DZIELCZY', honorowa AS 'HONOROWA'
  )
)
ORDER BY 1, 2;

-- INCLUDE NULLS zachowuje kazda komorke: 5 band x 8 funkcji = 40 wierszy.
SELECT nazwa AS "NAZWA", funkcja AS "FUNKCJA", zjada AS "ZJADA"
FROM v_bandy_funkcje
UNPIVOT INCLUDE NULLS (
  zjada FOR funkcja IN (
    szefunio AS 'SZEFUNIO', bandzior AS 'BANDZIOR', lowczy AS 'LOWCZY',
    lapacz AS 'LAPACZ', kot AS 'KOT', milusia AS 'MILUSIA',
    dzielczy AS 'DZIELCZY', honorowa AS 'HONOROWA'
  )
)
ORDER BY 1, 2;

-- Zadanie 9
-- v_szefostwo czyta jedna tabele bez agregacji i zachowuje klucz pseudo,
-- wiec kazdy wiersz widoku odpowiada jednemu kotu i DML trafia do kocury.
-- v_bandy_funkcje zawiera PIVOT, czyli grupowanie z SUM: wiersz widoku to
-- suma wielu kotow, wiec Oracle odrzuca na nim DML: UPDATE kolumny
-- wyliczanej konczy sie ORA-01733, a DELETE - ORA-01752.
CREATE OR REPLACE VIEW v_szefostwo AS
SELECT pseudo, imie, plec, funkcja, szef, w_stadku_od,
       przydzial_myszy, myszy_extra, nr_bandy
FROM kocury
WHERE nr_bandy = 1
WITH CHECK OPTION CONSTRAINT v_szefostwo_banda;

SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od
FROM v_szefostwo ORDER BY pseudo;

-- Transakcja zaczyna sie od SET TRANSACTION, zamiast niejawnie od DML.
SET TRANSACTION NAME 'zadanie9';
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

-- WITH CHECK OPTION odrzuca przeniesienie kota do innej bandy (ORA-01402).
-- Oracle wycofuje tylko bledne polecenie: po obsluzeniu bledu transakcja
-- trwa dalej i zachowuje wczesniejsza zmiane przydzialu TYGRYSA.
SET SERVEROUTPUT ON
SET TRANSACTION NAME 'zadanie9_check';
UPDATE v_szefostwo SET przydzial_myszy = 120 WHERE pseudo = 'TYGRYS';
DECLARE
  naruszenie_check_option EXCEPTION;
  PRAGMA EXCEPTION_INIT(naruszenie_check_option, -1402);
BEGIN
  UPDATE v_szefostwo SET nr_bandy = 2 WHERE pseudo = 'BOLEK';
  DBMS_OUTPUT.PUT_LINE('Zmiana bandy zostala przyjeta');
EXCEPTION
  WHEN naruszenie_check_option THEN
    DBMS_OUTPUT.PUT_LINE('Odrzucono: ' || SQLERRM);
END;
/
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
-- Dla pustej bandy LISTAGG zwraca NULL, ktory COALESCE zamienia na BRAK.
SELECT b.nazwa AS "NAZWA",
       COALESCE(LISTAGG(k.pseudo, ', ') WITHIN GROUP (ORDER BY k.pseudo), 'BRAK')
         AS "SKLAD"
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
SELECT LEAST(FLOOR(pr * 4) + 1, 4) AS "KWARTYL", pseudo AS "PSEUDO",
       zjada AS "ZJADA", ROUND(pr, 4) AS "PERCENT_RANK"
FROM (
  SELECT pseudo, przydzial_myszy + COALESCE(myszy_extra, 0) AS zjada,
         PERCENT_RANK() OVER (ORDER BY przydzial_myszy + COALESCE(myszy_extra, 0) DESC)
           AS pr
  FROM kocury
)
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
