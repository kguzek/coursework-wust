-- Zadanie 6: LAG + RANK + puste bandy
WITH przyjecia AS (
    SELECT k.*,
           LAG(k.pseudo) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS poprzednie_pseudo,
           LAG(k.imie) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS poprzednie_imie,
           LAG(k.w_stadku_od) OVER (
               PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od, k.pseudo
           ) AS poprzednia_data,
           RANK() OVER (
               PARTITION BY k.nr_bandy
               ORDER BY k.przydzial_myszy + COALESCE(k.myszy_extra, 0) DESC
           ) - 1 AS liczba_lepszych
    FROM kocury k
)
SELECT b.nazwa AS nazwa_bandy,
       CASE WHEN p.pseudo IS NULL THEN 'Banda Pusta'
            ELSE p.imie END AS imie_kota,
       p.w_stadku_od,
       CASE WHEN p.pseudo IS NULL THEN NULL
            WHEN p.poprzednie_pseudo IS NULL THEN 'Założyciel'
            ELSE p.poprzednie_imie END AS poprzednik,
       p.w_stadku_od - p.poprzednia_data AS dni_spokoju,
       p.liczba_lepszych AS liczba_lepszych_kotow_w_bandzie
FROM bandy b
LEFT JOIN przyjecia p ON p.nr_bandy = b.nr_bandy
ORDER BY b.nr_bandy, p.w_stadku_od, p.pseudo;
