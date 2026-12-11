# Lista projektowa nr 5

Zapytania korzystają ze schematu i danych z pierwszej listy.
[Skrypt PostgreSQL](sql/postgres-01_queries.sql) obejmuje zadania 1–16,
a [skrypt Oracle](sql/oracle-01_queries.sql) wymagane w obu systemach
zadania 5–13. Pseudonim w zadaniu 5 i `n` w zadaniu 6 są podawane
interaktywnie: w Oracle przez `&pseudo` i `&&n` (o `n` klient pyta raz,
choć używają go cztery warianty), w psql przez `\prompt`, chyba że wartość
podano parametrem `-v`. Widoki w Oracle tworzy `CREATE OR REPLACE VIEW`;
na koncie bez tego uprawnienia wynik daje samo zapytanie z definicji.
W PostgreSQL użyto `CREATE TEMP VIEW`, który znika z końcem sesji.

W zadaniu 1 drugie CTE potrzebuje `DISTINCT`, bo `LASKA` ma dwa incydenty
z groźnymi wrogami. W zadaniach 2 i 3 rekurencja przechodzi przez wszystkie
koty, a płeć i dodatek są filtrowane dopiero po zbudowaniu drzewa: `ZERO`
podlega `ZOMBI` przez kotkę `KURKA`, stąd poziom 3. Kolejność drzewa zapewnia
`SEARCH DEPTH FIRST BY pseudo`, odpowiednik `ORDER SIBLINGS BY` z Oracle.
Zadania 4 i 5 liczą przydział podstawowy, jak w przykładach; z dodatkiem
w zadaniu 4 pojawiłaby się `MALA`. W zadaniu 6 miejsce to liczba różnych
wartości spożycia nie mniejszych od spożycia kota, czyli semantyka
`DENSE_RANK()`. Dla `n = 6` wynik ma 7 kotów, bo `RAFA` i `SZYBKA` dzielą
szóste miejsce (po 65). `ROWNUM` jest nadawany przed `ORDER BY`, więc
sortowanie trafia do podzapytania; PostgreSQL nie ma `ROWNUM`, a jego rolę
pełni `LIMIT`. Widok z zadania 7 w Oracle buduje `PIVOT`, a w PostgreSQL
`SUM(...) FILTER (WHERE ...)`. `LEFT JOIN` zachowuje pustą bandę `ROCKERSI`,
a kolumna `HONOROWA` pozostaje pusta.

W zadaniu 8 wariant pomijający `NULL` (`UNPIVOT` domyślnie, w PostgreSQL
`LATERAL (VALUES ...)` z `IS NOT NULL`) daje 14 wierszy, czyli istniejące
pary banda–funkcja. `INCLUDE NULLS` lub `LATERAL` bez warunku zachowuje
każdą komórkę widoku: 5 × 8 = 40 wierszy. Dodatkowe 26 wierszy to 8 pustych
komórek `ROCKERSI` oraz 18 funkcji nieobsadzonych w pozostałych bandach.
`NULL` oznacza tu brak kota, a nie zerowe spożycie, dlatego nie zamieniono
go na 0.

Widok `v_szefostwo` z zadania 9 jest modyfikowalny: czyta jedną tabelę bez
grupowania, a każdy jego wiersz odpowiada jednemu kotu. `v_bandy_funkcje`
zawiera agregację, więc wiersz widoku jest sumą wielu kotów i zmiany nie da
się przenieść na tabelę: Oracle zgłasza `ORA-01733` dla `UPDATE` i `ORA-01752`
dla `DELETE`, a PostgreSQL odrzuca widoki z `GROUP BY`. W transakcji
(`SET TRANSACTION` w Oracle, `BEGIN` w PostgreSQL) po trzech operacjach
widok zawiera `BOLEK`, `FELUS`, `MALA` i `TYGRYS` z przydziałem 120,
zgodnie z przykładem. Po `ROLLBACK` w obu systemach wrócił do stanu
wyjściowego z `LOLA` i przydziałem 103. Próbę przeniesienia `BOLEK` do bandy 2
`WITH CHECK OPTION` odrzuca w obu systemach (`ORA-01402`, „new row violates
check option”). Oracle wycofuje jednak tylko błędne polecenie: po obsłużeniu
wyjątku w bloku PL/SQL transakcja trwa i nadal widać przydział 120 `TYGRYSA`.
PostgreSQL przerywa całą transakcję: następny `SELECT` kończy się błędem
„current transaction is aborted”, a zakończyć ją można tylko przez `ROLLBACK`.
Kontynuację umożliwiłby tam dopiero `SAVEPOINT` przed ryzykownym poleceniem.

Zadanie 10 używa `ROLLUP (nazwa, funkcja)`; `GROUPING()` odróżnia wiersz
podsumowania od `NULL` w danych i porządkuje sumy za szczegółami. Etykieta
`CALE STADO` nie ma polskich znaków, jak pozostałe dane. W zadaniu 11
`LISTAGG` / `string_agg` zwraca dla pustej bandy `NULL`, zamieniany na `BRAK`.
W zadaniu 12 `NTILE(4)` dzieli 18 kotów według pozycji na grupy 5, 5, 4, 4
i może rozdzielić remis; dodatkowy klucz `pseudo` czyni podział
deterministycznym. `PERCENT_RANK()` wyznacza kwartyl z rangi względnej,
więc remisy zawsze trafiają razem. Grupy mają wtedy 5, 4, 5 i 4 koty, bo
`RURA` (0,5294) przechodzi do trzeciego kwartyla. W zadaniu 13 `FULL JOIN`
zachowuje wrogów tylko jednej grupy, a wspólnych wyznacza `INTERSECT`.

Część 3 rozwiązano w PostgreSQL. Półrocze i kwartał oznaczają okres
konkretnego roku (np. `2006/2`, `2006/Q3`). W zadaniu 14 obie wersje
uwzględniają remisy: kot jest w czołówce, gdy więcej zjada najwyżej jeden
kot z jego półrocza, co odpowiada `RANK() <= 2`. Dlatego w `2006/2` drugie
miejsce dzielą `RAFA` i `SZYBKA`, a w `2008/2` `DAMA` i `MAN`. W zadaniu 15
suma narasta w parze (banda, kwartał). Przy tych danych tylko w `CZARNI RYCERZE`
w `2006/Q3` jest dwóch kotów (65, potem 158), więc dodatkowa kolumna pokazuje
sumę bez zerowania na początku kwartału. Zadanie 16 używa ramki
`RANGE BETWEEN INTERVAL '364 days' PRECEDING AND CURRENT ROW`: bieżący dzień
i 364 poprzednie, razem 365 dni. Na przykład dla `UCHO` średnia obejmuje
także `ZERO` (41,50). W SQL Server, bez takiej ramki, potrzebne byłoby
podzapytanie skorelowane po zakresie dat.

Oba skrypty uruchomiono w Oracle Database Free 23.26.4 i PostgreSQL 18.7.
Wyniki zgadzają się z przykładami z dokładnością do kolejności wierszy
([Oracle](results/oracle.txt), [PostgreSQL](results/postgres.txt)); zapis
Oracle powstaje skryptem [`oracle-02_results.sql`](sql/oracle-02_results.sql)
dla `PLACEK` i `n = 6`. Lista pokazuje, że widoki, operatory grupowania
i funkcje analityczne mają w obu systemach podobną semantykę. Różnią się zapis
(`PIVOT`/`UNPIVOT` wobec `FILTER` i `LATERAL`, `ROWNUM` wobec `LIMIT`)
oraz obsługa błędu w transakcji.
