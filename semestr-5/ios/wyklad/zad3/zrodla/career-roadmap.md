# Strategia rozwoju zawodowego

<p class="lead">Od full-stack developera do inżyniera platform i infrastruktury: analiza trendów i plan na 1, 3 i 10 lat</p>

<p class="meta">Konrad Guzek · Informatyka stosowana, Politechnika Wrocławska, semestr 5 · grudzień 2026</p>

<div class="box">

**W skrócie.** Docelowa rola to **Platform Engineer / Site Reliability Engineer (SRE)**, a w perspektywie 10 lat **Principal Platform Engineer** (ścieżka ekspercka) albo **Head of Platform** (ścieżka menedżerska). Wybór opieram na sześciu trendach z Thoughtworks Technology Radar (vol. 34 i 35), Mapy Trendów infuture.institute (edycja 2026) i raportów rynkowych. Wszystkie wskazują, że w erze AI rośnie znaczenie warstwy, na której oprogramowanie i modele działają: platform, Linuksa, sieci, kosztów i bezpieczeństwa. Odnośniki w nawiasach kwadratowych prowadzą do wykazu źródeł na końcu.

</div>

## 1. Analiza trendów technologicznych

Głównym źródłem jest **Technology Radar vol. 35** z listopada 2026 [1], uzupełniony o vol. 34 z kwietnia 2026 [2]. Radar dzieli technologie na pierścienie Adopt, Trial, Assess i Caution. Drugim źródłem jest **Mapa Trendów infuture.institute, edycja 2026** [3]. Opisuje ona 6 „światów” (megatrendów) i przypisuje trendom horyzont NOW, NEW albo NEXT. Liczby rynkowe pochodzą z ankiet CNCF [4], Stack Overflow [5], DORA [6], WEF [7], prognoz Gartnera [8] i polskich raportów płacowych [12–15].

### T1. Agenci AI przejmują część pracy inżynierskiej i operacyjnej

**Sygnały.** Pierwszy temat vol. 35 to *harness engineering*: przygotowanie środowiska pracy agenta, czyli kontekstu, uprawnień, pętli informacji zwrotnej i zabezpieczeń. *Agent sandboxing* trafił do Adopt jako „rozsądny domyślny wybór dla wszystkich agentów”. *Managed agents runtime* jest w Trial, a *production-aware coding agents* (agenci z dostępem do danych z produkcji) i AWS DevOps Agent (analiza przyczyn incydentów) w Assess [1]. Według Stack Overflow 2026 z agentów programistycznych korzysta 66% programistów, a 20% używa AI do wdrażania, utrzymania lub diagnozowania systemów produkcyjnych [5]. Na Mapie Trendów odpowiadają temu „Autonomizacja AI” (NEXT) i „Automatyzacja myślenia” (NEW) [3].

**Szanse:** ktoś musi zbudować i utrzymywać bezpieczne środowisko dla agentów (izolacja, tożsamość, sekrety, audyt), a to naturalne zadanie zespołu platformowego. **Zagrożenia:** rutynowe zadania (pisanie manifestów, proste skrypty, pierwsza diagnoza alertu) automatyzują się najszybciej, a to właśnie na nich uczyli się juniorzy. **Kompetencje:** izolacja procesów w Linuksie (kontenery, Landlock), zasada najmniejszych uprawnień, ocena i weryfikacja zmian proponowanych przez agentów.

### T2. Platform engineering staje się standardem

**Sygnały.** Raport DORA 2025 podaje, że **90% organizacji** stosuje platform engineering, a jakość platformy wewnętrznej jest bezpośrednio powiązana z tym, ile wartości firma uzyskuje z AI [6]. W ankiecie CNCF **82%** użytkowników kontenerów używa Kubernetesa produkcyjnie (66% w 2023 r.), a OpenTelemetry działa produkcyjnie w 49% organizacji, a w kolejnych 26% jest oceniany [4]. W Radarze *platform engineering product teams* i OpenTelemetry są w Adopt. Metryki DORA wróciły w vol. 34 do Adopt z dopiskiem, że w erze AI są ważniejsze niż kiedykolwiek. W vol. 35 do Adopt trafiły *path-to-production mapping* i VictoriaMetrics, a do Trial Talos Linux i vCluster [1, 2]. W rankingu najszybciej rosnących zawodów WEF jest **DevOps Engineer** [7].

**Szanse:** stabilny popyt. DevOps to 6,5% ofert na Just Join IT (4. kategoria), a średnia oferta na umowę o pracę wzrosła o 6,7% r/r [12]. W No Fluff Jobs dolne widełki DevOps na B2B wzrosły o 15,6% [13]. **Zagrożenia:** platformy bywają przerośnięte, a narzędzia szybko się konsolidują. Wiedza o jednym narzędziu traci wartość szybciej niż fundamenty. **Kompetencje:** Kubernetes, GitOps, infrastruktura jako kod, obserwowalność (OpenTelemetry, SLO) i myślenie o platformie jak o produkcie dla programistów.

### T3. „Fabryka AI”: infrastruktura pod modele

**Sygnały.** Temat vol. 35 *Constructing the AI factory* mówi wprost, że ekonomia tokenów sprowadza się do ekonomii infrastruktury, a Kubernetes staje się podstawą „fabryk AI”. Do Trial trafiły KServe i *open-weight models*, a do Assess llm-d, KAITO, Netris i VAST DataStore [1]. CNCF podaje, że **66%** organizacji hostujących modele generatywne używa Kubernetesa do inferencji [4]. Gartner umieszcza *AI supercomputing platforms* na pierwszym miejscu listy trendów na 2026 r. [8]. Na Mapie Trendów odpowiada temu trend „Materializacja AI” (NEW), przypisany zarówno do Świata AI, jak i do Zrównoważonego świata [3].

**Szanse:** nowa, wąska i dobrze płatna specjalizacja (serwowanie modeli, harmonogramowanie GPU, sieci RDMA). **Zagrożenia:** sprzęt jest drogi i trudno go poznać poza dużą firmą, a narzędzia są niedojrzałe i szybko się zmieniają. **Kompetencje:** serwowanie modeli (vLLM, KServe), GPU w Kubernetesie, sieci i pamięć masowa o dużej przepustowości.

### T4. Rachunek za AI i presja energetyczna

**Sygnały.** Na Mapie Trendów są „Presja energetyczna” (NOW) i „Rachunek za AI” (NEXT), czyli rosnące koszty infrastruktury potrzebnej do rozwoju AI [3]. Według IEA zużycie energii przez centra danych wzrośnie z ok. **415 TWh** (2024) do ok. **945 TWh** w 2030 r. [9]. Stack Overflow 2026 podaje, że 38% organizacji ogranicza już użycie AI limitami [5]. W vol. 34 do Assess trafił OptScale, otwarte narzędzie FinOps, które liczy także koszt GPU [2].

**Szanse:** inżynier, który potrafi obniżyć koszt infrastruktury, ma mierzalny wpływ na wynik firmy. **Zagrożenia:** cięcia budżetów uderzają najpierw w zespoły kojarzone z kosztem, a nie z przychodem. **Kompetencje:** FinOps, planowanie pojemności, profilowanie i efektywność (na poziomie systemu, nie tylko aplikacji).

### T5. Suwerenność cyfrowa i powrót infrastruktury „bliżej”

**Sygnały.** Gartner przewiduje, że do 2030 r. ponad 75% firm z Europy i Bliskiego Wschodu przeniesie obciążenia do rozwiązań ograniczających ryzyko geopolityczne (*geopatriation*; w 2025 r. mniej niż 5%) [8]. W trendach na 2027 r. Gartner wymienia *sovereign tech* [8]. Na Mapie Trendów są „Suwerenność AI” (NEW), „Deglobalizacja” (NOW, Impact 72/100) i „Samowystarczalność” [3]. Radar w temacie *Beyond frontier models* opisuje uruchamianie modeli open-weight na własnej infrastrukturze, żeby nie zależeć od dostawcy [1].

**Szanse:** wracają umiejętności, które w czasach „wszystko do chmury publicznej” wydawały się niszowe: serwery fizyczne, wirtualizacja, sieci i chmura hybrydowa. **Zagrożenia:** fragmentacja (różne chmury europejskie, różne wymagania) i ryzyko, że zapowiedzi polityczne nie przełożą się na budżety. **Kompetencje:** Linux i sieci na poziomie eksperckim, wirtualizacja, automatyzacja infrastruktury on-premise.

### T6. Bezpieczeństwo łańcucha dostaw i regulacje

**Sygnały.** W Adopt są *zero trust architecture* (vol. 34), *threat modeling* i *post-quantum cryptography* (vol. 35) oraz SBOM (od 2025 r.). W Assess są zizmor (analiza GitHub Actions; Radar wspomina atak na repozytorium Trivy z 2026 r.) i Safe Chain (blokowanie złośliwych pakietów npm i pip) [1, 2]. Obowiązki zgłaszania podatności z **Cyber Resilience Act** obowiązują od 11 IX 2026 r., a pozostałe wymagania od 11 XII 2027 r. [10]. WEF wskazuje „sieci i cyberbezpieczeństwo” jako drugą najszybciej rosnącą grupę umiejętności do 2030 r. [7]. Gartner przewiduje, że do 2028 r. 25% naruszeń bezpieczeństwa w firmach będzie wynikać z nadużyć agentów AI [8].

**Szanse:** każda platforma musi teraz spełniać wymagania bezpieczeństwa i zgodności, a mało kto zna jednocześnie infrastrukturę i regulacje. **Zagrożenia:** odpowiedzialność prawna i presja przy incydentach. **Kompetencje:** podpisywanie artefaktów, SBOM, zarządzanie sekretami, zabezpieczanie CI/CD, tożsamość obciążeń (również agentów).

### Ocena znaczenia dla rynku pracy

<div class="small">

| Trend | Wpływ na moją rolę | Horyzont | Wniosek dla planu |
|---|---|---|---|
| T1. Agenci AI | bardzo wysoki | 1–3 lata | uczyć się projektować środowisko agentów, a nie konkurować z nimi w rutynie |
| T2. Platform engineering | bardzo wysoki | już teraz | Kubernetes, GitOps i obserwowalność w pierwszym roku |
| T3. Infrastruktura AI | wysoki | 3–10 lat | GPU i serwowanie modeli w horyzoncie 3 lat |
| T4. Koszt i energia | średni → wysoki | 3–10 lat | FinOps i efektywność jako specjalizacja seniorska |
| T5. Suwerenność | średni → wysoki | 3–10 lat | utrzymać przewagę w Linuksie, sieciach i on-premise |
| T6. Bezpieczeństwo | wysoki | 1–3 lata | CKS i bezpieczeństwo łańcucha dostaw |

</div>

Rynek potwierdza ten kierunek, ale też pokazuje, że wejście będzie trudne. Według No Fluff Jobs widełki administratorów systemów spadły w 2025 r. o 6–8%, a DevOps i Security wzrosły dwucyfrowo [13]. Rynek nagradza więc automatyzację i bezpieczeństwo, a nie samo „utrzymanie serwerów”. W ankiecie Bulldogjob 76% osób z obszaru administracji i DevOps pracuje z Kubernetesem, a 87% z Dockerem [15]. Oferty juniorskie to tylko 4,8% ogłoszeń IT w I połowie 2026 r. (ok. 12% w latach 2021–2022). Junior DevOps Engineer jest drugim najczęściej publikowanym stanowiskiem juniorskim, ale na jedno ogłoszenie przypada ok. 124 CV [14]. WEF szacuje, że do 2030 r. zmieni się 39% obecnie wymaganych umiejętności [7].

## 2. Kierunek kariery

### Docelowa rola i uzasadnienie

**Platform Engineer / SRE** buduje i utrzymuje platformę, na której inni wdrażają oprogramowanie: klastry, CI/CD, obserwowalność, sieci i bezpieczeństwo. Mierzy niezawodność (SLO), automatyzuje pracę ręczną i reaguje na incydenty [16, 17]. Wybieram tę rolę, bo najbardziej interesują mnie Linux, sieci i to, co dzieje się „pod” aplikacją. Od kilku lat robię to po godzinach. Programowanie aplikacji (web, a w ramach laboratorium także iOS w projekcie zmykamy.pl) traktuję jako atut, bo dzięki niemu rozumiem potrzeby zespołów, które z platformy korzystają.

### Obecne umiejętności (XII 2026)

<div class="small">

| Obszar | Co umiem i skąd to wiadomo |
|---|---|
| Linux i systemy | Administracja serwerami Fedora i Debian od 4 lat, codzienna praca na Arch i macOS; kursy Systemy operacyjne, Architektura komputerów, Zarządzanie serwerami Linux |
| Infrastruktura jako kod | Prywatny klaster Proxmox w dwóch lokalizacjach (Gliwice i Wrocław) połączonych WireGuardem, z Raspberry Pi jako urządzeniem kworum; maszyny i DNS w OpenTofu, konfiguracja w Ansible |
| Kontenery i GitOps | Ok. 20 usług w Dockerze w kontenerach LXC, wdrażanych przez GitOps (doco-cd) z sekretami w SOPS; obrazy przypięte po digeście, Renovate, skanowanie sekretów w pre-commit i CI |
| CI/CD | Złożone pipeline'y GitHub Actions; własny serwer Forgejo z własnymi obrazami runnerów |
| Monitoring | Prometheus, Blackbox Exporter i Grafana; własna publiczna strona statusu (Beacon) budowana z wyników Prometheusa |
| Programowanie niskopoziomowe | Powłoka POSIX w C (kash), narzędzia w Ruście (grepcal) |
| Chmura i bazy danych | Azure Blob Storage (74% mniej kosztów przechowywania po zmianie wzorca wysyłki plików), optymalizacja zapytań PostgreSQL (12× szybsze ładowanie stron) |
| Aplikacje | Full-stack w Alergeek Ventures od IX 2025 (Elixir/Phoenix, Django, Next.js, asystent LLM dla branży finansowej), wcześniej zlecenia freelance i staż |
| Kompetencje miękkie | Prezes zarządu KN Solvro od IV 2026 (największa studencka organizacja IT w Polsce), wcześniej Frontend Tech Lead panelu administracyjnego aplikacji ToPWR (ponad 10 000 użytkowników); angielski i polski na poziomie natywnym, niemiecki B1 |

</div>

### Wymagane kompetencje i luki

<div class="small">

| Kompetencja wymagana w roli [16, 17] | Stan obecny | Luka i sposób jej uzupełnienia |
|---|---|---|
| Kubernetes produkcyjnie | tylko Docker Compose | **duża:** CKA, migracja homelaba na Kubernetesa |
| Go, język ekosystemu cloud native | brak | **duża:** własny operator Kubernetesa |
| Obserwowalność (OpenTelemetry, SLO, śledzenie) | metryki i sondy | **średnia:** OpenTelemetry i SLO w homelabie, praca inżynierska z eBPF |
| Eksploatacja na dużą skalę: dyżury, incydenty, postmortemy | brak doświadczenia zespołowego | **duża:** staż lub etat w zespole platformy/SRE |
| Chmura publiczna na dużą skalę | wycinek Azure | **średnia:** certyfikat chmurowy po zdobyciu praktyki |
| Bezpieczeństwo platformy (supply chain, zero trust) | podstawy (SOPS, digesty, skan sekretów) | **średnia:** CKS, podpisywanie artefaktów |
| Sieci i systemy rozproszone | WireGuard, DNS, reverse proxy | **średnia:** studia II stopnia, RHCSA, kontrybucje open source |
| Infrastruktura AI (GPU, serwowanie modeli) | brak | **duża, ale późniejsza:** horyzont 3 lat |

</div>

## 3. Ścieżka rozwoju zawodowego i edukacyjnego

<!-- include-roadmap -->

### Najbliższy rok (I–XII 2027)

<div class="small">

| Działanie | Termin | Weryfikacja |
|---|---|---|
| Certyfikat **CKA** (Certified Kubernetes Administrator, egzamin 445 USD [11]): kurs, ćwiczenia w klastrze w homelabie, egzaminy próbne | VI 2027 | numer certyfikatu weryfikowalny na stronie Linux Foundation; wcześniej ≥ 80% w egzaminie próbnym |
| **Migracja homelaba na Kubernetesa**: Talos Linux na Proxmoxie, GitOps (Flux lub Argo CD), OpenTelemetry, SLO dla usług publicznych | IX 2027 | ≥ 80% usług działa w klastrze; dostępność ≥ 99,5% przez 3 kolejne miesiące widoczna na stronie statusu; decyzje opisane w ADR w publicznym repozytorium |
| **Praca inżynierska z infrastruktury**: obserwowalność sieci w Kubernetesie z użyciem eBPF i eksport do OpenTelemetry | temat III 2027, prototyp XII 2027 | temat zatwierdzony przez promotora; działający prototyp; ≥ 3 rozdziały oddane do recenzji |
| **Go w praktyce**: własny operator Kubernetesa (np. kopie zapasowe wolumenów albo rekordy DNS) | XII 2027 | wydanie v1.0 z testami e2e w klastrze kind uruchamianymi w CI |
| **Zmiana profilu pracy w Alergeek Ventures** na infrastrukturę: CI/CD, IaC, monitoring jednego produktu | IX 2027 | ≥ 50% zamkniętych zadań w kwartale dotyczy infrastruktury; runbook i dashboard SLO w użyciu |
| **Staż lub projekt w zespole platformy/SRE** w większej firmie | VII–IX 2027 | podpisana umowa; po stażu referencja i opis projektu w portfolio |
| **Dwa warsztaty z Linuksa i Kubernetesa** dla członków KN Solvro | do XII 2027 | ≥ 20 uczestników łącznie; materiały opublikowane w repozytorium koła |

</div>

### Do 3 lat (2028–2029)

<div class="small">

| Działanie | Termin | Weryfikacja |
|---|---|---|
| **Obrona pracy inżynierskiej**, potem **studia II stopnia** z naciskiem na systemy rozproszone i bezpieczeństwo | II 2028 / od X 2028 | dyplom inżyniera; zaliczone kolejne semestry; temat pracy magisterskiej z infrastruktury |
| **Etat jako Platform Engineer / SRE** (junior → mid) z udziałem w dyżurach | od 2028 | umowa; po roku udział w rotacji on-call i ≥ 3 postmortemy, których jestem autorem |
| **Odpowiedzialność za komponent platformy** (CI, klastry albo obserwowalność) | 2029 | komponent ma moje SLO i roadmapę; awans na poziom mid w ocenie rocznej |
| **Certyfikaty: RHCSA i CKS**, potem jeden certyfikat chmurowy (Azure AZ-104 albo AWS) | 2028 / 2029 | trzy ważne certyfikaty z numerami do weryfikacji |
| **Kontrybucje open source** do projektów CNCF lub ekosystemu Linuksa (np. Talos, Flux, Prometheus, Forgejo) | 2028–2029 | ≥ 5 scalonych pull requestów z linkami |
| **Infrastruktura AI w praktyce**: serwowanie modelu open-weight (vLLM lub KServe) na GPU w klastrze | 2029 | wdrożenie z pomiarem p95 opóźnienia, wykorzystania GPU i kosztu na 1000 tokenów |
| **Wystąpienie** na meetupie lub konferencji krajowej | 2029 | nagranie lub agenda wydarzenia |

</div>

### Do 10 lat (2030–2036)

<div class="small">

| Działanie | Termin | Weryfikacja |
|---|---|---|
| **Awans na ścieżce eksperckiej**: Senior Platform Engineer / SRE → Staff Engineer → Principal Platform Engineer albo Head of Platform | 2031 / 2033 / 2036 | stanowisko; zakres: platforma, z której korzysta ≥ 20 zespołów; autorstwo dokumentów architektonicznych przyjętych w firmie |
| **Dyplom magisterski**, a w 2031 r. decyzja o doktoracie wdrożeniowym | VII 2030 / 2031 | dyplom; decyzja zapisana w corocznym przeglądzie planu; przy doktoracie ≥ 2 publikacje |
| **Specjalizacja ekspercka**: systemy rozproszone, jądro Linuksa i eBPF, infrastruktura AI, FinOps | 2030–2036 | prowadzone projekty, w których mierzalnie obniżyłem koszt albo poprawiłem niezawodność (np. −20% kosztu infrastruktury) |
| **Rola w open source**: maintainer projektu albo stały kontrybutor | od 2032 | wpis w pliku MAINTAINERS/OWNERS projektu |
| **Wystąpienie na konferencji międzynarodowej** (KubeCon, FOSDEM albo Linux Plumbers) | od 2034 | przyjęte zgłoszenie (CFP) |
| **Rozwój ludzi**: mentoring, a przed wyborem ścieżki menedżerskiej 12 miesięcy w roli lidera zespołu | 2031–2036 | ≥ 3 osoby, które mentorowałem, awansowały; świadoma decyzja ekspert czy menedżer |

</div>

Każdego grudnia porównuję plan z nowym wydaniem Radaru i Mapy Trendów, zapisuję, co się udało, i przesuwam albo usuwam działania, które straciły sens.

## 4. Refleksja i ocena ryzyka

**Dlaczego ta ścieżka ma przyszłość?** Każda nowa warstwa abstrakcji, od chmury przez Kubernetesa po agentów AI, zwiększa ilość infrastruktury, którą ktoś musi zaprojektować, zabezpieczyć i opłacić. Pokazują to wszystkie źródła: 90% organizacji ma platformę wewnętrzną [6], Kubernetes stał się podstawą inferencji [4], koszt energii i sprzętu rośnie [3, 9], a regulacje nakładają nowe obowiązki [10]. Wraz z liczbą kodu generowanego przez AI rośnie też liczba wdrożeń. DORA zauważa, że AI zwiększa przepustowość dostarczania, ale też niestabilność [6]. To ten sam problem, który rozwiązuje SRE.

**Jak AI zmieni tę rolę?** Zmieni się przede wszystkim proporcja pracy. Pisanie konfiguracji, szablonów i prostych skryptów oraz pierwszą diagnozę incydentu coraz częściej wykona agent (AWS DevOps Agent, agenci z dostępem do danych z produkcji [1]). Więcej czasu zajmą: projektowanie granic, w których agent może działać (izolacja, uprawnienia, tożsamość), weryfikacja jego zmian, nadzór nad kosztem i niezawodnością oraz odpowiedzialność za decyzje. Radar ostrzega przed „teatrem człowieka w pętli” (*human-in-the-loop theater*), czyli formalnym zatwierdzaniem zmian bez rzeczywistej kontroli [1]. Inżynier będzie potrzebny po to, żeby ta kontrola była prawdziwa. AI przyda się do szkiców konfiguracji, przeszukiwania logów, streszczania incydentów i nauki nowego narzędzia. Każdą zmianę trzeba jednak sprawdzić samemu, bo w infrastrukturze błąd od razu uderza w produkcję.

**Co straci, a co zyska na znaczeniu?** Straci: ręczne „klikanie” serwerów, znajomość pojedynczego narzędzia bez zrozumienia, co robi pod spodem, i pisanie boilerplate'u (YAML, proste skrypty Bash). Widać to już w płacach: administracja systemami tanieje, DevOps i bezpieczeństwo drożeją [13]. Zyska: rozumienie systemu od jądra i sieci po aplikację, projektowanie niezawodności (SLO, budżety błędów), bezpieczeństwo, ekonomia infrastruktury (FinOps, energia) oraz umiejętności, których nie da się zautomatyzować: komunikacja przy incydencie, decyzje przy niepełnej wiedzy, uczenie innych.

**Co zrobię, jeśli specjalizacja się zmieni?** Plan opiera się na fundamentach, które przetrwały już kilka zmian narzędzi: Linux, sieci, systemy rozproszone i bezpieczeństwo. Kubernetes może zostać zastąpiony, ale zrozumienie, jak działa harmonogramowanie, izolacja i konsensus, przeniesie się na każdego następcę. Mam też przygotowane dwie ścieżki odwrotu: **(1)** inżynieria bezpieczeństwa infrastruktury (T6), do której prowadzi CKS i doświadczenie z łańcuchem dostaw; **(2)** infrastruktura AI (T3), jeśli to tam przeniesie się większość pracy. Doświadczenie full-stack pozwala w razie potrzeby wrócić do roli *product engineer* po stronie aplikacji.

<div class="small keep">

| Ryzyko | Prawdopodobieństwo | Reakcja |
|---|---|---|
| Mało ofert juniorskich i duża konkurencja (≈ 124 CV na ofertę Junior DevOps [14]) | wysokie | wejście przez obecnego pracodawcę i staż; publiczne portfolio (homelab, operator, praca inżynierska) zamiast samego CV |
| Przeciążenie: studia, praca i kadencja w KN Solvro jednocześnie | wysokie | kwartalne priorytety; certyfikaty przesuwane najpierw, praca inżynierska nigdy; po kadencji w zarządzie więcej czasu na open source |
| AI automatyzuje rutynę szybciej, niż zakładam | średnie | przyspieszenie T1 i T6: budowa środowisk dla agentów i ich zabezpieczanie |
| Zmiana dominującej technologii (np. odejście od Kubernetesa) | niskie w 3 lata, średnie w 10 lat | nacisk na fundamenty; coroczny przegląd planu względem Radaru |
| Brak dostępu do GPU i sprzętu do nauki infrastruktury AI | średnie | wynajem GPU na godziny; projekty w pracy; tańsze, mniejsze modele (*small language models* [1]) |

</div>

## Wykaz źródeł

<div class="refs">

1. Thoughtworks, *Technology Radar vol. 35*, XI 2026: [PDF](https://www.thoughtworks.com/content/dam/thoughtworks/documents/radar/2026/11/tr_technology_radar_vol_35_en.pdf), [thoughtworks.com/radar](https://www.thoughtworks.com/radar). Cytowane blipy: [agent sandboxing](https://www.thoughtworks.com/radar/techniques/agent-sandboxing), [path-to-production mapping](https://www.thoughtworks.com/radar/techniques/path-to-production-mapping), [post-quantum cryptography](https://www.thoughtworks.com/radar/techniques/post-quantum-cryptography), [threat modeling](https://www.thoughtworks.com/radar/techniques/threat-modeling), [managed agents runtime](https://www.thoughtworks.com/radar/techniques/managed-agents-runtime), [open-weight models](https://www.thoughtworks.com/radar/techniques/open-weight-models), [small language models](https://www.thoughtworks.com/radar/techniques/small-language-models), [production-aware coding agents](https://www.thoughtworks.com/radar/techniques/production-aware-coding-agents), [human-in-the-loop theater](https://www.thoughtworks.com/radar/techniques/human-in-the-loop-theater), [VictoriaMetrics](https://www.thoughtworks.com/radar/platforms/victoriametrics), [KServe](https://www.thoughtworks.com/radar/platforms/kserve), [Talos Linux](https://www.thoughtworks.com/radar/platforms/talos-linux), [vCluster](https://www.thoughtworks.com/radar/platforms/vcluster), [AWS DevOps Agent](https://www.thoughtworks.com/radar/platforms/aws-devops-agent), [KAITO](https://www.thoughtworks.com/radar/platforms/kaito), [llm-d](https://www.thoughtworks.com/radar/platforms/llm-d), [Netris](https://www.thoughtworks.com/radar/platforms/netris), [VAST DataStore](https://www.thoughtworks.com/radar/platforms/vast-datastore), [zizmor](https://www.thoughtworks.com/radar/tools/zizmor), [Safe Chain](https://www.thoughtworks.com/radar/tools/safe-chain); z wcześniejszych wydań: [platform engineering product teams](https://www.thoughtworks.com/radar/techniques/platform-engineering-product-teams), [OpenTelemetry](https://www.thoughtworks.com/radar/platforms/opentelemetry), [SBOM](https://www.thoughtworks.com/radar/techniques/software-bill-of-materials), [eBPF](https://www.thoughtworks.com/radar/platforms/ebpf).
2. Thoughtworks, *Technology Radar vol. 34*, IV 2026: [PDF](https://www.thoughtworks.com/content/dam/thoughtworks/documents/radar/2026/04/tr_technology_radar_vol_34_en_1.pdf). Blipy: [DORA metrics](https://www.thoughtworks.com/radar/techniques/dora-metrics), [zero trust architecture](https://www.thoughtworks.com/radar/techniques/zero-trust-architecture), [OptScale](https://www.thoughtworks.com/radar/platforms/optscale).
3. infuture.institute, *Mapa Trendów, edycja 2026* (premiera 5 XI 2026): [mapa.infuture.institute](https://mapa.infuture.institute/), [metodologia TMI](https://mapa.infuture.institute/metodologia-tmi); omówienie edycji: [gospodarka.pomorskie.eu](https://gospodarka.pomorskie.eu/nowa-mapa-trendow-juz-jest-pomaga-jak-lepiej-rozumiec-zmieniajacy-sie-swiat/).
4. CNCF, *Annual Cloud Native Survey 2025*, I 2026: [raport](https://www.cncf.io/reports/the-cncf-annual-survey-2025/), [komunikat](https://www.cncf.io/announcements/2026/01/20/kubernetes-established-as-the-de-facto-operating-system-for-ai-as-production-use-hits-82-in-2025/).
5. Stack Overflow, *Developer Survey 2026*: [wyniki](https://stackoverflow.blog/2026/10/06/the-results-of-the-2026-developer-survey-are-here/), [technologie](https://survey.stackoverflow.co/2026/technology).
6. Google Cloud / DORA, *2025 State of AI-assisted Software Development*: [dora.dev](https://dora.dev/dora-report-2025/), [PDF](https://services.google.com/fh/files/misc/2025_state_of_ai_assisted_software_development.pdf).
7. World Economic Forum, *Future of Jobs Report 2025*: [PDF](https://reports.weforum.org/docs/WEF_Future_of_Jobs_Report_2025.pdf).
8. Gartner, *Top Strategic Technology Trends for 2026* (20 X 2025): [komunikat](https://www.gartner.com/en/newsroom/press-releases/2025-10-20-gartner-identifies-the-top-strategic-technology-trends-for-2026); *for 2027* (20 X 2026): [komunikat](https://www.gartner.com/en/newsroom/press-releases/2026-10-20-gartner-identifies-the-top-strategic-technology-trends-for-2027), [omówienie Network World](https://www.networkworld.com/article/4238030/gartners-top-tech-trends-for-2027-expand-and-accelerate.html).
9. IEA, *Energy and AI*, IV 2025: [komunikat](https://www.iea.org/news/ai-is-set-to-drive-surging-electricity-demand-from-data-centres-while-offering-the-potential-to-transform-how-the-energy-sector-works), [rozdział o zapotrzebowaniu](https://www.iea.org/reports/energy-and-ai/energy-demand-from-ai).
10. Komisja Europejska, *Cyber Resilience Act: obowiązki zgłaszania*: [digital-strategy.ec.europa.eu](https://digital-strategy.ec.europa.eu/en/policies/cra-reporting).
11. Linux Foundation, *Certified Kubernetes Administrator (CKA)*: [training.linuxfoundation.org](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/).
12. Just Join IT, *Raport wynagrodzeń 2025/2026*: [raport](https://justjoin.it/raport-wynagrodzen/), [statystyki kategorii](https://justjoin.it/salary-report/category-statistics).
13. No Fluff Jobs, *IT Job Market in Poland 2025/2026*: [PDF](https://wp-insights.s3.eu-central-1.amazonaws.com/wp-content/uploads/2026/02/17082916/IT-Job-Market-in-Poland-20252026.pdf).
14. Just Join IT i RocketJobs, *Junior na rynku pracy 2026*: [rocketjobs.com](https://rocketjobs.com/raport-junior-2026/raport).
15. Bulldogjob, *Badanie Społeczności IT 2025: Admin i DevOps*: [bulldogjob.com](https://bulldogjob.com/it-report/2025/admin-devops).
16. CNCF TAG App Delivery, *Platforms White Paper*: [tag-app-delivery.cncf.io](https://tag-app-delivery.cncf.io/whitepapers/platforms/).
17. Google, *Site Reliability Engineering* (książka): [sre.google](https://sre.google/sre-book/table-of-contents/).

</div>
