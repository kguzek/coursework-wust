# Cyberbezpieczeństwo laboratorium

2026-12-14

Konrad Guzek grupa 8

## 1. Podpis cyfrowy w OpenSSL i OpenPGP

Ćwiczenie wykonano na dwóch maszynach w jednej sieci:

| Maszyna    | Adres IP       | Rola                                                                       | Oprogramowanie             |
| ---------- | -------------- | -------------------------------------------------------------------------- | -------------------------- |
| Ubuntu     | `192.168.64.5` | właściciel kluczy: generuje klucze, podpisuje dokument, odszyfrowuje pliki | OpenSSL 3.5.5, GnuPG 2.4.8 |
| Kali Linux | `192.168.64.4` | odbiorca: importuje klucze publiczne, weryfikuje podpisy, szyfruje pliki   | OpenSSL 3.6.5, GnuPG 2.4.9 |

Pliki przesyłano przez `nc` tak jak w instrukcji: odbiorca nasłuchuje `nc -l -p 7777 > plik`, a nadawca wysyła `cat ./plik | nc <IP> 7777`. Po każdym przesłaniu sumy SHA-256 plików na obu maszynach były identyczne.

### 1.1 Generowanie kluczy

**OpenSSL (RSA 2048):**

```text
$ openssl genrsa -out private_key.pem 2048
$ openssl rsa -in private_key.pem -outform PEM -pubout -out public_key.pem
writing RSA key
$ ls -l private_key.pem public_key.pem
-rw------- 1 konrad konrad 1704 Dec 14 16:36 private_key.pem
-rw-r--r-- 1 konrad konrad  451 Dec 14 16:36 public_key.pem
```

Klucz prywatny zaczyna się od `-----BEGIN PRIVATE KEY-----` (PKCS#8) i jest czytelny tylko dla właściciela. Klucz publiczny to struktura `SubjectPublicKeyInfo` zakodowana w PEM:

```text
-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA4x+bxK5P9rRKLq9wWP6g
Ikitrjo1H23O+RQQAk+9abg5K5bf8cR5vchb+ia5GM8fKyQxhD6NJayYwkQ8tYXz
GBuQ2LFWsOc9Y5o/mqALjpehrBTOn/d2oz7edvPWp91tZmKvOEqWMcZhZYisfaSz
h//EXnW9XH2YW3kdULATZUefr1IK1/jIhQXzJiSPP4PF7FQUD1h1riQeph9OgwCM
lzqEIACHKw7A9Qc7q5fX2tSaM5BX/OF6UePvsNqT3bHBowZxPTGK9BVYjqVjeoM3
EmA1vO8Kyx+j42fEmv0JoyyLeN1IOMFu8u23WLDTTDsvsUV+l4ln8X3mR0q3Qf4Z
8wIDAQAB
-----END PUBLIC KEY-----
```

**OpenPGP:** na Ubuntu wygenerowano poleceniem `gpg --expert --full-gen-key` dwie pary kluczy, obie z datą ważności 1 rok i hasłem chroniącym klucz prywatny. Na Kali w ten sam sposób wygenerowano własny klucz ECC, którym w zadaniu 1.4 podpisano zaimportowane klucze. Wszystkie klucze mają ten sam adres e-mail, więc w poleceniach wskazywano je identyfikatorem klucza.

| Maszyna | Wybór w menu                                    | Klucz główny (podpis) | Podklucz (szyfrowanie) | Identyfikator użytkownika                              | Odcisk palca                                         |
| ------- | ----------------------------------------------- | --------------------- | ---------------------- | ------------------------------------------------------ | ---------------------------------------------------- |
| Ubuntu  | `(9) ECC (sign and encrypt)`, `(1) Curve 25519` | `ed25519 [SC]`        | `cv25519 [E]`          | `Konrad Guzek (Ubuntu ECC) <284306@student.pwr.edu.pl>` | `853E AA11 7C9E 4D20 F4E6  C5EC FD75 8F61 18CD 297B` |
| Ubuntu  | `(1) RSA and RSA`, 3072 + 3072 bity             | `rsa3072 [SC]`        | `rsa3072 [E]`          | `Konrad Guzek (Ubuntu RSA) <284306@student.pwr.edu.pl>` | `B3D7 81DE 0A39 7BE7 6F91  4761 C793 7437 29A9 CCEB` |
| Kali    | `(9) ECC (sign and encrypt)`, `(1) Curve 25519` | `ed25519 [SC]`        | `cv25519 [E]`          | `Konrad Guzek (Kali) <284306@student.pwr.edu.pl>`       | `0EA8 1B1E 8B9A 7161 C9BE  32DA 056E 3A01 720F 1D76` |

Wynik `gpg --list-secret-keys --keyid-format long` na Ubuntu (`sec`/`ssb` oznaczają klucz prywatny główny i podklucz, `[SC]` – podpis i certyfikacja, `[E]` – szyfrowanie):

```text
sec   ed25519/FD758F6118CD297B 2026-12-14 [SC] [expires: 2027-12-14]
      853EAA117C9E4D20F4E6C5ECFD758F6118CD297B
uid                 [ultimate] Konrad Guzek (Ubuntu ECC) <284306@student.pwr.edu.pl>
ssb   cv25519/6407E8FA5E1A2BB2 2026-12-14 [E] [expires: 2027-12-14]

sec   rsa3072/C793743729A9CCEB 2026-12-14 [SC] [expires: 2027-12-14]
      B3D781DE0A397BE76F914761C793743729A9CCEB
uid                 [ultimate] Konrad Guzek (Ubuntu RSA) <284306@student.pwr.edu.pl>
ssb   rsa3072/30A515E789AD582D 2026-12-14 [E] [expires: 2027-12-14]
```

GnuPG przy generowaniu zapisał też certyfikaty unieważnienia (`~/.gnupg/openpgp-revocs.d/<odcisk>.rev`), którymi można odwołać klucz w razie jego utraty.

### 1.2 Eksport klucza publicznego GPG

```text
$ gpg --export --armour --output ubuntu_ecc_pub.asc FD758F6118CD297B   # 685 B, ASCII
$ gpg --export --armour --output ubuntu_rsa_pub.asc C793743729A9CCEB   # 2480 B, ASCII
$ gpg --export --output ubuntu_ecc_pub.gpg FD758F6118CD297B            # 446 B, binarnie
```

Klucz ECC w formacie ASCII (plik `texts/ubuntu_ecc_pub.asc`):

```text
-----BEGIN PGP PUBLIC KEY BLOCK-----

mDMEayAM6BYJKwYBBAHaRw8BAQdACdf0bvuLdFd66UVqEeHudotKAz63U5dUTWAn
AJxmnCa0NUtvbnJhZCBHdXplayAoVWJ1bnR1IEVDQykgPDI4NDMwNkBzdHVkZW50
LnB3ci5lZHUucGw+iJYEExYKAD4WIQSFPqoRfJ5NIPTmxez9dY9hGM0pewUCayAM
6AIbAwUJAeEzgAULCQgHAgYVCgkICwIEFgIDAQIeAQIXgAAKCRD9dY9hGM0pe6k+
AP4x1fLRWHdl8TfPOHGZIVgAwaSZ7YxksEgL2FhNygb2TAEApPAN3PHH5R2RYGxa
5Nn3gxf+xgTA4PNXgnuRfF/IJg64OARrIAzoEgorBgEEAZdVAQUBAQdAA7ZVZbsa
BhXvAU+TAdonWBwcNaL5g4iY7FL9Xigsm2cDAQgHiH4EGBYKACYWIQSFPqoRfJ5N
IPTmxez9dY9hGM0pewUCayAM6AIbDAUJAeEzgAAKCRD9dY9hGM0pe0wbAP4x0u0a
EMpPSNjb+XmBt2s5/eP8Egf1RqO+NBHGLXwBFQEA/QTBaiw1fI3GVhaPaDeNNTm+
U9FdI5PYPJIntiVUzQI=
=Ko0K
-----END PGP PUBLIC KEY BLOCK-----
```

Postać ASCII to te same bajty co wersja binarna zakodowane w Base64 (ok. 4/3 rozmiaru), z nagłówkiem i 24-bitową sumą kontrolną CRC (`=Ko0K`). Wersja binarna zaczyna się od `98 33 04 ...` (nagłówek pakietu klucza publicznego). `gpg --list-packets` pokazuje, z czego składa się wyeksportowany klucz:

```text
:public key packet:      version 4, algo 22 (EdDSA), ed25519, keyid: FD758F6118CD297B
:user ID packet:         "Konrad Guzek (Ubuntu ECC) <284306@student.pwr.edu.pl>"
:signature packet:       algo 22, samopodpis identyfikatora, digest algo 10 (SHA-512),
                         key flags: 03 (podpis, certyfikacja), key expires after 1y,
                         pref-sym-algos: 9 8 7 2 (AES-256, AES-192, AES-128, 3DES)
:public sub key packet:  algo 18 (ECDH), cv25519, keyid: 6407E8FA5E1A2BB2
:signature packet:       powiązanie podklucza, key flags: 0C (szyfrowanie)
```

Klucz prywatny eksportuje się analogicznie (`gpg --export-secret-keys -a <id> > plik`, wynik zaczyna się od `-----BEGIN PGP PRIVATE KEY BLOCK-----`), ale GnuPG prosi wtedy o hasło, a eksport służy wyłącznie do kopii zapasowej. Klucza prywatnego nie przesyłano na drugą maszynę.

### 1.3 Przeniesienie kluczy publicznych

Na Kali uruchomiono odbiór kolejnych plików (`nc -l -p 7777 > <plik>`), a z Ubuntu wysłano `public_key.pem`, `ubuntu_ecc_pub.asc` i `ubuntu_rsa_pub.asc` (`cat ./<plik> | nc 192.168.64.4 7777`), a później także dokument i podpisy z zadania 1.5. Odcisk klucza OpenSSL policzono na obu maszynach jako SHA-256 klucza w DER (`openssl pkey -pubin -in public_key.pem -outform DER | sha256sum`) i był identyczny: `a2c75e7e55e483c2f4e367f47d9660c964c2001d52026e31be09d0d16f854de9`.

### 1.4 Import, podpisanie klucza i porównanie odcisków palca

Na Kali:

```text
$ gpg --import ubuntu_ecc_pub.asc
gpg: key FD758F6118CD297B: public key "Konrad Guzek (Ubuntu ECC) <284306@student.pwr.edu.pl>" imported
$ gpg --import ubuntu_rsa_pub.asc
gpg: key C793743729A9CCEB: public key "Konrad Guzek (Ubuntu RSA) <284306@student.pwr.edu.pl>" imported
$ gpg --fingerprint
pub   ed25519 2026-12-14 [SC] [expires: 2027-12-14]
      853E AA11 7C9E 4D20 F4E6  C5EC FD75 8F61 18CD 297B
uid           [ unknown] Konrad Guzek (Ubuntu ECC) <284306@student.pwr.edu.pl>
pub   rsa3072 2026-12-14 [SC] [expires: 2027-12-14]
      B3D7 81DE 0A39 7BE7 6F91  4761 C793 7437 29A9 CCEB
uid           [ unknown] Konrad Guzek (Ubuntu RSA) <284306@student.pwr.edu.pl>
```

`gpg --fingerprint` na Ubuntu pokazał dla obu kluczy dokładnie te same odciski, więc klucze dotarły bez zmian i należą do właściciela z Ubuntu. Po imporcie ważność identyfikatorów to `[ unknown]`, bo nic jeszcze nie poświadcza ich autentyczności. Po sprawdzeniu odcisków oba klucze podpisano lokalnym kluczem prywatnym Kali (`gpg --sign-key FD758F6118CD297B`, `gpg --sign-key C793743729A9CCEB`). Każdy identyfikator ma teraz samopodpis właściciela (`sig!3`) i podpis klucza Kali (`056E3A01720F1D76`), a ważność zmieniła się z `[ unknown]` na `[  full  ]`, bo klucz Kali ma zaufanie absolutne (`ultimate`). `gpg --check-sigs` zakończyło się komunikatem `gpg: 6 good signatures`.

![Kali – odciski palca zaimportowanych kluczy i podpisy po gpg --sign-key](screenshots/1.4_kali_fingerprint.jpg)

### 1.5 Podpisanie pliku obiema metodami

Plik `data.txt` (146 B, `texts/data.txt`):

```text
Laboratorium 7 - Zastosowania kryptografii
Przelew 1500 PLN na konto 12 3456 7890 dla Jana Kowalskiego.
Konrad Guzek (284306), Ubuntu, 2026-12-14
```

Podpisy na Ubuntu:

```text
$ openssl dgst -sha256 -sign private_key.pem -out encrypted_hash.sha256 data.txt
$ gpg --sign -u FD758F6118CD297B --output data.txt.ecc.gpg data.txt
$ gpg --sign -u C793743729A9CCEB --output data.txt.rsa.gpg data.txt
$ gpg --detach-sign -u FD758F6118CD297B --output data.txt.ecc.sig data.txt
$ gpg --detach-sign -u C793743729A9CCEB --output data.txt.rsa.sig data.txt
```

| Plik                    | Rozmiar | Zawartość                                                                    |
| ----------------------- | ------: | ---------------------------------------------------------------------------- |
| `encrypted_hash.sha256` |   256 B | sam podpis RSA-2048 skrótu SHA-256 (PKCS#1 v1.5), bez dokumentu i metadanych |
| `data.txt.ecc.gpg`      |   287 B | skompresowany dokument + podpis Ed25519 (`gpg --sign`)                       |
| `data.txt.rsa.gpg`      |   622 B | skompresowany dokument + podpis RSA-3072                                     |
| `data.txt.ecc.sig`      |   119 B | podpis odłączony Ed25519                                                     |
| `data.txt.rsa.sig`      |   438 B | podpis odłączony RSA-3072                                                    |

`gpg --sign` zapisuje w jednym pliku pakiet kompresji, pakiet *one-pass signature*, dokument (`literal data packet`, `name="data.txt"`) i pakiet podpisu. Podpis odłączony (`--detach-sign`) zawiera tylko pakiet podpisu, więc do weryfikacji potrzebny jest też oryginalny plik. `gpg --list-packets` dla podpisów odłączonych:

```text
data.txt.ecc.sig  :signature packet: algo 22, keyid FD758F6118CD297B, digest algo 10
                  data: [255 bits]
                  data: [254 bits]
data.txt.rsa.sig  :signature packet: algo 1, keyid C793743729A9CCEB, digest algo 10
                  data: [3072 bits]
```

### 1.6 Weryfikacja podpisów na Kali

Wszystkie podpisy są poprawne (`Verified OK` i `Good signature`). Dzięki podpisaniu kluczy w zadaniu 1.4 GnuPG nie wypisuje ostrzeżenia `This key is not certified with a trusted signature!`, tylko oznacza nadawcę jako `[full]`.

![Kali – weryfikacja podpisu OpenSSL oraz podpisów GPG (ECC i RSA, dołączonych i odłączonych)](screenshots/1.6_kali_weryfikacja.jpg)

### 1.7 Weryfikacja po modyfikacji dokumentu

W `data.txt` zmieniono kwotę przelewu z `1500 PLN` na `9500 PLN` (jeden znak) i ponownie zweryfikowano podpisy. OpenSSL zwrócił `Verification failure` (`rsa routines:ossl_rsa_verify:bad signature`), a GnuPG `BAD signature` dla podpisu Ed25519 i RSA.

Podpis `gpg --sign` zawiera własną kopię dokumentu, więc zmiana pliku `data.txt` go nie dotyczy (`gpg --verify data.txt.rsa.gpg` dalej zwraca `Good signature` i odtwarza oryginalną treść). Dlatego zmieniono też jeden bajt wewnątrz samego pliku `.gpg` (offset 100, w skompresowanym dokumencie) – również z wynikiem `BAD signature`.

![Kali – weryfikacja podpisów po zmianie jednego znaku w dokumencie](screenshots/1.7_kali_modyfikacja.jpg)

### 1.8 Szyfrowanie i odszyfrowanie (OpenPGP)

Na Kali zaszyfrowano plik `secret.txt` (62 B) kluczami publicznymi z Ubuntu. Sam Kali, mimo że zaszyfrował plik, nie może go odczytać (`decryption failed: No secret key`), bo klucz prywatny odbiorcy jest tylko na Ubuntu.

![Kali – szyfrowanie kluczami publicznymi Ubuntu (ECC, RSA, ASCII)](screenshots/1.8_kali_szyfrowanie.jpg)

Szyfrogram ma dwa pakiety: `pubkey enc packet` z kluczem sesji zaszyfrowanym kluczem publicznym odbiorcy (RSA-3072: 3072 bity, ECDH cv25519: punkt 263 bity + opakowany klucz 392 bity) oraz `encrypted data packet` (tag 18, dane zaszyfrowane symetrycznie AES z kodem MDC). Pliki przesłano na Ubuntu (`nc -l 7777 > plik` na Ubuntu, `cat ./plik | nc 192.168.64.5 7777` na Kali) i odszyfrowano:

```text
$ gpg --decrypt --output dec_rsa.txt secret.txt.rsa.gpg
gpg: encrypted with rsa3072 key, ID 30A515E789AD582D, created 2026-12-14
      "Konrad Guzek (Ubuntu RSA) <284306@student.pwr.edu.pl>"
$ cat dec_rsa.txt
Tajna wiadomosc dla Ubuntu: spotkanie o 18:00 w sali 204 C-3.
$ gpg --decrypt --output dec_ecc.txt secret.txt.ecc.gpg
gpg: encrypted with cv25519 key, ID 6407E8FA5E1A2BB2, created 2026-12-14
      "Konrad Guzek (Ubuntu ECC) <284306@student.pwr.edu.pl>"
$ cat dec_ecc.txt
Tajna wiadomosc dla Ubuntu: spotkanie o 18:00 w sali 204 C-3.
```

Wersja ASCII (`secret.txt.ecc.asc`) również odszyfrowała się do oryginalnej treści. Następnie w kopiach szyfrogramów zmieniano po jednym znaku i próbowano je odszyfrować:

| Zmieniony plik       | Miejsce zmiany                                     | Wynik `gpg --decrypt`                                                     | Kod wyjścia |
| -------------------- | -------------------------------------------------- | ------------------------------------------------------------------------- | ----------: |
| `secret.txt.rsa.gpg` | bajt 200 – zaszyfrowany klucz sesji (RSA)          | `public key decryption failed: Wrong secret key used`                     |           2 |
| `secret.txt.rsa.gpg` | bajt 450 – dane zaszyfrowane AES                   | `zlib inflate problem: invalid distance too far back`                     |           2 |
| `secret.txt.ecc.gpg` | bajt 150 (`0x07` → `0x41`) – dane zaszyfrowane AES | `zlib inflate problem: invalid distance too far back`                     |           2 |
| `secret.txt.ecc.gpg` | ostatni bajt – kod integralności MDC               | `WARNING: encrypted message has been manipulated!`                        |           2 |
| `secret.txt.ecc.asc` | jedna litera Base64 (`0oMB` → `0oMX`)              | `CRC error; 12BF48 - 0AB18B`, `encrypted_mdc packet with unknown version` |           2 |

W żadnym przypadku nie udało się poprawnie odszyfrować zmienionego pliku.

### Wnioski (pytania 1.9 do 1.15)

**1.9.** Klucz GPG to tzw. certyfikat OpenPGP (RFC 4880/9580): ciąg pakietów zawierający klucz główny, identyfikatory użytkownika (imię i e-mail), podklucze oraz podpisy, które je wiążą (samopodpisy właściciela i podpisy innych osób, np. Kali w zadaniu 1.4). W pakietach zapisane są też data utworzenia, data ważności, przeznaczenie kluczy (`[SC]`, `[E]`) oraz preferowane algorytmy. Można go zapisać binarnie albo w ASCII armor (`-----BEGIN PGP PUBLIC KEY BLOCK-----`, Base64 + CRC-24). Klucz PEM z OpenSSL to sam materiał kryptograficzny: struktura ASN.1/DER (`SubjectPublicKeyInfo` lub PKCS#8) zakodowana w Base64 z nagłówkiem `-----BEGIN PUBLIC KEY-----`. Nie ma w nim tożsamości właściciela, daty ważności ani podpisów – zaufanie do takiego klucza buduje się przez certyfikat X.509 wystawiony przez CA (część 2), a w OpenPGP przez sieć zaufania (wzajemne podpisywanie kluczy).

**1.10.** Nie. Bezpieczeństwo podpisu i szyfrowania asymetrycznego opiera się na tym, że klucz prywatny zna wyłącznie właściciel. Przesyłany jest tylko klucz publiczny, a na drugą maszynę w tym ćwiczeniu nie trafił żaden klucz prywatny. Kto zna klucz prywatny, może podpisywać w imieniu właściciela (koniec niezaprzeczalności) i odczytywać szyfrowane do niego wiadomości. Eksport klucza prywatnego ma sens tylko jako zaszyfrowana kopia zapasowa albo przeniesienie na własne, zaufane urządzenie.

**1.11.** Po zmianie jednego znaku (`1500` → `9500`) wszystkie podpisy przestały się weryfikować: OpenSSL zwrócił `Verification failure`, a GnuPG `BAD signature` dla podpisów Ed25519 i RSA. Podpisywany jest skrót dokumentu (SHA-256 w OpenSSL, SHA-512 w GnuPG), a zmiana dowolnego bitu daje zupełnie inny skrót (efekt lawinowy). Weryfikator liczy skrót zmienionego pliku i nie zgadza się on z tym, który podpisał właściciel. Podpis zapewnia więc integralność i wykrywa zmianę, ale nie mówi, co zmieniono. Podpis `gpg --sign` zawiera własną kopię dokumentu, więc w jego przypadku zmieniać trzeba zawartość pliku `.gpg`, a nie osobny `data.txt`.

**1.12.** Odcisk palca (fingerprint) to skrót klucza publicznego – w OpenPGP v4 SHA-1 z pakietu klucza (160 bitów, np. `853E AA11 7C9E 4D20 F4E6  C5EC FD75 8F61 18CD 297B`), a w X.509 skrót całego certyfikatu (`openssl x509 -fingerprint -sha256`). Jest krótki, więc można go porównać innym kanałem (telefon, osobiście, wizytówka) i upewnić się, że otrzymany klucz nie został podmieniony, np. w ataku MitM. Ostatnie 64 bity odcisku to identyfikator klucza (`FD758F6118CD297B`). W zadaniu 1.4 odciski na Ubuntu i Kali były identyczne, co potwierdziło autentyczność przesłanych kluczy.

**1.13.** Zmiana jednego znaku udała się (to zwykły plik), ale zmienionego szyfrogramu nie dało się odszyfrować w żadnym wariancie. Zmiana w zaszyfrowanym kluczu sesji daje po odszyfrowaniu RSA niepoprawne dopełnienie (`Wrong secret key used`). Zmiana w danych AES psuje odszyfrowany strumień, który dalej trzeba rozpakować (zlib zwraca błąd). Zmiana na końcu pliku trafia w kod MDC (SHA-1 z odszyfrowanych danych), który wykrywa manipulację (`encrypted message has been manipulated!`), a zmiana w wersji ASCII jest wykrywana już przez CRC-24 armoru. GnuPG zwraca w każdym przypadku kod 2, więc wynik należy odrzucić. Gdyby nie było kontroli integralności, zmiana bajtu w szyfrogramie CFB dałaby kontrolowane zmiany odszyfrowanego tekstu (ataki typu *malleability*), dlatego OpenPGP stosuje MDC, a nowsze wersje szyfrowanie uwierzytelnione (AEAD).

**1.14.** Podpis Ed25519 (algorytm 22, EdDSA) składa się z dwóch liczb `R` i `S` po 256 bitów (64 B), niezależnie od długości dokumentu. Podpis RSA-3072 (algorytm 1) to jedna liczba o długości modułu, 3072 bity (384 B). Przez to podpis odłączony ECC zajmował 119 B, a RSA 438 B, a podpisany plik 287 B wobec 622 B. Klucz ECC jest też dużo krótszy (32 B klucza publicznego wobec 384 B, eksport ASCII 685 B wobec 2480 B) przy podobnym lub wyższym poziomie bezpieczeństwa (~128 bitów). Ed25519 jest deterministyczny (ten sam dokument daje ten sam podpis), szybciej podpisuje i generuje klucze, a RSA szybciej weryfikuje. W obu przypadkach podpisywany jest skrót SHA-512 (`digest algo 10`), a pakiet podpisu zawiera te same metadane (czas, odcisk wystawcy).

**1.15.** Nie w sensie kryptograficznym. W RSA podpis i szyfrowanie to te same operacje na liczbach, więc da się wykonać operację „podpisu” wykładnikiem publicznym, ale wynik nie jest podpisem: klucz publiczny zna każdy, więc taki „podpis” może wytworzyć każdy i nie potwierdza on tożsamości nadawcy ani nie daje niezaprzeczalności. Odpowiada to w praktyce szyfrowaniu do właściciela klucza, a nie podpisowi. W Ed25519 i ECDSA podpisu kluczem publicznym nie da się utworzyć w ogóle, a narzędzia (`openssl dgst -sign`, `gpg --sign`) wymagają klucza prywatnego. Gdyby system akceptował takie podpisy, napastnik mógłby podrabiać „podpisane” dokumenty, dlatego weryfikacja zawsze odbywa się kluczem publicznym, a podpis kluczem prywatnym.

## 2. PKI – standard X.509

### 2.1 Utworzenie CA (Easy-RSA)

Urząd certyfikacji zbudowano na Ubuntu narzędziem Easy-RSA pobranym z repozytorium `https://github.com/OpenVPN/easy-rsa` (gałąź master, rozpakowane do `~/Downloads/easy-rsa-master/easyrsa3`). Skopiowano przykładową konfigurację i ustawiono w niej zmienne (oraz `EASYRSA_DN "org"`, żeby pola organizacji trafiały do nazwy wyróżniającej):

```text
$ cd ~/Downloads/easy-rsa-master/easyrsa3
$ cp vars.example vars
$ grep -E '^set_var' vars
set_var EASYRSA_DN              "org"
set_var EASYRSA_REQ_COUNTRY     "PL"
set_var EASYRSA_REQ_PROVINCE    "Wroclaw"
set_var EASYRSA_REQ_CITY        "Wroclaw"
set_var EASYRSA_REQ_ORG         "PWR"
set_var EASYRSA_REQ_EMAIL       "284306@student.pwr.edu.pl"
set_var EASYRSA_REQ_OU          "PWR"
```

```text
$ ./easyrsa init-pki
'init-pki' complete; you may now create a CA or requests.
$ ./easyrsa build-ca nopass          # Common Name: PWR Lab7 CA
CA creation complete. Your new CA certificate is at:
* /home/konrad/Downloads/easy-rsa-master/easyrsa3/pki/ca.crt
```

Powstały `pki/private/ca.key` (klucz prywatny CA) i `pki/ca.crt` – certyfikat samopodpisany (wystawca = podmiot), ważny 10 lat (do 11.12.2036), z rozszerzeniami `Basic Constraints: critical, CA:TRUE` i `Key Usage: Certificate Sign, CRL Sign`.

### 2.2 Certyfikaty serwera i klienta

```text
$ ./easyrsa gen-req server nopass            # pki/private/server.key, pki/reqs/server.req
$ ./easyrsa sign-req server server
Check that the request matches the signature
Signature ok
The Subject's Distinguished Name is as follows
countryName           :PRINTABLE:'PL'
stateOrProvinceName   :ASN.1 12:'Wroclaw'
localityName          :ASN.1 12:'Wroclaw'
organizationName      :ASN.1 12:'PWR'
organizationalUnitName:ASN.1 12:'PWR'
commonName            :ASN.1 12:'server'
emailAddress          :IA5STRING:'284306@student.pwr.edu.pl'
Certificate is to be certified until Mar 18 15:43:01 2029 GMT (825 days)
Certificate created at: * .../pki/issued/server.crt
$ ./easyrsa gen-req client1 nopass
$ ./easyrsa sign-req client client1        # pki/issued/client1.crt
$ ./easyrsa gen-dh                         # 2048-bitowa liczba pierwsza bezpieczna, ok. 4 s
DH parameters of size 2048 created at: * .../pki/dh.pem
$ openvpn --genkey secret ta.key           # 2048-bitowy statyczny klucz OpenVPN (HMAC tls-auth)
```

Komplety plików:

| Strona | Pliki                                                    |
| ------ | -------------------------------------------------------- |
| serwer | `server.key`, `server.crt`, `ta.key`, `dh.pem`, `ca.crt` |
| klient | `client1.key`, `client1.crt`, `ta.key`, `ca.crt`         |

Żeby pokazać właściwy obieg CSR, drugi klient (`client2`) wygenerował klucz i żądanie u siebie, na Kali, a do CA trafiło tylko żądanie:

```text
kali$   ./easyrsa init-pki
kali$   ./easyrsa gen-req client2 nopass
* req: /home/konrad/client-easyrsa/pki/reqs/client2.req
* key: /home/konrad/client-easyrsa/pki/private/client2.key
kali$   openssl req -in pki/reqs/client2.req -noout -subject -verify
Certificate request self-signature verify OK
subject=C=PL, ST=Wroclaw, L=Wroclaw, O=PWR, OU=PWR, CN=client2, emailAddress=284306@student.pwr.edu.pl
kali$   cat ./client2.req | nc 192.168.64.5 7777
ubuntu$ ./easyrsa import-req ~/lab7/client2.req client2
Request successfully imported with short-name: client2
ubuntu$ ./easyrsa sign-req client client2
Certificate created at: * .../pki/issued/client2.crt
ubuntu$ ls pki/private
ca.key  client1.key  server.key
```

Klucz `client2.key` nie opuścił Kali i nie ma go w katalogu CA. Podpisany `client2.crt` razem z `ca.crt` i listą CRL odesłano na Kali, gdzie certyfikat zweryfikowano względem CA i sprawdzono, że pasuje do lokalnego klucza prywatnego (te same skróty modułu RSA):

![Kali – weryfikacja certyfikatu client2 względem CA i CRL oraz jego zawartość](screenshots/3_kali_certyfikat_klienta.jpg)

Na koniec unieważniono certyfikat `client1` i wygenerowano listę CRL:

```text
$ ./easyrsa revoke client1
Revoking Certificate 5CA5B61790CA51995CE4653D9C1BC144.
$ ./easyrsa gen-crl
* .../pki/crl.pem
$ cat pki/index.txt
V  290318154301Z                51FFDBB53FBFE1C2C2803E9E90505423  .../CN=server/...
R  290318154301Z  261214154329Z  5CA5B61790CA51995CE4653D9C1BC144  .../CN=client1/...
V  290318154329Z                56FB9798D74E0E7D43A9ED564F71CBE7  .../CN=client2/...
$ openssl crl -in pki/crl.pem -noout -text
Certificate Revocation List (CRL):
        Version 2 (0x1)
        Signature Algorithm: sha256WithRSAEncryption
        Issuer: C=PL, ST=Wroclaw, L=Wroclaw, O=PWR, OU=PWR, CN=PWR Lab7 CA, emailAddress=284306@student.pwr.edu.pl
        Last Update: Dec 14 15:43:29 2026 GMT
        Next Update: Jun 12 15:43:29 2027 GMT
Revoked Certificates:
    Serial Number: 5CA5B61790CA51995CE4653D9C1BC144
        Revocation Date: Dec 14 15:43:29 2026 GMT
$ openssl verify -CAfile pki/ca.crt pki/issued/server.crt pki/issued/client2.crt
pki/issued/server.crt: OK
pki/issued/client2.crt: OK
$ openssl verify -crl_check -CAfile pki/ca.crt -CRLfile pki/crl.pem \
    pki/revoked/certs_by_serial/5CA5B61790CA51995CE4653D9C1BC144.crt
C=PL, ST=Wroclaw, L=Wroclaw, O=PWR, OU=PWR, CN=client1, emailAddress=284306@student.pwr.edu.pl
error 23 at 0 depth lookup: certificate revoked
```

Certyfikaty serwera i `client2` weryfikują się względem `ca.crt`, a `client1` po unieważnieniu jest odrzucany (`certificate revoked`), o ile weryfikator sprawdza aktualną listę CRL.

### 2.3 Właściwości certyfikatu serwera

`openssl x509 -in pki/issued/server.crt -noout -text` (bez bajtów modułu i podpisu):

```text
Certificate:
    Data:
        Version: 3 (0x2)
        Serial Number: 51:ff:db:b5:3f:bf:e1:c2:c2:80:3e:9e:90:50:54:23
        Signature Algorithm: sha256WithRSAEncryption
        Issuer: C=PL, ST=Wroclaw, L=Wroclaw, O=PWR, OU=PWR, CN=PWR Lab7 CA, emailAddress=284306@student.pwr.edu.pl
        Validity
            Not Before: Dec 14 15:43:01 2026 GMT
            Not After : Mar 18 15:43:01 2029 GMT
        Subject: C=PL, ST=Wroclaw, L=Wroclaw, O=PWR, OU=PWR, CN=server, emailAddress=284306@student.pwr.edu.pl
        Subject Public Key Info:
            Public Key Algorithm: rsaEncryption
                Public-Key: (2048 bit)
                Exponent: 65537 (0x10001)
        X509v3 extensions:
            X509v3 Basic Constraints:
                CA:FALSE
            X509v3 Subject Key Identifier:
                05:07:BE:ED:FD:DC:F0:D2:87:4E:64:48:40:BC:0C:F4:59:18:CA:A4
            X509v3 Authority Key Identifier:
                keyid:7B:69:47:85:88:5E:41:A2:56:1C:EC:5C:34:00:90:47:FD:9F:D9:A1
                DirName:/C=PL/ST=Wroclaw/L=Wroclaw/O=PWR/OU=PWR/CN=PWR Lab7 CA/emailAddress=284306@student.pwr.edu.pl
                serial:19:38:5C:6B:16:4A:6D:A6:23:0A:45:1F:F0:ED:28:37:74:3D:A5:77
            X509v3 Extended Key Usage:
                TLS Web Server Authentication
            X509v3 Key Usage:
                Digital Signature
    Signature Algorithm: sha256WithRSAEncryption
```

Certyfikat klienta (`client2.crt`, zrzut wyżej) różni się podmiotem (`CN=client2`), numerem seryjnym i przeznaczeniem: `Extended Key Usage: TLS Web Client Authentication`. Odcisk SHA-256 certyfikatu serwera: `F1:DB:F2:22:90:58:BC:09:5B:88:C4:E7:3A:F0:69:93:4F:DC:4B:0B:7B:28:19:02:5F:7E:DA:A6:57:C8:48:6E`.

### Wnioski (pytania 3.1 do 3.5)

**3.1.** `sha256WithRSAEncryption` – CA podpisuje skrót SHA-256 struktury `TBSCertificate` swoim kluczem RSA-2048 (PKCS#1 v1.5). Tym samym algorytmem podpisana jest lista CRL.

**3.2.** `rsaEncryption` – klucz publiczny podmiotu to RSA 2048 bitów z wykładnikiem publicznym 65537 (`0x10001`). Ten sam typ mają CA, serwer i klienci, bo Easy-RSA domyślnie używa RSA-2048 (można to zmienić zmienną `EASYRSA_ALGO`, np. na `ec`).

**3.3.** X.509 w wersji 3 (`Version: 3 (0x2)` – pole wersji liczy się od zera). Dopiero wersja 3 pozwala na rozszerzenia, z których korzystają wszystkie wygenerowane certyfikaty (`Basic Constraints`, `Key Usage`, `Extended Key Usage`, identyfikatory kluczy).

**3.4.** Z certyfikatu można odczytać numer seryjny (używany na liście CRL), wystawcę (`Issuer`, czyli `CN=PWR Lab7 CA`) i podmiot (`Subject`: kraj, województwo, miasto, organizacja, dział, nazwa zwyczajowa, e-mail), okres ważności (`Not Before`/`Not After`, tu 825 dni), pełny klucz publiczny (moduł i wykładnik), podpis CA oraz rozszerzenia: `CA:FALSE` (certyfikatem nie można podpisywać innych certyfikatów), identyfikatory klucza podmiotu i wystawcy (do budowania łańcucha), dopuszczalne użycie klucza (`Digital Signature`) i rozszerzone użycie (`TLS Web Server Authentication` dla serwera, `TLS Web Client Authentication` dla klienta). Dzięki EKU OpenVPN (`remote-cert-tls server`) może odrzucić klienta, który podszywałby się pod serwer własnym certyfikatem klienckim. Z certyfikatu da się też policzyć odcisk palca.

**3.5.** Żądanie CSR tworzy się razem z parą kluczy, więc kto generuje CSR, ten zna klucz prywatny. Gdy klient robi to u siebie (jak `client2` na Kali), klucz prywatny nigdy nie opuszcza jego komputera, a CA dostaje tylko klucz publiczny i dane tożsamości podpisane tym kluczem (dowód posiadania klucza, `self-signature verify OK`). CA nie musi i nie powinna znać kluczy klientów: gdyby je znała, mogłaby się pod nich podszywać, wyciek z serwera CA ujawniłby klucze wszystkich użytkowników, a podpis klienta nie dawałby niezaprzeczalności. Nie trzeba też przesyłać klucza prywatnego przez sieć, co ogranicza ryzyko przechwycenia. Generowanie `client1` bezpośrednio na CA (jak w pierwszym wariancie instrukcji) jest wygodne w laboratorium, ale w katalogu CA zostaje wtedy `client1.key`, który trzeba bezpiecznie dostarczyć klientowi i usunąć.
