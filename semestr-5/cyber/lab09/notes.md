# Cyberbezpieczeństwo laboratorium

Konrad Guzek, grupa 8 · 2026-12-19

## 1. Środowisko

| Maszyna    | Rola                 | Adres lokalny            | Adres VPN    |
| ---------- | -------------------- | ------------------------ | ------------ |
| Kali Linux | serwer OpenVPN i TLS | `192.168.64.4`, `eth0`   | `10.88.88.1` |
| Ubuntu A   | odbiorca             | `192.168.64.5`, `enp0s1` | `10.88.88.2` |
| Ubuntu B   | nadawca              | `192.168.64.6`, `enp0s1` | `10.88.88.3` |

OpenVPN działał po UDP na porcie 1194, z interfejsem `tun0` i komunikacją między klientami przez serwer. Każdy klient miał osobny certyfikat i klucz. Po zestawieniu połączeń sprawdzono adresy, łączność oraz wynegocjowany szyfr w logach.

## 2. TLS — zadanie 1

### Porównanie wersji (1.4–1.9)

| Pytanie                         | Odpowiedź                                                                                                                                                                         |
| ------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1.4. TLS a SSL**              | TLS jest następcą SSL; wersje SSL są wycofane. To nie ten sam protokół.                                                                                                           |
| **1.5. Handshake**              | Uzgodnienie wersji, algorytmów i kluczy sesji oraz uwierzytelnienie serwera, a opcjonalnie także klienta.                                                                         |
| **1.6. Ochrona i zastosowania** | Poufność, integralność i uwierzytelnienie przy poprawnej weryfikacji certyfikatu. Przykłady: HTTPS oraz poczta IMAPS.                                                             |
| **1.7. Popularne wersje**       | TLS 1.3 i TLS 1.2. Starsze wersje są wycofane.                                                                                                                                    |
| **1.8. Bezpieczeństwo**         | TLS 1.3: tylko AEAD, mniej historycznych opcji i szyfrowana większa część uzgadniania. TLS 1.2 z ECDHE i AES-GCM też może być bezpieczny, ale wymaga staranniejszej konfiguracji. |
| **1.9. Wydajność**              | TLS 1.3 zwykle szybciej zestawia połączenie: pełny handshake to 1 RTT wobec 2 RTT w TLS 1.2. Nie przesądza to o szybkości transferu danych.                                       |

Zaletą TLS 1.2 jest zgodność ze starszymi systemami, a wadą większa liczba historycznych ustawień i dłuższe uzgadnianie. TLS 1.3 upraszcza konfigurację i skraca handshake, ale wymaga nowszych klientów i serwerów.

### Analiza przechwyconego ruchu (1.10–1.12)

Z Ubuntu A zestawiono dwa połączenia do serwera TLS na Kali (`192.168.64.4:8443`), osobno dla TLS 1.2 i 1.3. W obu przypadkach weryfikacja certyfikatu i nazwy serwera zakończyła się wynikiem `OK`. Ruch przechwycono na `eth0`.

**1.10. Przechwycone wersje i szyfry:**

| Wersja  | Pakiet `Server Hello` | Wybrany zestaw szyfrujący                 |
| ------- | --------------------: | ----------------------------------------- |
| TLS 1.2 |                     6 | `TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384` |
| TLS 1.3 |                    26 | `TLS_AES_256_GCM_SHA384`                  |

Do analizy użyto filtra `tls`, a do odpowiedzi serwera — `tls.handshake.type == 2`. Filtr `tls.record.version == 0x0303` nie rozróżnia obu wersji: TLS 1.3 także używa tej wartości w nagłówku rekordu. Wersję 1.3 potwierdza rozszerzenie `supported_versions`.

<img src="screenshots/tls-details.png" style="width: 640px;" alt="Fragment Server Hello: szyfr AES-256-GCM i supported_versions wskazujące TLS 1.3.">

**1.11. Wiadomości uzgadniania.** W TLS 1.2 klient wysłał `Client Hello`, a serwer odpowiedział `Server Hello`, `Certificate`, `Server Key Exchange` i `Server Hello Done`. Następnie klient wysłał `Client Key Exchange`, obie strony przesłały `Change Cipher Spec` i zaszyfrowane `Finished`, a serwer dodatkowo `New Session Ticket`. Potem przesłano dane aplikacji. `Change Cipher Spec` jest osobnym typem rekordu, nie wiadomością handshake.

W TLS 1.3 jawne są `Client Hello` i `Server Hello`. Dalsze wiadomości, m.in. `EncryptedExtensions`, `Certificate`, `CertificateVerify` i `Finished`, są szyfrowane. Bez kluczy sesji Wireshark pokazuje te rekordy jako `Application Data`.

**1.12. Od czego zależy wersja?** Od wspólnych możliwości i konfiguracji klienta oraz serwera. W tych próbach wersję ograniczono odpowiednio do TLS 1.2 i 1.3.

## 3. Wiadomości przez VPN — zadania 2 i 3

Z Ubuntu B przesłano netcatem trzy linie tekstu na adres VPN Ubuntu A, port 7777. Odbiorca dostał 92 bajty. Równocześnie przechwytywano ruch na `tun0` oraz `enp0s1` Ubuntu A.

**Na `tun0`** widać wewnętrzne połączenie TCP `10.88.88.3:52408 → 10.88.88.2:7777`. Pakiet 4 zawiera wszystkie trzy linie, czytelne w panelu danych i w `Follow TCP Stream`.

![Fragment pakietu na tun0: adresy VPN, port 7777 i jawny tekst wiadomości.](screenshots/netcat-tun-details.png)

**Na `enp0s1`** widać zamiast tego UDP i pakiety OpenVPN `P_DATA_V2` między Kali a Ubuntu A. Treść wiadomości jest zaszyfrowana.

![Fragment pakietu na enp0s1: adresy lokalne, UDP i dane OpenVPN zamiast jawnej wiadomości.](screenshots/netcat-interface-details.png)

### Wnioski (3.5–3.7)

| Cecha                    | `tun0`                                           | `enp0s1`                                               |
| ------------------------ | ------------------------------------------------ | ------------------------------------------------------ |
| **3.5. Czytelność**      | Tak, po odszyfrowaniu przy odbiorze.             | Nie, zaszyfrowane dane OpenVPN.                        |
| **3.6. Charakter ruchu** | TCP między klientami VPN.                        | UDP między klientem A a serwerem.                      |
| **3.7. Informacje**      | Adresy VPN, porty TCP, flagi, sekwencje i treść. | Adresy lokalne, porty UDP, rozmiary, czasy i kierunki. |

Jawna treść na `tun0` nie oznacza braku szyfrowania w sieci. To widok pakietu na końcu tunelu. Na zwykłej karcie Ubuntu A widać adres Kali, ponieważ serwer pośredniczy w komunikacji obu klientów.

## 4. Transfer pliku — zadanie 4

Przesłano netcatem z Ubuntu B do A plik `ubuntu.iso` o rozmiarze **922 746 880 B (880 MiB)**, osobno dla każdego zestawu. Był to obraz Ubuntu Server 16.04.7. Kompresja była wyłączona, a przed pomiarem tunel był już zestawiony. Wynegocjowane szyfry sprawdzono w logach.

Czas mierzono na nadawcy od uruchomienia do zakończenia netcata, po jednym przebiegu na ustawienie. Wszystkie transfery zakończyły się poprawnie; rozmiary i SHA-256 odebranych plików zgadzały się ze źródłem.

| Ustawienie | Szyfr       | `auth` | Czas [s] | Prędkość [MiB/s] |
| ---------: | ----------- | ------ | -------: | ---------------: |
|          1 | AES-256-GCM | SHA512 |   16,093 |            54,68 |
|          2 | AES-128-CBC | SHA1   |   19,830 |            44,38 |
|          3 | DES-EDE-CBC | MD5    |  108,316 |             8,12 |
|          4 | DES-CBC     | MD5    |   57,795 |            15,23 |

Na `enp0s1` przechwycono dla każdego wariantu próbkę 300 pakietów, do 256 B na pakiet. Widać ruch UDP do serwera VPN, bez jawnej treści pliku. Wyniki są w `texts/settings-summary.tsv`, a przechwycenia w `captures/transfer-setting<N>.pcap`.

### Wnioski (4.4–4.6)

**4.4. Różnice czasów.** Najkrócej trwał transfer z AES-256-GCM, najdłużej z DES-EDE-CBC. Na czas wpływają koszt szyfrowania i uwierzytelniania, akceleracja sprzętowa, obciążenie CPU, dyski oraz wirtualna sieć trzech maszyn. Jeden przebieg na wariant nie pozwala określić rozrzutu wyników.

**4.5. Właściwości zestawów.** AES-GCM zapewnia poufność i integralność w jednym mechanizmie AEAD. W tym trybie wpis `auth SHA512` nie dodaje osobnego HMAC do kanału danych. CBC wymaga osobnego HMAC z podaną funkcją skrótu. AES-128-CBC/SHA1 jest starszą konstrukcją niż AEAD, natomiast DES i dwukluczowy 3DES (`DES-EDE-CBC`) to rozwiązania przestarzałe. Zestawów z MD5 nie należy wybierać do nowych wdrożeń.

**4.6. Najlepszy i najgorszy zestaw.** Z podanych ustawień najlepszym wyborem jest **AES-256-GCM**, a najgorszym **DES-CBC/MD5**. W tej próbie AES-GCM był również najszybszy, ale sam czas transferu nie określa bezpieczeństwa zestawu.
