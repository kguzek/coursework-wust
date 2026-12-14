WITH inc AS (
  SELECT
    b.nazwa AS nazwa_bandy,
    w.stopien_wrogosci,
    w.gatunek, 
    EXTRACT(YEAR FROM wk.data_incydentu) AS rok,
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
  )
SELECT nazwa_bandy, rok,
  COUNT(*) AS roczna_liczba_incydentow,
  COUNT(CASE WHEN flaga = 1 THEN 1 END) AS liczba_szukanych_incydentow
FROM inc
GROUP BY nazwa_bandy, rok
ORDER BY nazwa_bandy, rok;
