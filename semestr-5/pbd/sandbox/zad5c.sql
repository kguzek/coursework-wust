-- Zadanie 5C: procent miesięczny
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
SELECT b.nazwa AS nazwa_bandy, f.rok, f.miesiac,
       COUNT(*) AS liczba_incydentow,
       COUNT(CASE WHEN f.ponad_srednia = 1 THEN 1 END) AS liczba_ponad_srednia,
       ROUND(
           100.0 * COUNT(CASE WHEN f.ponad_srednia = 1 THEN 1 END)
                 / NULLIF(COUNT(*), 0),
           2
       ) AS procent_ponad_srednia
FROM flagi f
JOIN bandy b ON b.nr_bandy = f.nr_bandy
GROUP BY b.nr_bandy, b.nazwa, f.rok, f.miesiac
ORDER BY b.nazwa, f.rok, f.miesiac;
