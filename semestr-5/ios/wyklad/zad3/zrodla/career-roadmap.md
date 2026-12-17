<div class="header">
<h1>Strategia rozwoju zawodowego</h1>
<p>Konrad Guzek, Informatyka stosowana, Politechnika Wrocławska</p>
<p>Aplikacje mobilne na platformę iOS, wykład · grudzień 2026</p>
</div>

## 1. Analiza trendów technologicznych

Głównym źródłem jest Thoughtworks Technology Radar, wydanie 35 z listopada 2026 r. [1] oraz poprzednie, 34 z kwietnia [2]. Radar dzieli technologie na cztery pierścienie: Adopt, Trial, Assess i Caution. Drugim źródłem jest Mapa Trendów infuture.institute w edycji 2026 [3], w której każdy trend ma horyzont NOW, NEW albo NEXT. Uzupełniłem je danymi z ankiet i raportów rynkowych. Wybrałem pięć trendów, które moim zdaniem najmocniej wpłyną na pracę przy infrastrukturze IT.

### 1.1. Agenci AI w pracy inżyniera

Najważniejszy temat ostatniego Radaru to przygotowanie środowiska, w którym pracują agenci AI (harness engineering): kontekstu, uprawnień i zabezpieczeń. Izolowanie agentów (agent sandboxing) trafiło od razu do Adopt jako rozsądny domyślny wybór, a agenci z dostępem do danych z produkcji i AWS DevOps Agent, który analizuje przyczyny incydentów, są w Assess [1]. W ankiecie Stack Overflow 2026 z agentów programistycznych korzysta 66% programistów, a 20% używa AI przy wdrażaniu i utrzymaniu systemów produkcyjnych [5]. Na Mapie Trendów pasuje do tego Autonomizacja AI (NEXT) [3]. Dla rynku pracy oznacza to, że najprostsze zadania operacyjne będą coraz częściej wykonywane automatycznie. Rośnie za to zapotrzebowanie na ludzi, którzy potrafią takie środowiska zbudować i zabezpieczyć.

### 1.2. Platform engineering jako standard

Według raportu DORA 2025 platform engineering stosuje już 90% organizacji, a jakość wewnętrznej platformy wpływa na to, ile firma zyskuje na AI [6]. Ankieta CNCF pokazuje, że 82% użytkowników kontenerów używa Kubernetesa produkcyjnie (w 2023 r. było to 66%) [4]. W Radarze zespoły platformowe i OpenTelemetry są w Adopt, a metryki DORA wróciły do Adopt z komentarzem, że w czasach AI są ważniejsze niż wcześniej [2]. DevOps Engineer jest na liście najszybciej rosnących zawodów WEF [7], a w Polsce DevOps to czwarta kategoria ofert na Just Join IT ze wzrostem średniej oferty o 6,7% rok do roku [12].

### 1.3. Infrastruktura pod AI i jej koszt

Radar opisuje budowę „fabryk AI” i stwierdza, że ekonomia tokenów sprowadza się w końcu do ekonomii infrastruktury. W Trial jest KServe, a w Assess llm-d i KAITO, czyli narzędzia do uruchamiania modeli na Kubernetesie [1]. Z ankiety CNCF wynika, że 66% firm, które same hostują modele generatywne, robi to na Kubernetesie [4]. Ta infrastruktura dużo kosztuje. IEA szacuje, że zużycie prądu przez centra danych wzrośnie z ok. 415 TWh w 2024 r. do ok. 945 TWh w 2030 r. [9], a na Mapie Trendów są Rachunek za AI (NEXT) i Presja energetyczna (NOW) [3]. Powstaje nowa specjalizacja, ale sprzęt jest drogi i trudno się go nauczyć poza dużą firmą.

### 1.4. Suwerenność cyfrowa

Gartner przewiduje, że do 2030 r. ponad 75% firm z Europy i Bliskiego Wschodu przeniesie część obciążeń do rozwiązań ograniczających ryzyko geopolityczne, podczas gdy w 2025 r. było to mniej niż 5% [8]. Na Mapie Trendów są Suwerenność AI (NEW) i Deglobalizacja (NOW) [3]. Radar opisuje też uruchamianie otwartych modeli na własnej infrastrukturze, żeby nie zależeć od jednego dostawcy [1]. Wracają więc umiejętności, które w czasach przenoszenia wszystkiego do chmury publicznej były mniej cenione: serwery fizyczne, wirtualizacja, sieci i chmura hybrydowa.

### 1.5. Bezpieczeństwo łańcucha dostaw i regulacje

W Adopt są zero trust [2], modelowanie zagrożeń i kryptografia postkwantowa [1]. Radar opisuje też atak na repozytorium Trivy z 2026 r., przeprowadzony przez źle skonfigurowany workflow GitHub Actions [1]. Obowiązki zgłaszania podatności z Cyber Resilience Act obowiązują od 11 września 2026 r., a reszta wymagań od 11 grudnia 2027 r. [10]. WEF wskazuje sieci i cyberbezpieczeństwo jako drugą najszybciej rosnącą grupę umiejętności do 2030 r. [7].

### 1.6. Ocena znaczenia dla rynku pracy

| Trend | Szanse | Zagrożenia | Wymagane kompetencje |
|---|---|---|---|
| Agenci AI | budowa bezpiecznych środowisk dla agentów to praca dla zespołów platformowych | najprostsze zadania znikają, mniej miejsc dla juniorów | izolacja procesów, uprawnienia, weryfikacja zmian |
| Platform engineering | stały popyt, rosnące płace | szybka wymiana narzędzi | Kubernetes, GitOps, IaC, obserwowalność |
| Infrastruktura AI | nowa, dobrze płatna specjalizacja | drogi sprzęt, niedojrzałe narzędzia | GPU, serwowanie modeli, FinOps |
| Suwerenność cyfrowa | popyt na on-premise i chmurę hybrydową | rozdrobnienie rynku | Linux, sieci, wirtualizacja |
| Bezpieczeństwo i regulacje | mało osób zna jednocześnie infrastrukturę i przepisy | odpowiedzialność przy incydentach | supply chain, sekrety, zero trust |

Dane z polskiego rynku potwierdzają ten kierunek. W 2025 r. widełki administratorów systemów spadły o 6–8%, a w DevOps i bezpieczeństwie wzrosły [13]. Rynek płaci więc za automatyzację, a nie za samo utrzymanie serwerów. Wejście na rynek będzie jednak trudne: oferty juniorskie to 4,8% ogłoszeń IT w pierwszej połowie 2026 r., a na jedną ofertę Junior DevOps przypada średnio ok. 124 CV [14].

## 2. Kierunek kariery

Moja docelowa rola to Platform Engineer / Site Reliability Engineer, a za 10 lat Principal Platform Engineer albo Head of Platform. Taka osoba buduje i utrzymuje platformę, na której inne zespoły wdrażają oprogramowanie: klastry, CI/CD, monitoring, sieci i zabezpieczenia. Odpowiada też za niezawodność i reaguje na awarie [15, 16]. Najbardziej interesuje mnie Linux i to, co dzieje się pod aplikacją, a trendy z rozdziału 1 wskazują, że ta warstwa zyska na znaczeniu.

Obecnie pracuję jako full-stack developer w Alergeek Ventures i jestem prezesem KN Solvro. Od czterech lat administruję serwerami z Fedorą i Debianem. Prywatnie utrzymuję klaster Proxmox w dwóch lokalizacjach połączonych WireGuardem. Maszyny i DNS zakładam w nim przez OpenTofu, a konfigurację robię w Ansible. Około 20 usług wdraża się automatycznie z repozytorium (GitOps), a monitoruję je w Prometheusie i Grafanie. Napisałem też prostą powłokę w C i kilka narzędzi w Ruście. Z pracy znam Azure i optymalizację PostgreSQL, a z koła naukowego prowadzenie zespołu.

| Kompetencja wymagana w roli | Stan obecny | Luka |
|---|---|---|
| Kubernetes w produkcji | tylko Docker Compose | duża |
| Go (język większości narzędzi cloud native) | nie znam | duża |
| Dyżury, obsługa incydentów, postmortemy | brak doświadczenia w zespole | duża |
| Obserwowalność (OpenTelemetry, SLO) | metryki i proste sondy | średnia |
| Bezpieczeństwo platformy | podstawy: szyfrowane sekrety, skanowanie | średnia |
| Infrastruktura AI (GPU, serwowanie modeli) | brak | duża, ale na później |

## 3. Ścieżka rozwoju

<figure>
<img src="roadmap.svg" alt="Mapa drogowa">
<figcaption>Rysunek 1. Mapa drogowa na lata 2027–2036</figcaption>
</figure>

### Najbliższy rok (2027)

| Działanie | Termin | Weryfikacja |
|---|---|---|
| Certyfikat CKA (Certified Kubernetes Administrator) [11] | VI 2027 | zdany egzamin, numer certyfikatu |
| Przeniesienie homelaba z Docker Compose na Kubernetesa z GitOps i OpenTelemetry; operator Kubernetesa napisany w Go | IX–XII 2027 | co najmniej 80% usług w klastrze, dostępność 99,5% przez 3 miesiące, publiczne repozytorium |
| Praca inżynierska o monitorowaniu sieci w Kubernetesie z użyciem eBPF | temat III 2027, prototyp XII 2027 | zatwierdzony temat, działający prototyp |
| Staż lub praca przy infrastrukturze (CI/CD, IaC, monitoring) | VII–IX 2027 | umowa i opis projektu w portfolio |

### Do 3 lat (2028–2029)

| Działanie | Termin | Weryfikacja |
|---|---|---|
| Obrona pracy inżynierskiej i studia II stopnia | II 2028, od X 2028 | dyplom, zaliczone semestry |
| Pierwszy etat jako Platform Engineer lub SRE, z udziałem w dyżurach | 2028 | umowa; po roku co najmniej 3 postmortemy, których jestem autorem |
| Certyfikaty CKS i RHCSA | do końca 2029 | numery certyfikatów |
| Kontrybucje do projektów open source z ekosystemu CNCF lub Linuksa | 2029 | co najmniej 5 scalonych pull requestów |

### Do 10 lat (2030–2036)

| Działanie | Termin | Weryfikacja |
|---|---|---|
| Awans: Senior (2031), Staff Engineer (2033), Principal Platform Engineer lub Head of Platform (2036) | 2031–2036 | stanowisko i zakres odpowiedzialności, np. platforma dla co najmniej 20 zespołów |
| Dyplom magisterski i decyzja, czy robić doktorat wdrożeniowy | 2030–2031 | dyplom, podjęta decyzja |
| Specjalizacja w systemach rozproszonych i infrastrukturze AI | 2030–2036 | projekty z mierzalnym efektem, np. obniżenie kosztu infrastruktury o 20% |
| Wystąpienie na konferencji międzynarodowej (KubeCon, FOSDEM) | do 2036 | przyjęte zgłoszenie |

Plan będę przeglądał raz w roku, po wydaniu nowego Radaru, i poprawiał terminy, które okażą się nierealne.

## 4. Refleksja i ocena ryzyka

### Dlaczego ta ścieżka ma przyszłość?

Każda nowa warstwa, od chmury przez Kubernetesa po agentów AI, oznacza więcej infrastruktury, którą ktoś musi zaprojektować, zabezpieczyć i opłacić. Platformy ma już 90% firm [6], modele coraz częściej działają na Kubernetesie [4], a koszty energii i regulacje rosną [9, 10]. AI zwiększa też liczbę wdrożeń. DORA zauważa, że przyspiesza dostarczanie, ale jednocześnie pogarsza stabilność [6], a to jest dokładnie ten problem, którym zajmuje się SRE.

### W jaki sposób AI może zmienić tę rolę?

Pisanie konfiguracji, prostych skryptów i pierwszą analizę alertu coraz częściej przejmie agent. Więcej czasu będzie zajmować ustalanie, co agent może zrobić, sprawdzanie jego zmian oraz odpowiedzialność za koszt i niezawodność. Radar ostrzega przed sytuacją, w której człowiek zatwierdza zmiany tylko formalnie, bo nie nadąża ich przeglądać [1]. W infrastrukturze błąd od razu trafia na produkcję, więc ta kontrola musi być prawdziwa.

### Jakie umiejętności stracą, a jakie zyskają na znaczeniu?

Na znaczeniu straci ręczna administracja serwerami, pisanie powtarzalnych plików YAML i znajomość jednego narzędzia bez rozumienia, jak działa pod spodem. Zyska rozumienie systemu od jądra i sieci aż po aplikację, projektowanie niezawodności, bezpieczeństwo i liczenie kosztów. Zyskają też umiejętności, których nie da się łatwo zautomatyzować: komunikacja podczas awarii i podejmowanie decyzji przy niepełnej wiedzy.

### Co zrobię, jeśli specjalizacja się zmieni?

Opieram plan na podstawach, które przetrwały już kilka zmian narzędzi: Linuksie, sieciach, systemach rozproszonych i bezpieczeństwie. Jeśli Kubernetes zostanie czymś zastąpiony, ta wiedza nadal się przyda. Gdyby praca przesunęła się w stronę bezpieczeństwa albo infrastruktury AI, mogę skręcić w jedną z tych stron, bo obie są już w planie. Doświadczenie full-stack pozwala mi w razie potrzeby wrócić do pracy przy aplikacjach. Największe ryzyka na najbliższe lata to mała liczba ofert dla juniorów i brak czasu przy jednoczesnych studiach, pracy i działalności w kole. Dlatego chcę wejść do branży przez obecną pracę i staż, a zamiast samego CV pokazywać publiczne projekty.

## Źródła

<div class="zrodla" markdown="1">

1. Thoughtworks, Technology Radar, vol. 35, listopad 2026. <https://www.thoughtworks.com/radar>
2. Thoughtworks, Technology Radar, vol. 34, kwiecień 2026. <https://www.thoughtworks.com/content/dam/thoughtworks/documents/radar/2026/04/tr_technology_radar_vol_34_en_1.pdf>
3. infuture.institute, Mapa Trendów, edycja 2026. <https://mapa.infuture.institute/>
4. CNCF, Annual Cloud Native Survey 2025. <https://www.cncf.io/reports/the-cncf-annual-survey-2025/>
5. Stack Overflow, Developer Survey 2026. <https://stackoverflow.blog/2026/10/06/the-results-of-the-2026-developer-survey-are-here/>
6. DORA, State of AI-assisted Software Development 2025. <https://dora.dev/dora-report-2025/>
7. World Economic Forum, Future of Jobs Report 2025. <https://www.weforum.org/publications/the-future-of-jobs-report-2025/>
8. Gartner, Top Strategic Technology Trends for 2026. <https://www.gartner.com/en/newsroom/press-releases/2025-10-20-gartner-identifies-the-top-strategic-technology-trends-for-2026>
9. IEA, Energy and AI, 2025. <https://www.iea.org/reports/energy-and-ai/energy-demand-from-ai>
10. Komisja Europejska, Cyber Resilience Act: reporting obligations. <https://digital-strategy.ec.europa.eu/en/policies/cra-reporting>
11. Linux Foundation, Certified Kubernetes Administrator. <https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/>
12. Just Join IT, Raport wynagrodzeń 2025/2026. <https://justjoin.it/raport-wynagrodzen/>
13. No Fluff Jobs, IT Job Market in Poland 2025/2026. <https://wp-insights.s3.eu-central-1.amazonaws.com/wp-content/uploads/2026/02/17082916/IT-Job-Market-in-Poland-20252026.pdf>
14. Just Join IT, RocketJobs, Junior na rynku pracy 2026. <https://rocketjobs.com/raport-junior-2026/raport>
15. CNCF TAG App Delivery, Platforms White Paper. <https://tag-app-delivery.cncf.io/whitepapers/platforms/>
16. Google, Site Reliability Engineering. <https://sre.google/sre-book/table-of-contents/>

</div>
