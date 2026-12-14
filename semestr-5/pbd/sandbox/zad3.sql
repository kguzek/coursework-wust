SELECT k.pseudo pseudo, k.przydzial_myszy + COALESCE(k.myszy_extra, 0) "przydział"
FROM kocury k
WHERE k.przydzial_myszy + COALESCE(k.myszy_extra, 0) > 
    (SELECT AVG(przydzial_myszy + COALESCE(myszy_extra, 0))
    FROM kocury k2
    WHERE k.funkcja = k2.funkcja
    AND k.nr_bandy <> k2.nr_bandy)
;
