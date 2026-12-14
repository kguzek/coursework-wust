WITH inc AS (
  SELECT
    b.nazwa AS nazwa_bandy,
    w.stopien_wrogosci,
    w.gatunek, 
    EXTRACT(YEAR FROM wk.data_incydentu) AS rok,
    EXTRACT(MONTH FROM wk.data_incydentu) AS miesiac,
    CASE
      WHEN w.stopien_wrogosci > COALESCE(
        AVG(stopien_wrogosci) OVER (
          ORDER BY data_incydentu
          ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING
        ),
        0
      ) THEN 1 ELSE 0
    END AS flaga
    FROM wrogowie_kocurow wk
    LEFT JOIN wrogowie w
    ON w.imie_wroga = wk.imie_wroga
    LEFT JOIN kocury k
    ON k.pseudo = wk.pseudo
    LEFT JOIN bandy b
    ON b.nr_bandy = k.nr_bandy
  ),
  cte AS (
    SELECT nazwa_bandy, rok, miesiac,
      COUNT(*) AS miesieczna_ilosc_incydentow,
      COUNT(CASE WHEN flaga = 1 THEN 1 END) AS liczba_szukanych_incydentow
    FROM inc
    GROUP BY nazwa_bandy, rok, miesiac
    ORDER BY nazwa_bandy, rok, miesiac
  )

SELECT nazwa_bandy,
  rok,
  miesiac,
  100 * liczba_szukanych_incydentow / miesieczna_ilosc_incydentow AS procent
FROM cte;
-- SELECT rok,
--   COALESCE(CZARNI_RYCERZE_szukane, 0) AS liczba_CZARNI_RYCERZE,
--   COALESCE(BIALI_LOWCY_szukane, 0) AS liczba_BIALI_LOWCY,
--   COALESCE(LACIACI_MYSLIWI_szukane, 0) as liczba_LACIACI_MYSLIWI
-- FROM cte
-- PIVOT (
--   SUM(roczna_liczba_incydentow) AS rocznie,
--   SUM(liczba_szukanych_incydentow) AS szukane
--   FOR nazwa_bandy IN
--   (
--     'CZARNI RYCERZE' AS CZARNI_RYCERZE,
--     'BIALI LOWCY' AS BIALI_LOWCY,
--     'LACIACI MYSLIWI' AS LACIACI_MYSLIWI
--   )
-- );
