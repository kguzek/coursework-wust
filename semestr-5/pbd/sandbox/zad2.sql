SELECT CONNECT_BY_ROOT k.pseudo  AS przelozony,
       k.pseudo                  AS podwladny,
       LEVEL - 1                 AS odleglosc,
       CONNECT_BY_ROOT b.nazwa   AS banda_przelozonego,
       b.nazwa                   AS banda_podwladnego
FROM kocury k
JOIN bandy b ON b.nr_bandy = k.nr_bandy
WHERE LEVEL > 1
  AND k.nr_bandy <> CONNECT_BY_ROOT k.nr_bandy
CONNECT BY PRIOR k.pseudo = k.szef      -- schodzimy w dół: dziecko ma szef = pseudo rodzica
ORDER BY odleglosc DESC, podwladny;
