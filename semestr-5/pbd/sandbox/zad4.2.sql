WITH lata (rok) AS (
  SELECT 2009 FROM dual UNION ALL
  SELECT 2010 FROM dual UNION ALL
  SELECT 2011 FROM dual
),
gatunki AS (SELECT DISTINCT gatunek FROM wrogowie),
inc AS
  (
    SELECT g.gatunek AS gatunek,
      COALESCE(stopien_wrogosci, 0) AS stopien_wrogosci,
       l.rok AS rok,
      CASE
        WHEN stopien_wrogosci BETWEEN 1 AND 4 THEN 'Niski'
        WHEN stopien_wrogosci BETWEEN 5 AND 8 THEN 'Sredni'
        WHEN stopien_wrogosci BETWEEN 9 AND 10 THEN 'Wysoki'
      END AS kategoria
    FROM gatunki g
    CROSS JOIN lata l
    LEFT JOIN wrogowie w ON w.gatunek = g.gatunek
    LEFT JOIN wrogowie_kocurow wk ON wk.imie_wroga = w.imie_wroga AND EXTRACT(YEAR FROM data_incydentu) = l.rok
  )

SELECT gatunek,
  rok,
  Niski_liczba,
  Sredni_liczba,
  Wysoki_liczba,
  COALESCE(Niski_srednia, 0) AS Niski_srednia,
  COALESCE(Sredni_srednia, 0) AS Sredni_srednia,
  COALESCE(Wysoki_srednia, 0) AS Wysoki_srednia
FROM inc i
PIVOT (
  COUNT(i.kategoria) as liczba,
  AVG(i.stopien_wrogosci) as srednia
  FOR kategoria IN ('Niski' AS Niski, 'Sredni' AS Sredni, 'Wysoki' AS Wysoki)
)
ORDER BY gatunek, rok;
