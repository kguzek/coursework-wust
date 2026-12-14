-- Zadanie 5A: roczne liczby dla band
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
SELECT b.nazwa AS nazwa_bandy, f.rok,
       COUNT(*) AS roczna_liczba_incydentow,
       COUNT(CASE WHEN f.ponizej_sredniej = 1 THEN 1 END) AS liczba_szukanych_incydentow
FROM flagi f
JOIN bandy b ON b.nr_bandy = f.nr_bandy
GROUP BY b.nr_bandy, b.nazwa, f.rok
ORDER BY b.nazwa, f.rok;
