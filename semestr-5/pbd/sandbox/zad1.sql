-- SELECT imie, pseudo, funkcja, przydzial_myszy, nazwa AS banda FROM kocury LEFT JOIN bandy ON kocury.nr_bandy = bandy.nr_bandy;
-- SELECT SUM(przydzial_myszy), nazwa AS banda FROM kocury LEFT JOIN bandy ON kocury.nr_bandy = bandy.nr_bandy GROUP BY bandy.nazwa,bandy.nr_bandy;

WITH min2 (pseudo) AS (SELECT pseudo
  FROM wrogowie_kocurow wk
  JOIN wrogowie w
  ON wk.imie_wroga = w.imie_wroga
  GROUP BY wk.pseudo
  HAVING COUNT(DISTINCT gatunek) >= 2)

SELECT k.pseudo, k.funkcja, wk.imie_wroga, w.stopien_wrogosci,
       wk.data_incydentu,
       wk.data_incydentu - k.w_stadku_od AS dni_stazu
FROM kocury k
JOIN wrogowie_kocurow wk ON wk.pseudo = k.pseudo
JOIN wrogowie w          ON w.imie_wroga = wk.imie_wroga
JOIN min2                ON k.pseudo = min2.pseudo
WHERE wk.data_incydentu = (SELECT MIN(wk3.data_incydentu)
                           FROM wrogowie_kocurow wk3
                           WHERE wk3.pseudo = k.pseudo)
ORDER BY k.pseudo;
