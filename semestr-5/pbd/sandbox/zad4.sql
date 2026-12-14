-- Zadanie 4: gatunki x lata, pivot kategorii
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
