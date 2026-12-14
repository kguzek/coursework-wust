# Sandbox – testowanie SQL na Oracle

Używa kontenera `pbd-oracle` z `lista01` (Oracle Free 23, użytkownik aplikacyjny, schemat kotów z listy 1).

```sh
(cd ../lista01 && docker compose up -d oracle)   # jeśli nie działa; pierwszy start ~1–2 min
./ora zad4.sql                                   # uruchom plik
echo "SELECT * FROM bandy;" | ./ora -            # jednorazowe zapytanie
./ora                                            # interaktywny sqlplus
```

`_settings.sql` jest doklejany przed każdym plikiem (format dat, szerokość kolumn).
Pliki `zad*.sql` to zadania 4–6 z `../notes/przyklady-zadan.md`; `zad5_okno.sql` pokazuje
CTE z oknem przed agregacją.

Reset danych: `(cd ../lista01 && docker compose down -v && docker compose up -d oracle)`.
