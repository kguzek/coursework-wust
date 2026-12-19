# Cyberbezpieczeństwo laboratorium

2026-12-19

Konrad Guzek grupa 8

## 1. Ochrona komunikacji — środowisko

Ćwiczenie wykonano na trzech maszynach w jednej sieci lokalnej. Kali pełni rolę serwera OpenVPN, a dwie maszyny Ubuntu są klientami. Ruch TLS przechwycono na Kali, natomiast porównanie interfejsu VPN i zwykłej karty sieciowej wykonano na Ubuntu A.

| Maszyna | Rola | Adres w sieci lokalnej | Adres VPN | Oprogramowanie |
| --- | --- | --- | --- | --- |
| Kali Linux | serwer VPN i serwer testowy TLS | `192.168.64.4`, `eth0` | `10.88.88.1`, `tun0` | OpenVPN 2.7.8, OpenSSL 3.6.5 |
| Ubuntu A | odbiorca wiadomości i pliku | `192.168.64.5`, `enp0s1` | `10.88.88.2`, `tun0` | OpenVPN 2.7.0, OpenSSL 3.5.5 |
| Ubuntu B | nadawca wiadomości i pliku | `192.168.64.6`, `enp0s1` | `10.88.88.3`, `tun0` | OpenVPN 2.7.0, OpenSSL 3.5.5 |

**Zakres wykonania:** wykonano analizę TLS, zadania 2 i 3 oraz wszystkie cztery transfery z pkt 4.3 (ustawienia 1-4) na pliku `ubuntu.iso`; wyniki i wnioski są w sekcji 4.

### Konfiguracja OpenVPN

Na serwerze sprawdzono certyfikat CA, certyfikat i klucz serwera oraz klucz `tls-crypt-v2`. Certyfikat serwera ma nazwę `CN=kali-vpn-server` i jest ważny od 28.09.2026 do 27.09.2031. Każdy klient korzysta z osobnego certyfikatu, klucza prywatnego i klucza `tls-crypt-v2`: odpowiednio `clientA` oraz `clientB`.

W konfiguracji klientów ustawiono adres serwera i sprawdzanie jego certyfikatu:

```text
remote 192.168.64.4 1194
remote-cert-tls server
verify-x509-name kali-vpn-server name
tls-version-min 1.2
data-ciphers AES-256-GCM
auth SHA512
```

Serwer używa sieci `10.88.88.0/24`, topologii `subnet` i opcji `client-to-client`, która pozwala klientom komunikować się przez serwer. Połączenie działa po UDP na porcie 1194. Nie przekierowywano całego ruchu internetowego klientów do VPN.

```text
# Kali
$ sudo systemctl start openvpn-server@lab09.service
$ sudo systemctl status openvpn-server@lab09.service
Active: active (running)

# Ubuntu A
$ cd /home/konrad/Desktop/VPN/clientA
$ sudo openvpn --config client.ovpn
Initialization Sequence Completed
Data Channel: cipher 'AES-256-GCM', peer-id: 0

# Ubuntu B — analogicznie, katalog clientB i jego własne klucze
Initialization Sequence Completed
Data Channel: cipher 'AES-256-GCM', peer-id: 1
```

W OpenVPN 2.7 o szyfrze kanału danych decyduje `data-ciphers`, a nie samo `cipher`. Dlatego przed pomiarem sprawdzono rzeczywiście wynegocjowany algorytm w logach obu klientów. Logi i użyte konfiguracje znajdują się w katalogu `texts/`; nie dołączono kluczy prywatnych.

## 2. TLS 1.2 i TLS 1.3 — zadanie 1

### 2.1 Przechwycenie i analiza połączeń

Na Kali uruchomiono testowy serwer TLS na porcie 8443, korzystający z certyfikatu `kali-vpn-server`. Z Ubuntu A zestawiono dwa osobne połączenia: jedno z TLS 1.2, drugie z TLS 1.3. W obu przypadkach sprawdzano certyfikat względem CA oraz zgodność nazwy serwera — wynik weryfikacji to `OK`.

```text
# Kali
$ sudo openssl s_server -accept 8443 \
    -cert /etc/openvpn/server/kali-vpn-server.crt \
    -key /etc/openvpn/server/kali-vpn-server.key -www -quiet

# Ubuntu A — pierwsza próba
$ printf 'GET / HTTP/1.0\r\nHost: kali-vpn-server\r\n\r\n' | \
    openssl s_client -connect 192.168.64.4:8443 \
    -servername kali-vpn-server -verify_hostname kali-vpn-server \
    -verify_return_error -CAfile /home/konrad/Desktop/VPN/clientA/ca.crt \
    -tls1_2 -brief
```

Drugą próbę wykonano tak samo, zmieniając jedynie `-tls1_2` na `-tls1_3`. Przechwytywanie działało na `eth0`, czyli poza tunelem VPN. Plik z obu prób: `captures/tls.pcap`.

| Próba | Pakiet `Server Hello` | Wersja wynegocjowana | Zestaw szyfrujący | Weryfikacja certyfikatu |
| --- | ---: | --- | --- | --- |
| 1 | 6 | TLS 1.2 | `TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384`, `0xc02c` | `OK` |
| 2 | 26 | TLS 1.3 | `TLS_AES_256_GCM_SHA384`, `0x1302` | `OK` |

**TLS 1.2:** w `Server Hello` widać wersję `0x0303` oraz wybrany zestaw z AES-256-GCM. ECDHE odpowiada za uzgodnienie klucza, ECDSA za uwierzytelnienie serwera, a GCM zapewnia szyfrowanie i integralność danych.

![Wireshark — Server Hello TLS 1.2, wersja 0x0303 i zestaw TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384](screenshots/1_tls12.png)

**TLS 1.3:** wybrano `TLS_AES_256_GCM_SHA384`. Rzeczywistą wersję potwierdza rozszerzenie `supported_versions: TLS 1.3`. W polu `key_share` zarejestrowano grupę `X25519MLKEM768`. W TLS 1.3 nazwa zestawu szyfrującego nie określa już mechanizmu wymiany klucza ani algorytmu podpisu — są uzgadniane osobno.

![Wireshark — Server Hello TLS 1.3, zestaw TLS_AES_256_GCM_SHA384 oraz supported_versions wskazujące TLS 1.3](screenshots/1_tls13.png)

W aktualnym Wiresharku filtr z instrukcji ma postać `tls.record.version == 0x0303`. **Nie rozróżnia on TLS 1.2 od TLS 1.3**: TLS 1.3 również używa tej wartości w nagłówkach rekordów ze względu na zgodność. Co więcej, początkowe `Client Hello` w obu próbach miały wersję rekordu `0x0301`, więc taki filtr by je ukrył. Do obejrzenia całej wymiany użyto `tls`, a do porównania odpowiedzi serwera — `tls.handshake.type == 2`.

### 2.2 Przebieg uzgadniania — pytania 1.10–1.12

**1.10. Którą wersję przechwycono?** Obie: TLS 1.2 w pierwszym połączeniu i TLS 1.3 w drugim. Potwierdzają to `Server Hello` oraz wyniki `openssl s_client` zapisane w `texts/tls1_2.txt` i `texts/tls1_3.txt`.

**1.11. Z jakich wiadomości składa się uzgadnianie?** W pierwszej próbie zarejestrowano:

| Pakiet | Kierunek | Zawartość rozpoznana w Wiresharku |
| ---: | --- | --- |
| 4 | Ubuntu A → Kali | `Client Hello` |
| 6 | Kali → Ubuntu A | `Server Hello`, `Certificate`, `Server Key Exchange`, `Server Hello Done` |
| 8 | Ubuntu A → Kali | `Client Key Exchange`, `Change Cipher Spec`, `Encrypted Handshake Message` |
| 9 | Kali → Ubuntu A | `New Session Ticket`, `Change Cipher Spec`, `Encrypted Handshake Message` |
| 10 | Ubuntu A → Kali | `Application Data` — zaszyfrowane żądanie HTTP |

Komunikaty `Finished` są już zaszyfrowane, dlatego bez kluczy sesji Wireshark pokazuje je jako `Encrypted Handshake Message`. `Change Cipher Spec` jest osobnym typem rekordu, a nie wiadomością protokołu handshake.

W drugiej próbie pakiet 24 zawiera `Client Hello`, a 26 — `Server Hello`, zgodnościowy `Change Cipher Spec` oraz zaszyfrowane dane. Kolejne rekordy Wireshark pokazuje jako `Application Data`. W TLS 1.3 po `Server Hello` szyfrowane są także dalsze wiadomości uzgadniania, m.in. `EncryptedExtensions`, `Certificate`, `CertificateVerify` i `Finished`. Tych wiadomości nie odczytywano z przechwycenia; ich znaczenie wynika z przebiegu protokołu. Zewnętrzny typ rekordu `Application Data` nie oznacza więc, że każdy taki rekord zawiera już dane aplikacji.

**1.12. Od czego zależy wersja?** Od wersji obsługiwanych i dopuszczonych przez obie strony. Klient przedstawia swoje możliwości, a serwer wybiera wspólną wersję zgodnie z konfiguracją. Znaczenie mają też zgodne algorytmy i polityka bezpieczeństwa. W ćwiczeniu wybór ograniczono opcjami `-tls1_2` i `-tls1_3`, żeby uzyskać dwa porównywalne połączenia.

### 2.3 Wnioski — pytania 1.4–1.9

**1.4. Czy TLS i SSL to ten sam protokół?** Nie. TLS jest następcą SSL. Nazwa „SSL” nadal pojawia się potocznie, np. przy certyfikatach, ale SSL 2.0 i 3.0 są wycofane. W tym ćwiczeniu nie używano SSL.

**1.5. Co to jest handshake?** To początkowe uzgodnienie parametrów połączenia: wersji, algorytmów i kluczy sesji, połączone z uwierzytelnieniem serwera, a opcjonalnie także klienta. Wiadomości końcowe potwierdzają zgodność przebiegu uzgadniania i posiadanie właściwych kluczy.

**1.6. Co zapewnia TLS?** Poufność i integralność przesyłanych danych oraz uwierzytelnienie drugiej strony, jeśli certyfikat jest poprawnie sprawdzany. Przykłady to HTTPS w przeglądarce oraz szyfrowane połączenie z serwerem pocztowym, np. IMAPS. TLS jest też używany przez OpenVPN do ochrony kanału sterującego. Samo TLS nie przyznaje użytkownikowi uprawnień do zasobów — autoryzacja nadal należy do aplikacji.

**1.7. Które wersje są obecnie najpopularniejsze?** Współczesna komunikacja opiera się przede wszystkim na TLS 1.3 i TLS 1.2. TLS 1.3 jest preferowany, a 1.2 pozostaje ważny dla zgodności. TLS 1.0 i 1.1 są wycofane. Dwa lokalne połączenia z tego ćwiczenia nie pozwalają wyznaczyć udziałów poszczególnych wersji w całym internecie.

**1.8. Która wersja jest bezpieczniejsza?** TLS 1.3 ma bezpieczniejsze ustawienia wynikające z samego projektu: dopuszcza wyłącznie szyfrowanie uwierzytelnione AEAD, usuwa wiele historycznych opcji i szyfruje większą część uzgadniania. Poprawnie skonfigurowane TLS 1.2, np. z ECDHE i AES-GCM jak w tej próbie, również może zapewniać bezpieczną komunikację, ale wymaga staranniejszego doboru ustawień.

**1.9. Która wersja jest wydajniejsza?** TLS 1.3 zwykle szybciej zestawia nowe połączenie: typowe pełne uzgadnianie wymaga 1 RTT zamiast 2 RTT w TLS 1.2. Nie oznacza to automatycznie szybszego przesyłania dużego pliku — obie próby używały AES-256-GCM. Wznowienie sesji TLS 1.3 może dodatkowo korzystać z 0-RTT, ale ma ono ograniczenia związane z możliwością powtórzenia wczesnych danych; w ćwiczeniu go nie używano. Nie wykonywano osobnego benchmarku wydajności wersji TLS.

## 3. Wiadomości przez OpenVPN — zadania 2 i 3

Na Ubuntu A uruchomiono odbiór netcata, a z Ubuntu B wysłano trzy linie tekstu na **adres VPN**, nie na adres karty sieciowej:

```text
# Ubuntu A
$ nc -l -p 7777 > /home/konrad/lab09/messages.txt

# Ubuntu B
$ printf 'Laboratorium 9 - ochrona komunikacji\nUbuntu B -> Ubuntu A przez VPN.\nKonrad Guzek, grupa 8.\n' | nc -N 10.88.88.2 7777
```

Odbiorca zapisał dokładnie 92 bajty. Przechwytywanie prowadzono równocześnie na `tun0` i `enp0s1` Ubuntu A, więc oba pliki przedstawiają tę samą transmisję.

### 3.1 Interfejs VPN — zadanie 2

Na `tun0` widać połączenie TCP z `10.88.88.3:52408` do `10.88.88.2:7777`: uzgadnianie TCP, przesłanie danych, potwierdzenie i zamknięcie połączenia. Pakiet 4 zawiera wszystkie trzy linie, razem 92 bajty. TCP jest strumieniem bajtów, więc linie tekstu nie muszą odpowiadać osobnym pakietom.

W prawym dolnym panelu Wiresharka można odczytać tekst wiadomości. Widać go też po wybraniu `Follow TCP Stream`.

![Wireshark — pakiet TCP przechwycony na tun0, adresy VPN i jawna treść w panelu danych](screenshots/2_netcat_tun.png)

![Follow TCP Stream — odtworzone trzy linie przesłane netcatem](screenshots/2_netcat_stream.png)

To nie oznacza, że VPN nie szyfruje transmisji. `tun0` jest interfejsem logicznym: przy odbiorze trafiają tam pakiety już odszyfrowane przez OpenVPN, a przy wysyłaniu — jeszcze przed zaszyfrowaniem.

### 3.2 Zwykła karta sieciowa — zadanie 3

Na `enp0s1` ten sam ruch ma inną postać. Widać datagramy UDP między `192.168.64.4:1194` a Ubuntu A, rozpoznane jako OpenVPN `P_DATA_V2`. Nie ma widocznego połączenia TCP na porcie 7777 ani tekstu przesyłanych wiadomości. Pakiet 4 jest ramką OpenVPN o długości 214 bajtów; jego pole danych ma 168 bajtów.

![Wireshark — ten sam transfer na enp0s1: UDP, serwer Kali i zaszyfrowane pole danych OpenVPN](screenshots/3_netcat_interface.png)

### 3.3 Wnioski — pytania 3.5–3.7

**3.5. Czy można odczytać wiadomość?** Na `tun0` tak, bo przechwycono wewnętrzny pakiet po odszyfrowaniu. Na `enp0s1` nie — treść znajduje się wewnątrz zaszyfrowanego kanału OpenVPN. Sam netcat nie dodaje szyfrowania.

**3.6–3.7. Czym różnią się oba widoki i co ujawniają?**

| Cecha | `tun0` — wnętrze tunelu | `enp0s1` — transmisja tunelu |
| --- | --- | --- |
| Adresy IP | `10.88.88.3` ↔ `10.88.88.2`, czyli klienci VPN | `192.168.64.4` ↔ `192.168.64.5`, czyli serwer i klient A |
| Transport i porty | TCP, port odbiorcy 7777, port nadawcy 52408 | UDP, port serwera 1194, port klienta 36503 |
| Treść wiadomości | czytelna, 92 bajty | zaszyfrowana, brak jawnego tekstu |
| Co jeszcze widać | flagi TCP, numery sekwencyjne, ACK, nawiązanie i zamknięcie połączenia | rozmiary i czasy pakietów, kierunki transmisji, fakt używania OpenVPN |
| Czego nie należy z tego wnioskować | jawność na interfejsie końcowym nie oznacza jawności w sieci | szyfrowanie nie ukrywa wszystkich metadanych |

Po stronie Ubuntu A na zwykłej karcie widać Kali, a nie fizyczny adres Ubuntu B. Wynika to z topologii: klient B wysyła pakiety do serwera, a ten przekazuje je osobnym zaszyfrowanym połączeniem do klienta A. VPN nie ukrywa też treści przed samym serwerem, który jest końcem obu tuneli.

Przechwycenia zapisano jako `captures/netcat-tun.pcap` oraz `captures/netcat-eth.pcap`.

## 4. Transfer pliku — zadanie 4

### 4.1 Przebieg i wynik

Zgodnie z pkt 4.2-4.3 instrukcji przesłano plik `ubuntu.iso` netcatem przez VPN czterokrotnie, każdorazowo zmieniając algorytm szyfrowania i uwierzytelniania w plikach `client.ovpn` klientów A i B. Ten sam zestaw ustawiano też w konfiguracji serwera na Kali (osobny plik `lab09-setting<N>.conf` dla każdej próby), bo serwer musi akceptować wybrany szyfr i digest; kopie wszystkich ośmiu konfiguracji klienckich i czterech serwerowych zapisano jako `texts/setting<N>-ubuntu-a.ovpn`, `texts/setting<N>-ubuntu-b.ovpn` i `texts/setting<N>-server.conf`.

Plik: w obrazach UTM brakowało pliku `ubuntu.iso` wskazanego w pkt 4.2, dlatego pobrano oficjalny obraz `ubuntu-16.04.7-server-amd64.iso` z `releases.ubuntu.com` i umieszczono go na nadawcy (Ubuntu B) jako `/home/konrad/Desktop/FILES/ubuntu.iso` — odpowiednik ścieżki z instrukcji w tych VM, gdzie katalogiem domowym jest `/home/konrad`. Obraz ma **922 746 880 bajtów (880 MiB, ok. 900 MB jak w instrukcji)**, narzędzie `file` rozpoznaje go jako ISO 9660 Ubuntu-Server 16.04.7 LTS amd64, a jego SHA-256 zgadza się z oficjalnym plikiem `SHA256SUMS`:

```text
b23488689e16cad7a269eb2d3a3bf725d3457ee6b0868e00c8762d3816e25848
```

Wcześniej użyty losowy plik testowy nie był użyty w tej serii — przeniesiono go poza katalog `FILES` na maszynach wirtualnych. Kompresja OpenVPN była wyłączona (brak opcji `compress` w konfiguracjach). Dla ustawień DES/DES-EDE dopisano linię `providers legacy default`: w OpenSSL 3 na Ubuntu domyślnie aktywny jest tylko provider `default`, który nie zawiera pojedynczego DES-CBC, a moduł `legacy.so` jest obecny na dysku.

Przed każdym transferem sprawdzano w logach obu klientów wynegocjowany zestaw (linia `Data Channel: cipher ...`) oraz łączność przez `tun0` (ping A-B). Odbiorcą było Ubuntu A (`10.88.88.2`), nadawcą Ubuntu B (`10.88.88.3`):

```text
# Ubuntu A — odbiornik
$ nc -l -p 7777 > /home/konrad/lab09/received-ubuntu.iso.setting<N>

# Ubuntu B — nadawca, polecenie wewnątrz pomiaru czasu
$ nc -N 10.88.88.2 7777 < /home/konrad/Desktop/FILES/ubuntu.iso
```

Czas mierzono `time.perf_counter()` na nadawcy bezpośrednio przed uruchomieniem netcata i po jego zakończeniu (skrypt `send-timed.py` na Ubuntu B, wywoływany przez `run43.py` w katalogu laboratorium). Pomiar obejmuje zestawienie połączenia TCP i przesłanie pliku, ale nie pobieranie obrazu ani obliczanie SHA-256. VPN był już zestawiony przed pomiarem. Wykonano jeden przebieg na ustawienie, wszystkie w tej samej sesji.

| Ustawienie | Szyfr kanału danych | `auth` | Czas [s] | Prędkość [MiB/s] | Prędkość [Mbit/s] | Wynik |
| ---: | --- | --- | ---: | ---: | ---: | --- |
| 1 | AES-256-GCM | SHA512 | 16,093 | 54,68 | 458,72 | OK, kod wyjścia 0 |
| 2 | AES-128-CBC | SHA1 | 19,830 | 44,38 | 372,27 | OK, kod wyjścia 0 |
| 3 | DES-EDE-CBC | MD5 | 108,316 | 8,12 | 68,15 | OK, kod wyjścia 0 |
| 4 | DES-CBC | MD5 | 57,795 | 15,23 | 127,73 | OK, kod wyjścia 0 |

Dla każdego ustawienia rozmiar odebranego pliku był identyczny z rozmiarem źródłowym, a SHA-256 odebranego pliku był identyczny z SHA-256 pliku źródłowego powyżej (podsumowanie: `texts/settings-summary.tsv`, wyniki pojedynczych prób: `texts/setting<N>-transfer.json`).

![Cztery transfery ubuntu.iso przez VPN: czasy, prędkości i zgodny SHA-256](screenshots/4_transfer.png)

Podczas każdego transferu przechwycono na Ubuntu A na interfejsie `enp0s1` pierwsze 300 pakietów UDP do serwera VPN (port 1194, limit 256 bajtów na pakiet): `captures/transfer-setting<N>.pcap`. Są to próbki ruchu na początku transferu, nie zapis całych 880 MiB; w Wiresharku/tcpdumpie widać ruch UDP między klientem a serwerem Kali, bez jawnej treści przesyłanych danych.

### 4.2 Wnioski — pytania 4.4–4.6

**4.4. Czy czasy się różnią i co może na nie wpłynąć?** Tak, wyraźnie: najkrócej trwał AES-256-GCM (16,093 s), DES-EDE-CBC był około 6,7 raza wolniejszy (108,316 s), a DES-CBC około 3,6 raza wolniejszy od ustawienia 1. Wpływa na to przede wszystkim koszt samego szyfrowania po drodze B → serwer → A (dwie operacje szyfrowania/decyfrowania na serwerze i jedna na każdym kliencie): AES-GCM działa w jednym przebiegu jako AEAD i może korzystać z akceleracji sprzętowej AES, CBC z osobnym HMAC przetwarza dane dwukrotnie, a DES-EDE wykonuje trzy operacje DES na ośmiobajtowy blok. Dla DES i 3DES logi OpenVPN dodatkowo ostrzegają przed małym 64-bitowym blokiem (atak SWEET32) i zmniejszają `reneg-bytes` do 64 MB, więc podczas transferu 880 MiB klucz kanału danych był renegocjowany wielokrotnie. Wspólne dla wszystkich prób ograniczenia to przepustowość wirtualnej sieci trzech VM, dyski, jeden strumień TCP netcata i obciążenie procesora. Jeden przebieg na ustawienie nie jest benchmarkiem statystycznym, ale różnica między AES a DES/3DES jest znacznie większa od spodziewanego szumu pomiarowego w tym środowisku.

**4.5. Co można powiedzieć o zestawach?** W logach widać różnicę konstrukcji: dla AES-256-GCM linia `Data Channel` nie podaje osobnego `auth`, bo integralność danych zapewnia znacznik GCM w ramach AEAD — wpis `auth SHA512` z ustawienia 1 nie oznacza drugiego, kolejnego HMAC-a chroniącego dane. Dla CBC OpenVPN pokazuje natomiast np. `cipher 'AES-128-CBC', auth 'SHA1'`: CBC odpowiada tylko za poufność, a integralność zapewnia osobny HMAC z podanym digestem. Sam AES-128 nie jest słabym algorytmem, ale zestaw CBC/SHA1 jest konstrukcją starszego typu niż AEAD. DES-EDE-CBC to dwukluczowy 3DES (EDE, 128 bitów materiału klucza, ok. 112 bitów efektywnej siły), a DES-CBC to pojedynczy DES o 56 bitach efektywnego klucza, który można złamać siłowo; oba mają 64-bitowy blok, co OpenVPN wprost oznacza jako niebezpieczne (ryzyko SWEET32) i zapowiada usunięcie w wersji 2.8. MD5 i SHA1 użyte w HMAC to dziś wycofywane digesty: nie utożsamia się tego z użyciem funkcji skrótu do podpisów, ale do nowego tunelu takich odwzorowań się nie wybiera.

**4.6. Który zestaw wybrać?** Najlepszy spośród czterech jest **ustawienie 1: AES-256-GCM** (SHA512 w konfiguracji nie dodaje osobnego HMAC-a do danych, bo działa AEAD); w tym środowisku był też najszybszy, ale zalecenie wynika z właściwości algorytmu, nie z samego czasu. Najgorsze jest **ustawienie 4: DES-CBC/MD5** — pojedynczy DES o 56-bitowym kluczu i 64-bitowym bloku. Ustawienie 2 (AES-128-CBC/SHA1) jest konstrukcyjnie dopuszczalne historycznie, lecz gorsze od AEAD, a ustawienie 3 (DES-EDE-CBC/MD5) mimo dłuższego materiału klucza pozostaje 64-bitowym, wycofywanym 3DES z MD5. Do nowego połączenia nie należy włączać ustawień 2–4.

## 5. Podsumowanie

Najważniejsza różnica dotyczy miejsca przechwytywania. Na interfejsie VPN wiadomość netcata jest jawna, bo obserwujemy pakiet wewnętrzny. Na zwykłej karcie widać zaszyfrowany transport OpenVPN i jego metadane. Podobnie w TLS część informacji potrzebnych do zestawienia połączenia jest widoczna, ale treść aplikacji jest już chroniona; TLS 1.3 szyfruje również większą część uzgadniania.

Wszystkie cztery transfery pkt 4.3 na pliku `ubuntu.iso` (880 MiB) zakończyły się poprawnie, co potwierdzają zgodne rozmiary i SHA-256 po stronie odbiorczej. Czasy różniły się wielokrotnie: AES-256-GCM był najszybszy, a DES/DES-EDE wyraźnie najwolniejsze — równocześnie to ustawienia DES są najsłabsze kryptograficznie.

### Źródła

- Instrukcja: `9_Cyber_PL_Lab_Ochrona_komunikacji.pdf`.
- Dokumentacja OpenVPN: [negocjacja szyfru i znaczenie opcji auth](https://openvpn.net/community-docs/community-articles/openvpn-2-6-manual/).
- [RFC 8446 — TLS 1.3](https://www.rfc-editor.org/rfc/rfc8446).
- [RFC 8996 — wycofanie TLS 1.0 i TLS 1.1](https://www.rfc-editor.org/rfc/rfc8996).
- [RFC 9325 — zalecenia bezpiecznego stosowania TLS](https://www.rfc-editor.org/rfc/rfc9325).
- Oficjalne sumy obrazu Ubuntu 16.04.7: [SHA256SUMS](https://releases.ubuntu.com/16.04.7/SHA256SUMS) — plik `ubuntu.iso` użyty w pkt 4 (obraz `ubuntu-16.04.7-server-amd64.iso`).
