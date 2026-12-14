-- Zadanie 5B: trzy bandy w kolumnach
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
