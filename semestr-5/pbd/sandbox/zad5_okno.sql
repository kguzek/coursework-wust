-- Zadanie 5: podgląd CTE z flagami (do nauki)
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
SELECT data_incydentu, nr_bandy, pseudo, imie_wroga, poziom, srednia_10, ponad_srednia, ponizej_sredniej
FROM flagi
ORDER BY data_incydentu, pseudo, imie_wroga;
