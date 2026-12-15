WITH 
  kocury_myszy AS (
    SELECT *, 
      k.przydzial_myszy + COALESCE(k.myszy_extra, 0) AS myszy
    FROM kocury k
  ),
  nastepcy AS (
    SELECT k.imie,
      k.w_stadku_od,
      k.nr_bandy,
      k.myszy,
      LAG(pseudo) OVER(PARTITION BY nr_bandy ORDER BY w_stadku_od ASC) AS poprzednik
    FROM kocury_myszy k
  )
SELECT
  b.nazwa AS "nazwa_bandy",
  k.imie AS "imie_kota",
  k.w_stadku_od AS "w_stadku_od",
  CASE WHEN k.imie IS NULL THEN 'Banda Pusta' ELSE COALESCE(p.imie, 'Założyciel') END AS "poprzednik",
  k.w_stadku_od - p.w_stadku_od AS "dni_spokoju",
  RANK() OVER(PARTITION BY k.nr_bandy ORDER BY k.myszy DESC) - 1 AS "liczba_lepszych_kotów_w_bandzie"
FROM bandy b
LEFT JOIN nastepcy k
ON k.nr_bandy = b.nr_bandy
LEFT JOIN kocury_myszy p
ON k.poprzednik = p.pseudo
;
