# Dziennik postępu: Tempo

Po każdej sesji dopisz wpis na górze listy.

## Szablon wpisu

### [data] Etap [numer]: [nazwa]
- **Zrobione:**
- **Działa / sprawdzone:**
- **Problemy:**
- **Nowe pomysły (przenieść do "NIE robimy teraz"):**
- **Następny krok:**

---

## Wpisy

### 2026-11-02 Punkt 1: tryb pełnoekranowy
- **Zrobione:** `Platform/FullscreenWindowController.swift` (okno borderless nad paskiem menu, Spacja i Esc przez lokalny monitor klawiszy), `Views/FullscreenView.swift` i `Views/FullscreenTheme.swift` (Onyx, Gold, Midnight, wybór kropkami, zapis w `fullscreenTheme`), `TimerEngine.togglePlayPause()`. Wejście: przycisk w prawym górnym rogu okienka (po najechaniu) albo `Full Screen` w menu `...`. Na koniec odliczania w pełnym ekranie panel z paska się nie otwiera.
- **Działa / sprawdzone:** `xcodebuild test` przechodzi (112 przebiegów testowych), w tym kontrast stylów, klawisze, okno na cały ekran, render widoku w każdym stylu. Wygląd i klawisze do sprawdzenia w Xcode (Cmd+R).
- **Problemy:** brak.
- **Następny krok:** wdrożenie v1.0.5 do /Applications.

### 2026-11-02 Punkty 2 i 3: tytuł w panelu, wybór dźwięku alarmu
- **Punkt 2 (tytuł):** tytuł zadania w panelu ma 17 pt (po poprawce, najpierw było 20) (przyciski 15 pt), stałe w `Views/PanelMetrics.swift`. Dłuższe tytuły obcina się kropkami. Tytuł w pływającym okienku bez zmian.
- **Punkt 3 (dźwięk):** w ustawieniach jest `Alarm Sound:` z czterema opcjami: Beep (nasze generowane pikanie, domyślny) oraz Tink, Glass i Hero z biblioteki Apple (`/System/Library/Sounds`, dostępnych jest 14). Po wybraniu gra jednorazowy podgląd. Dźwięki Apple są krótkie, więc na koniec odliczania powtarzam je z przerwą 0,5 s do kliknięcia albo do 5 sekund (autowyciszenie), a Beep gra w pętli, bo ma ciszę w samym pliku. Zapis w `alarmSound`, nieznana wartość wraca do Beep. Kod: `Platform/AlarmSound.swift`, `Platform/AlarmPlayer.swift`.
- **Działa / sprawdzone:** 95 testów zielonych dwa razy z rzędu (katalog dźwięków, wczytywanie każdego, zapis i powrót do Beep, odtwarzanie i zatrzymanie przy wyciszonej głośności testu). Jeden test padał przez wspólny odtwarzacz używany równolegle z innym testem, naprawiony własnym egzemplarzem odtwarzacza w teście.
- **Nie potwierdzone:** jak dźwięki brzmią i jak wygląda lista wyboru w ustawieniach (na słuch i na oko).
- **Następny krok:** punkt 1 (pełny ekran), potem Release i podmiana kopii.

### 2026-10-30 Ikona w powiadomieniach: naprawione
- **Zrobione:** zastępcza ikona w powiadomieniach znikała przez pamięć ikon systemu, nie przez aplikację. Ikona w paczce była poprawna (system rysował ją prawidłowo, 32 warianty rozmiarów). Kolejne kroki: wyczyszczenie rejestracji (jedna zamiast czterech), restart `usernoted` i `NotificationCenter`, dotknięcie i ponowna rejestracja paczki. Nie pomogły. Pomogło dopiero wyczyszczenie systemowej pamięci ikon komendami `sudo` (wykonał Użytkownik) i restart Maca, czego procesów ikon (`iconservicesd`, działa z uprawnieniami administratora) nie dało się odświeżyć bez uprawnień. Użytkownik potwierdził, że wszystko działa.
- **Przy restarcie Maca:** Tempo wstało samo z `/Applications` (niski numer procesu, wpis startu przy logowaniu zadziałał po restarcie).
- **Lekcja:** zastępcza ikona w powiadomieniach przy poprawnej ikonie w Finderze to pamięć ikon, a nie plik. Procedura naprawy jest w README (sekcja Ikona).
- **Nie zrobione:** jedyny otwarty punkt planu to "dzień normalnego używania i zapisanie błędów" (zwykłe używanie). Plik `Tempo prezentacja produktu.pdf` leży w folderze nieśledzony.
- **Następny krok:** zwykłe używanie, błędy wpisywać tutaj, potem wnioski z `docs/podsumowanie.md` do systemu stylów i planowanie wersji na iPhone'a (`docs/iphone-lista.md`).
### 2026-10-30 Wdrożenie: identyfikator Debug, rozciąganie za róg
- **Zrobione:** po zamknięciu działającej kopii podmieniłem `/Applications/Tempo.app` na Release z oboma zmianami (osobny identyfikator Debug, rozciąganie okienka za róg). Podpis poprawny, plik identyczny z buildem, uruchomiona jedna kopia, wpis startu przy logowaniu nadal wskazuje `/Applications/Tempo.app` (jeden, włączony).
- **Wykryte przy okazji:** każda budowa Release rejestruje w systemie świeżą kopię z DerivedData pod głównym identyfikatorem (`RegisterWithLaunchServices`), czyli znów dwie rejestracje tej samej aplikacji, jak przed naprawą ikony. Wyrejestrowałem ją (`lsregister -u`), teraz są dwie rejestracje z różnymi identyfikatorami: Debug (`.debug`) i zainstalowana. Krok jest dopisany do README, trzeba go powtarzać po każdej budowie Release.
- **Nie potwierdzone:** czy ikona pojawia się w nowych powiadomieniach (timer na 1 minutę po uruchomieniu), prawdziwe przeciąganie okienka za róg i wygląd kursora.
- **Następny krok:** Twoje oględziny. Jeśli ikona w powiadomieniach nadal jest zastępcza, wyczyścić pamięć podręczną ikon (wymaga uprawnień administratora, zrobisz to sam).
### 2026-10-30 Rozciąganie okienka za róg
- **Zmiana na prośbę:** okienko pływające można rozciągać, łapiąc za róg i przeciągając, bez wchodzenia do ustawień. Proporcje są stałe, skala to ten sam współczynnik co suwak i szczypanie (60% do 300%, zapis w `floatingWindowScale`). Róg przeciwległy do chwyconego zostaje na miejscu. Liczy się dłuższy ruch (poziomy albo pionowy), więc działa przeciąganie po przekątnej i w jedną stronę. Kursor nad rogiem zmienia się na strzałkę zmiany rozmiaru.
- **Jak:** `FloatingResize` i `FloatingCorner` (czysta funkcja w `Views/FloatingMetrics.swift`), `ResizeHandleView` (niewidoczny uchwyt 16 x 16 pt w każdym rogu, czyta pozycję myszy z ekranu), `beginResize` i `resizeDrag` w `FloatingWindowController`. Uchwyty leżą pod krzyżykiem, więc w lewym górnym rogu łapie się skraj.
- **Działa / sprawdzone:** 86 testów zielonych: czysta funkcja dla czterech rogów (stały róg przeciwległy, skrajne wartości, kierunki), kontroler (rozmiar, zapis skali, liczenie od chwili chwycenia) i test, który element dostaje kliknięcie w rogu, nad krzyżykiem i na środku.
- **Nie potwierdzone:** prawdziwe przeciąganie myszą i wygląd kursora (zdarzeń myszy nie wysyłam do okien, patrz zasady w `CLAUDE.md`). Do sprawdzenia przez Ciebie.
- **Następny krok:** Release, podmiana kopii, sprawdzenie ikony w powiadomieniach (timer 1 minuta).

### 2026-10-30 Ikona w powiadomieniach i osobny identyfikator Debug
- **Problem:** powiadomienia Tempo miały zastępczą ikonę, choć paczka w `/Applications` ma poprawną (`AppIcon.icns`, `Assets.car`). System miał cztery rejestracje aplikacji o tym samym identyfikatorze (zainstalowana plus trzy kopie z folderów Xcode) i najpewniej brał ikonę ze starej.
- **Zrobione (krok 1, system):** wyrejestrowane kopie z DerivedData (`lsregister -u`), `/Applications/Tempo.app` zarejestrowana od nowa, zrestartowane `usernoted` i `NotificationCenter`. W systemie została jedna rejestracja.
- **Zrobione (krok 2, projekt):** konfiguracja Debug aplikacji ma identyfikator `com.dariuszstrzepek.Tempo.debug` (Release bez zmian). Dzięki temu kopia z Xcode i z testów nie miesza się z zainstalowaną: ani w powiadomieniach, ani w starcie przy logowaniu, ani w ustawieniach. Opis w `decyzje.md`.
- **Działa / sprawdzone:** 73 testy zielone, identyfikatory Debug i zainstalowanej kopii różne.
- **Nie potwierdzone:** czy ikona pojawia się teraz w powiadomieniach (trzeba nowego powiadomienia po wdrożeniu, np. timer 1 minuta). Pierwsze uruchomienie kopii Debug z Xcode zapyta o zgodę na powiadomienia.
- **Następny krok:** rozciąganie okienka za róg, potem Release, podmiana kopii i sprawdzenie ikony.

### 2026-10-29 Wdrożenie poprawek (v1.0.3)
- **Zrobione:** po zamknięciu działającej kopii podmieniłem `/Applications/Tempo.app` na Release z oboma poprawkami (wielkie litery, rozmiar okienka). Podpis poprawny, plik identyczny z buildem, uruchomiona jedna kopia z `/Applications`, wpis startu przy logowaniu nadal wskazuje `/Applications/Tempo.app` (jeden, włączony). Tag `v1.0.3`.
- **Działa / sprawdzone:** 72 testy zielone, wdrożenie sprawdzone przez `ps`, `codesign` i `sfltool dumpbtm`.
- **Nie potwierdzone:** szczypanie dwoma palcami do zmiany rozmiaru okienka i wygląd nowych napisów oraz suwaka (do obejrzenia przez Ciebie). Prezentacja ma jeszcze stare napisy małymi literami.
- **Następny krok:** Twoje oględziny, ewentualne kolejne poprawki, aktualizacja prezentacji na życzenie.

### 2026-10-29 Poprawka 2: zmiana rozmiaru pływającego okienka
- **Zmiana na prośbę:** okienko da się powiększać i zmniejszać od 60% do 300% rozmiaru bazowego (140 x 58 pt). Dwa sposoby: suwak `Floating Window Size` w ustawieniach (z podglądem w procentach) i szczypanie dwoma palcami na okienku. Skaluje się wszystko razem: licznik, tytuł, zaokrąglenie, krzyżyk i odstępy. Lewy górny róg zostaje na miejscu, a skala jest zapisana (`floatingWindowScale`, domyślnie 1,0) i wraca po restarcie.
- **Jak:** `Views/FloatingMetrics.swift` (czysta funkcja: skala na wymiary, z ograniczeniem zakresu), `FloatingView` czyta skalę z `@AppStorage`, `FloatingWindowController` zmienia rozmiar okna i układ krzyżyka (`setScale`, `handleMagnify`). Nowy napis `Floating Window Size:` jest w `Strings.swift`.
- **Działa / sprawdzone:** 72 testy zielone (wymiary, ograniczenia zakresu, zmiana rozmiaru okna z zachowaniem lewego górnego rogu, szczypanie liczone względem bieżącej skali, zmiana wartości jak przez suwak). Zrzuty okienka w skali 0,6 i 2,0 obejrzane.
- **Nie potwierdzone:** samo szczypanie prawdziwymi palcami (gestu nie da się zasymulować w teście, sprawdzisz sam; jeśli nie zadziała, zostaje suwak).
- **Następny krok:** Release, podmiana kopii w Aplikacjach (po zamknięciu), kontrola startu przy logowaniu, tag `v1.0.3`.

### 2026-10-29 Poprawka 1: wielkie litery na początku wyrazów
- **Zmiana na prośbę:** wszystkie napisy w aplikacji mają każdy wyraz od wielkiej litery (`Show Floating Window`, `Start`, `What Are You Working On?`, `Time's Up`). Wyjątki: skrócone czasy (`5m`, `24m`) i tytuł zadania wpisany przez użytkownika. Napisy są zebrane w `Views/Strings.swift`, a test `StringsTests` pilnuje reguły (sprawdza każdy wyraz każdego napisu, a drugi test sprawdza, że sam sprawdzacz łapie małe litery).
- **Dokumenty:** zasada w `CLAUDE.md`, tabela tekstów i opis w `docs/design.md`, nazwy w `docs/mockups/mockups.md` i `README.md`. Historyczne wpisy w tym dzienniku zostają ze starymi nazwami.
- **Działa / sprawdzone:** 63 testy zielone.
- **Uwaga:** zmiana działa dopiero po podmianie kopii w `/Applications`. Prezentacja produktu ma jeszcze stare napisy małymi literami.
- **Następny krok:** poprawka 2 (zmiana rozmiaru pływającego okienka), potem Release i podmiana kopii.

### 2026-10-28 Zamknięcie wersji 1 na ten moment
- **Zrobione:** Ty sprawdziłeś sam wszystkie kroki testu po restarcie Maca i wszystko jest w porządku: start po zalogowaniu, pozycja okienka po restarcie i nad pełnym ekranem, powiadomienie systemowe, uśpienie Maca. Definicja ukończenia v1 jest w całości odhaczona. Wersja jest zainstalowana w `/Applications/Tempo.app` (kod z commita `cdb5674`), tag `v1.0.2`.
- **Działa / sprawdzone:** 60 testów zielonych, wpis startu przy logowaniu wskazuje `/Applications/Tempo.app`, jedna kopia działa, repo zsynchronizowane z GitHubem.
- **Nie zrobione:** jedyny otwarty punkt planu to "dzień normalnego używania i zapisanie błędów" (w toku, bez daty końca). Plik `Tempo prezentacja produktu.pdf` leży w folderze nieśledzony.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** zwykłe używanie, błędy wpisywać tutaj. Potem przeniesienie wniosków z `docs/podsumowanie.md` do systemu stylów i promptów i planowanie wersji na iPhone'a (`docs/iphone-lista.md`).

### 2026-10-28 Wpis startu przy logowaniu: poprawka potwierdzona
- **Zrobione:** po podmianie kopii i przełączeniu `launch at login` (wyłącz, włącz) w kopii z Aplikacji wpis w systemie wskazuje `/Applications/Tempo.app`. Uruchomiłem pełny zestaw testów (startuje kopia Debug jako host) i sprawdziłem wpis jeszcze raz: nadal `/Applications/Tempo.app`, jeden wpis, włączony.
- **Wniosek:** hipoteza się potwierdziła (kopia Debug w testach przepisywała wpis), a zabezpieczenie w `LoginItem` działa. Zainstalowana kopia ma też reset tytułu zadania.
- **Działa / sprawdzone:** 60 testów zielonych, kopia w Aplikacjach zgodna z buildem, jedna kopia Tempo działa.
- **Następny krok:** restart Maca i test: start po zalogowaniu, okienko po restarcie, pełny ekran, powiadomienie, uśpienie, dzień używania.

### 2026-10-28 Wpis startu przy logowaniu wracał na kopię z Xcode
- **Problem:** po podmianie kopii w Aplikacjach wpis `launch at login` znów wskazywał na `DerivedData/.../Debug/Tempo.app`, choć wcześniej był poprawny. Między sprawdzeniami uruchamiałem testy, które startują kopię Debug jako host, a okno ustawień w teście pytało system o stan wpisu. Wpis w systemie jest wspólny dla wszystkich kopii o tym samym identyfikatorze, więc kopia Debug mogła go przepisać. To hipoteza, potwierdzi ją dopiero kontrola po poprawce.
- **Poprawka:** `LoginItem` rusza wpisem tylko z kopii w `/Applications`. Kopia z Xcode czyta zapisaną wartość i ignoruje przełączanie. Trzy nowe testy (60 testów zielonych).
- **Do zrobienia:** po podmianie kopii wyłączyć i włączyć `launch at login` w kopii z Aplikacji, potem sprawdzić `sfltool dumpbtm`, a na końcu uruchomić testy i sprawdzić jeszcze raz, czy wpis został na `/Applications`.
- **Lekcja:** przed restartem Maca zawsze sprawdzać `sfltool dumpbtm`, bo wpis zmienia się cicho. Dopisane do README.

### 2026-10-28 Tytuł zadania resetuje się po wyłączeniu aplikacji
- **Zmiana na prośbę:** tytuł zadania jest czyszczony przy `quit` (`AppActions.quit`) i przy każdym starcie (`TempoApp.init`). Start łapie też zamknięcia inne niż przez menu (restart Maca, zabicie procesu). Wcześniej tytuł zostawał do ręcznego wyczyszczenia.
- **Działa / sprawdzone:** 57 testów zielonych (dwa nowe sprawdzają zerowanie na osobnym zestawie ustawień).
- **Uwaga:** zmiana działa dopiero po podmianie kopii w `/Applications` (przebudowa Release i skopiowanie po zamknięciu aplikacji).
- **Następny krok:** podmienić kopię w Aplikacjach, dokończyć trzy punkty testu (okienko, powiadomienie, uśpienie), dzień używania.

### 2026-10-28 Start przy logowaniu potwierdzony
- **Zrobione:** wykryte przed restartem, że `launch at login` było zarejestrowane dla kopii z DerivedData (Debug), a nie dla `/Applications`. Po wyłączeniu i ponownym włączeniu w zainstalowanej kopii wpis w systemie (`sfltool dumpbtm`) wskazuje `/Applications/Tempo.app`, włączony. Po restarcie Maca Tempo wstało samo, z `/Applications`.
- **Działa / sprawdzone:** start po zalogowaniu (punkt definicji ukończenia zamknięty, etap 11 punkt "włączenie startu przy logowaniu" odhaczony). W `CLAUDE.md` poprawiony opis podpisu (Personal Team).
- **Nie potwierdzone:** pozycja okienka po restarcie i widoczność nad pełnym ekranem, powiadomienie systemowe, prawdziwe uśpienie Maca, dzień normalnego używania.
- **Lekcja:** `launch at login` rejestruje kopię, która akurat działa, więc przestawiać go trzeba w kopii z Aplikacji. Wpis w `README.md` o tym już jest.
- **Następny krok:** dokończyć trzy punkty, dzień używania, potem iPhone.

### 2026-10-28 Koniec sesji: prezentacja i podsumowanie dnia
- **Zrobione dziś:** wszystkie etapy 1 do 11, w tym stoper zamiast pomodoro, własny element paska z panelem (`NSStatusItem`), szklane okna, pływające okienko z krzyżykiem po najechaniu, prawy klik jako przełącznik start/pauza/wznowienie, własne menu `...`, ikona w stylu Kaizen, instalacja w `/Applications/Tempo.app`, README, podsumowanie i lista do iPhone'a. Na koniec prezentacja produktu (12 slajdów, prywatny artefakt https://claude.ai/artifact/D2mNEw6asWC497NqxkgRjW) ze sprawdzonym układem. Tagi `v1.0` i `v1.0.1`.
- **Działa / sprawdzone:** 55 testów jednostkowych zielonych (uruchomione na koniec), build Release przechodzi, zainstalowana kopia zgodna z kodem.
- **Nie działa / niepotwierdzone:** cztery punkty definicji ukończenia czekają na Twój test (start po zalogowaniu, pozycja okienka po restarcie i widoczność nad pełnym ekranem, powiadomienie systemowe, prawdziwe uśpienie Maca), a w etapie 11 `launch at login` i dzień używania. Plik `Tempo prezentacja produktu.pdf` leży w folderze nieśledzony.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** restart Maca i test czterech punktów, dzień normalnego używania z zapisem błędów tutaj, potem planowanie wersji na iPhone'a (`docs/iphone-lista.md`) i przeniesienie wniosków z `docs/podsumowanie.md` do systemu stylów i promptów.

### 2026-10-28 Zamknięcie wersji 1
- **Zrobione:** sprawdzona definicja ukończenia z `plan.md` (6 punktów potwierdzonych, 4 czekają: start po zalogowaniu, pozycja okienka po restarcie i widoczność nad pełnym ekranem, powiadomienie systemowe, prawdziwe uśpienie Maca). Napisane `README.md` (użycie, instalacja od nowa, ustawienia domyślne, testy, ikona), `docs/podsumowanie.md` (co działało, co było trudne, co do systemu stylów, co poprawić w promptach) i `docs/iphone-lista.md` (co przejąć, co napisać od nowa, nowe rzeczy na iPhone'a, kolejność prac).
- **Działa / sprawdzone:** 55 testów jednostkowych zielonych, build Release przechodzi, zainstalowana kopia w Aplikacjach zgodna z buildem.
- **Problemy:** w `decyzje.md` stoi "Sign to Run Locally", a projekt jest podpisany automatycznie kontem osobistym (Personal Team). Do poprawienia w opisie przy następnym projekcie.
- **Następny krok:** przeniesienie wniosków z podsumowania do systemu stylów i promptów, potem planowanie wersji na iPhone'a w czacie (lista w `docs/iphone-lista.md`).

### 2026-10-28 Ikona aplikacji
- **Zrobione:** ikona w stylu logo Kaizen: ciepła czerń z delikatnym gradientem, złoty punkt w złotym pierścieniu i biały łuk po prawej (postęp odliczania), grupa wyśrodkowana. Generuje ją skrypt `tools/make-icon.swift` (CoreGraphics, każdy rozmiar renderowany osobno, więc ostry), wynik trafia do `Assets.xcassets/AppIcon.appiconset` (10 rozmiarów od 16 do 1024 px). Użycie: `swift tools/make-icon.swift Tempo/Tempo/Tempo/Assets.xcassets/AppIcon.appiconset`.
- **Działa / sprawdzone:** build Release przechodzi, w paczce są `AppIcon.icns` i `Assets.car`, skompilowana ikona obejrzana. Testy przechodzą.
- **Uwaga:** system trzyma cache ikon, więc po podmianie aplikacji Finder i powiadomienia mogą jeszcze chwilę pokazywać starą. W Docku Tempo nie ma ikony (`LSUIElement`), widać ją w Finderze, powiadomieniach i Monitorze aktywności.
- **Następny krok:** podmienić kopię w Aplikacjach, test po restarcie, potem zamknięcie wersji 1.
### 2026-10-28 Pływające okienko nie startuje z aplikacją
- **Zmiana na prośbę:** przy każdym uruchomieniu aplikacji `showFloatingWindow` jest zerowane, więc okienko startuje schowane. Pokazujesz je z menu `...` (`show floating window`) albo w ustawieniach. Test sprawdza zerowanie na osobnym zestawie ustawień.
- **Uwaga:** w ustawieniach checkbox `show floating window` po każdym starcie jest odznaczony.
- **Działa / sprawdzone:** testy przechodzą. Test okna ustawień zgłosił raz losowy błąd przy używanym Macu, powtórzenia przeszły, skróciłem w nim czekanie.
- **Następny krok:** przebudować Release i podmienić `/Applications/Tempo.app` (aplikacja musi być wcześniej zamknięta), potem test po restarcie.

### 2026-10-28 Etap 11: instalacja
- **Zrobione:** build Release (przechodzi), kopia do `/Applications/Tempo.app` (`ditto`), sprawdzony podpis (`codesign --verify --deep --strict`), `LSUIElement = true`, bundle `com.dariuszstrzepek.Tempo`. Tag `v1.0` na commicie z tym wpisem.
- **Czeka na Ciebie:** zatrzymać kopię z Xcode (Stop), uruchomić Tempo z Aplikacji, zaznaczyć `launch at login` w ustawieniach (system może poprosić o zgodę w Ustawieniach systemowych, Ogólne, Elementy logowania), zrestartować Maca i sprawdzić definicję ukończenia, potem dzień normalnego używania i zapis błędów tutaj.
- **Uwaga:** wersja Release jest zbudowana ze stanu repo w momencie tagu. Po każdej kolejnej zmianie kodu trzeba zbudować Release i skopiować aplikację ponownie.
- **Problemy:** brak znanych.
- **Następny krok:** dzień używania, potem prompt zamknięcia wersji 1 (README, podsumowanie, lista do wersji na iPhone'a).

### 2026-10-28 Siódma runda: błysk przy prawym kliknięciu
- **Zmiana na prośbę:** systemowe `highlight(true)` na przycisku paska nie pokazywało nic przy prawym kliknięciu, więc błysk to teraz własna półprzezroczysta warstwa (`flashLayer`, zaokrąglenie 6 pt, `labelColor` 25%), która po 0,12 s gaśnie.
- **Działa / sprawdzone:** test sprawdza, że warstwa po prawym kliknięciu świeci, a po pół sekundy jest przezroczysta. Testy przechodzą w kolejnych przebiegach. Jeden wcześniejszy przebieg zgłosił błąd w teście otwierania panelu (panel chowa się po utracie fokusu, przy używanym Macu zdarza się losowo), więc test sprawdza teraz widoczność od razu po otwarciu.
- **Problemy:** wygląd błysku do obejrzenia w Xcode, siła i czas mogą wymagać dostrojenia.
- **Następny krok:** Twoje oględziny, potem etap 11 (instalacja).

### 2026-10-28 Szósta runda poprawek
- **Zmiany na prośbę:** prawy klik w napis w pasku jest teraz przełącznikiem: start (timer z ostatnim czasem lub stoper), pauza gdy biegnie, wznowienie gdy wstrzymany. Prawy klik daje przyciskowi ten sam błysk podświetlenia co lewy (`highlight(true)` na 0,18 s). Cyfry w pasku mniejsze o 1,5 pt, więc większy odstęp od górnej i dolnej krawędzi obwódki.
- **Pułapka:** przełącznik zadziałałby dwa razy na jedno kliknięcie (wciśnięcie i puszczenie, monitor i akcja przycisku). Monitor reaguje tylko na wciśnięcie (puszczenie połyka), a kliknięcia w odstępie krótszym niż 0,3 s liczą się jako jedno. Test sprawdza, że para wciśnięcie plus puszczenie daje jedno przełączenie.
- **Działa / sprawdzone:** testy przechodzą (przełączanie timera i stopera, start po końcu z tą samą długością, prawdziwe zdarzenie przez `NSApp.sendEvent` przełącza raz).
- **Problemy:** brak znanych. Podświetlenie przy prawym kliknięciu i wielkość cyfr do obejrzenia w Xcode.
- **Następny krok:** Twoje oględziny, potem etap 11 (instalacja).

### 2026-10-28 Piąta runda poprawek
- **Zmiany na prośbę:** prawy klik w napis w pasku startuje teraz timer albo stoper także z bezczynności (poprzednio tylko po końcu timera w trybie timer, więc w stoperze i przy świeżo ustawionym czasie nic nie robił). Gdy coś biegnie lub jest wstrzymane, prawy klik nic nie robi. Akcja przycisku reaguje też na samo wciśnięcie prawego przycisku. Obwódka increase contrast: szerokość napisu plus 14 pt (wzorzec Onigiri ma pudełko około 44 pt), wysokość 15 pt, zaokrąglenie 6 pt, grubość 1 pt, bez dodatkowych spacji (te robiły ją dwa razy za szeroką).
- **Działa / sprawdzone:** testy przechodzą (start z bezczynności w obu trybach, start po końcu timera, ignorowanie przy biegnącym). Wyglądu obwódki nie da się sprawdzić z testów, zrzut elementu paska jest pusty poza ekranem.
- **Problemy:** jeśli prawy klik nadal nie reaguje w prawdziwym użyciu, trzeba będzie sprawdzić, jakie zdarzenia dochodzą do elementu paska (logowanie).
- **Następny krok:** Twoje oględziny, potem etap 11 (instalacja).

### 2026-10-28 Czwarta runda poprawek
- **Zmiany na prośbę:** okno ustawień otwiera się na pierwszym planie (aktywacja aplikacji z `ignoringOtherApps`, `orderFrontRegardless`, poziom `.floating`), poprzednio chowało się za Xcode. Obwódka increase contrast wzorowana na Onigiri: prostokąt z zaokrągleniem 7 pt (nie tabletka), cienka (1,25 pt), z odstępem wokół napisu (cienkie spacje po bokach). Pływające okienko mniejsze (140x58 pt, licznik 33 pt), a krzyżyk pojawia się dopiero po najechaniu kursorem (`HoverContainerView`, animowane 0,15 s).
- **Prawy klik w pasek:** poprzednia wersja liczyła na akcję przycisku paska, która nie dostaje prawego kliknięcia. Teraz lokalny monitor zdarzeń (`addLocalMonitorForEvents`) łapie prawy klik w oknie elementu paska i wywołuje `handleSecondaryClick`. Test wysyła prawdziwe zdarzenie przez `NSApp.sendEvent` i sprawdza, że po końcu timera startuje kolejny.
- **Działa / sprawdzone:** testy przechodzą (prawy klik przez prawdziwą ścieżkę zdarzeń, pojawianie się krzyżyka, wyłączanie okienka krzyżykiem). Wygląd obwódki i okna ustawień na pierwszym planie do obejrzenia w Xcode.
- **Problemy:** wysłanie zdarzenia myszy bezpośrednio do okna paska (`window.sendEvent`) blokuje wątek, dlatego testy idą przez `NSApp.sendEvent`.
- **Następny krok:** Twoje oględziny, potem etap 11 (instalacja).

### 2026-10-28 Nowa funkcja: kolejny timer z paska
- **Zrobione:** prawy klik (dwa palce na touchpadzie, także Ctrl + klik) w napis w pasku po zakończonym timerze startuje kolejny z tym samym czasem, ucisza alarm i chowa panel (`StatusItemController.handleSecondaryClick`). Zwykły klik działa jak wcześniej. Poza stanem "finished" prawy klik nic nie robi.
- **Działa / sprawdzone:** test przechodzi przez cały cykl (start, koniec, prawy klik, kolejny start z tą samą długością). Samego gestu dwoma palcami nie da się zasymulować w teście, do sprawdzenia ręcznie.
- **Problemy:** brak znanych.
- **Następny krok:** Twoje oględziny, potem etap 11 (instalacja).

### 2026-10-28 Trzecia runda poprawek
- **Zmiany na prośbę:** pływające okienko wróciło do pełnej czerni (wzór z Onigiri), 176x76 pt, licznik 42 pt, z krzyżykiem w lewym górnym rogu, który chowa okienko (ustawia `showFloatingWindow = false`, przywraca je menu `...`). Krzyżyk jest osobnym `NSButton` nad powierzchnią przeciągania, bo kliknięcie w widoku z `mouseDownCanMoveWindow` zaczęłoby przeciąganie zamiast akcji. Okienko nadal da się przesuwać. Szare rogi panelu: zawartość jest teraz w kontenerze z zaokrągleniem i obcięciem (`masksToBounds`). Obwódka increase contrast: grubsza (1,5 pt) i mniejsza (osobna warstwa z marginesem 2 x 3 pt).
- **Działa / sprawdzone:** testy przechodzą, w tym kliknięcie krzyżyka, które wyłącza okienko, i konfiguracja przeciągania. Zrzut prawdziwego okienka obejrzany.
- **Problemy:** szare rogi i obwódkę da się ocenić tylko oczami w Xcode, szkło nie renderuje się w zrzutach z testów.
- **Następny krok:** Twoje oględziny, potem etap 11 (instalacja).

### 2026-10-28 Druga runda poprawek po oglądaniu
- **Zmiany na prośbę:** usunięta czarna ramka wokół panelu i okienka (to był cień okna, `hasShadow = false`). W pasku menu zamiast `tempo` zawsze jest czas (ostatnio ustawiony na timerze, `0:00` w stoperze). Obwódka increase contrast grubsza (1 pt) i bardziej zaokrąglona (8 pt). Menu `...` ma własne wiersze (`Platform/OptionsMenu.swift`): bez pustej przestrzeni na górze (to był nagłówek pustego `Picker`) i z białym podświetleniem po najechaniu, bo systemowe menu podświetla kolorem akcentu. Panel stopera jest niższy (bez miejsca na suwak), a panel sam zmienia wysokość przy przełączeniu trybu, górna krawędź zostaje.
- **Działa / sprawdzone:** testy przechodzą (budowa menu, wysokość panelu stopera mniejsza niż timera, tytuł w pasku). Wygląd menu i brak ramki do obejrzenia w Xcode.
- **Problemy:** `hasShadow = false` oznacza brak cienia pod oknami, jeśli będzie za płasko, można wrócić do cienia i naprawić jego kształt.
- **Następny krok:** Twoje oględziny, potem etap 11 (instalacja).

### 2026-10-28 Poprawki po pierwszym oglądaniu w Xcode
- **Zmiany na prośbę:** usunięty tryb pomodoro (silnik, menu, ustawienia, testy), w jego miejsce stoper (`TimerMode.stopwatch`, liczy w górę bez końca, `startStopwatch`, bez suwaka i presetów). Dźwięk alarmu zamieniony na szybkie pikanie generowane w kodzie (`BeepSound`, trzy tony 1800 Hz co 60 ms w pętli). Mniejsze okna (panel 270 pt, ustawienia 300 pt, okienko 150x62 pt) i szklany materiał `NSGlassEffectView` w panelu, ustawieniach i okienku. Cieńsza obwódka increase contrast (0,5 pt).
- **Przesuwanie okien:** okienko ma teraz `DraggableHostingView` plus `isMovableByWindowBackground`, panel i ustawienia mają `WindowDragGesture`. Poprzednio nie dało się ich przesunąć.
- **Działa / sprawdzone:** testy przechodzą (silnik, stoper, format, dźwięk jako poprawny WAV, konfiguracja przeciągania). Prawdziwego przeciągnięcia myszą i wyglądu szkła nie da się sprawdzić z testów, trzeba obejrzeć w Xcode.
- **Problemy:** brak znanych. Jeśli przesuwanie nadal nie działa, trzeba będzie ręcznie liczyć położenie okna z `DragGesture`.
- **Następny krok:** Twoje oględziny, potem etap 11 (instalacja).

### 2026-10-28 Etap 10 i początek 11: wygląd i Release
- **Zrobione:** wymuszony ciemny wygląd całej aplikacji (`NSApp.appearance`), wyrównana wysokość panelu między trybami, sprawdzenie zgodności z `design.md` (kolory, czcionki, odstępy, zaokrąglenia, teksty). Build Release przechodzi, `LSUIElement = true`, podpisany. Reszta etapu 11 (kopia do Aplikacji, start przy logowaniu, tag `v1.0`, dzień używania) czeka na Ciebie.
- **Badanie Onigiri (z dysku i z App Store):** wersja 1.5.0, `LSUIElement`, ustawienia jak u nas (presety, głośność, auto-mute, compact/expanded, increase contrast, launch at login). Pływające okienko od wersji 1.2, dłuższe timery od 1.3. W samym Onigiri nie ma trybu pomodoro ani tytułu zadania. Alarm gra kilka razy, aplikacja po końcu sama się otwiera i zostaje do kliknięcia. Brak dodatkowych funkcji wartych dopisania poza naszym zakresem.
- **Działa / sprawdzone:** testy przechodzą, zrzuty prawdziwych okien (panel, ustawienia, okienko) obejrzane.
- **Problemy / do sprawdzenia przez Ciebie w Xcode:** dźwięk i powiadomienie (zgoda systemowa), przeciąganie i pozycja okienka po restarcie, okienko nad pełnoekranową przeglądarką, `launch at login`, obwódka increase contrast, klik poza panelem zamyka go.
- **Następny krok:** Twoje sprawdzenie w Xcode, potem instalacja (etap 11).

### 2026-10-28 Etap 9: okno ustawień
- **Zrobione:** `Views/SettingsView.swift` (presety, pomodoro z podpisami focus/break/long break/cycles, głośność alarmu, autowyciszenie, compact/expanded, increase contrast, show floating window, launch at login), `Platform/SettingsWindowController.swift` (osobne ciemne okno, otwierane z menu `...` pozycją `settings...`), `Platform/LoginItem.swift` (`SMAppService.mainApp`). Wszystkie wartości w `@AppStorage`, zmiany działają od razu. Increase contrast rysuje obwódkę wokół napisu w pasku.
- **Działa / sprawdzone:** test otwiera okno i robi zrzut prawdziwego okna, układ zgodny ze zrzutami Onigiri. Testy przechodzą.
- **Problemy:** nie sprawdzono na żywo: `launch at login` (system może wymagać zgody w Ustawieniach systemowych, klikasz ręcznie) i wygląd obwódki increase contrast. Checkbox `show floating window` wyszedł w teście odznaczony, najpewniej to Twoja zapisana wartość.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 10, dopracowanie wyglądu, potem etap 11 (instalacja).

### 2026-10-28 Etap 8: koniec odliczania
- **Zrobione:** `Platform/AlarmPlayer.swift` (dźwięk Glass w pętli, głośność z `alarmVolume`, cichnie po 5 s gdy `autoMuteAfter5s`, kliknięcie w panelu też go ucisza), `Platform/Notifier.swift` (UserNotifications, tytuły z design.md plus tytuł zadania), `Platform/EndOfCountdown.swift`, zdarzenia `TimerEvent` z silnika. Aby panel otwierał się sam, zamiast `MenuBarExtra` jest teraz `Platform/StatusItemController.swift` (decyzja w decyzje.md). Przy okazji napis w pasku używa czcionki z cyframi o równej szerokości, a domyślny czas po starcie to 25 min. Pole tytułu nie przejmuje już fokusu przy otwarciu panelu.
- **Działa / sprawdzone:** test otwiera i zamyka panel programowo, zrzut prawdziwego panelu obejrzany. Testy przechodzą.
- **Problemy:** nie sprawdzono na żywo: dźwięk, powiadomienie (system poprosi o zgodę przy pierwszym uruchomieniu, trzeba kliknąć ręcznie), zachowanie przy kliknięciu poza panelem. Hack z syntetycznym kliknięciem w `MenuBarExtra` zawiesił jeden test, został usunięty.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 9, okno ustawień (w menu `...` pozycja `settings...`).

### 2026-10-28 Etap 7: pływające okienko
- **Zrobione:** `Views/FloatingView.swift` (czarne okienko 200x88, róg 22 pt, licznik 44 pt, tytuł 13 pt ucinany kropkami), `Platform/FloatingWindowController.swift` (`NSPanel`, poziom `.floating`, `canJoinAllSpaces` + `fullScreenAuxiliary`, przeciąganie za tło, zapis pozycji w `floatingWindowX/Y`, domyślnie prawy górny róg, kontrola czy zapisana pozycja leży na istniejącym ekranie), przełącznik `show floating window` w menu `...` (`showFloatingWindow`).
- **Działa / sprawdzone:** render widoku do PNG (z tytułem i z długim tytułem), a po uruchomieniu aplikacji lista okien systemu potwierdziła okno warstwy 3, 200x88, widoczne, w prawym górnym rogu.
- **Problemy:** nie sprawdzono ręcznie: przeciąganie, pamięć pozycji po restarcie, widoczność nad pełnoekranową przeglądarką. Do obejrzenia w Xcode.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 8, koniec odliczania.

### 2026-10-28 Etap 6: tytuł zadania
- **Zrobione:** pole `what are you working on?` na górze panelu, zapis w `@AppStorage("taskTitle")` (niezależny od silnika, więc nie znika po końcu timera ani po restarcie aplikacji).
- **Działa / sprawdzone:** build i testy przechodzą. Wyglądu pola nie dało się sprawdzić renderem (kontrolki AppKit w `ImageRenderer` są zastępnikami), do obejrzenia w Xcode.
- **Problemy:** możliwe, że pole przejmuje fokus przy otwarciu panelu. Do sprawdzenia w Xcode.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 7, pływające okienko.

### 2026-10-28 Etap 5: tryb pomodoro
- **Zrobione:** `Engine/Pomodoro.swift` (tryb, faza, konfiguracja, zdarzenia), rozszerzony `TimerEngine` (setMode, startPomodoro, automatyczne przejścia z `endDate`, zdarzenia `onEvent` pod etap 8), menu `...` z przełącznikiem timer/pomodoro i `quit`, etykieta fazy (`focus 2/4`, `break 2/4`, `long break 4/4`), zielony znacznik w przerwie. Sesja kończy się po długiej przerwie.
- **Działa / sprawdzone:** testy z czasami 10 s: pełny cykl focus-break x4 do long break, uśpienie przez kilka faz, pauza, cancel, restart. Wygląd sprawdzony przez render panelu do PNG (`PanelSnapshotTests`).
- **Problemy:** ImageRenderer rysuje `Menu` jako ikonę zakazu, to tylko artefakt renderu.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 6, tytuł zadania.

### 2026-10-28 Etap 4: panel timera
- **Zrobione:** `TimerEngine.select(minutes:)` (wybór czasu w idle/finished), `Engine/SliderScale.swift` (0 do 120 min), `Views/Theme.swift`, `Views/NotchedSlider.swift` (własny suwak z podziałką), `ContentView` jako panel: suwak, presety z `@AppStorage`, przyciski zależne od stanu, licznik 56 pt z wpisywaniem minut po kliknięciu. Usunięty tymczasowy start z `TempoApp`.
- **Działa / sprawdzone:** `xcodebuild test` przechodzi (testy silnika, formatu i skali suwaka). Wygląd i działanie panelu do sprawdzenia w Xcode (Cmd+R).
- **Problemy:** Play z Xcode uruchamia dwie kopie aplikacji (bez Xcode jest jedna). Nie ustalono przyczyny, nie wpływa na kod.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 5, tryb pomodoro. Menu `...` dojdzie razem z pierwszą jego pozycją (przełącznik timer/pomodoro).

### 2026-10-28 Etap 3: odliczanie w pasku menu
- **Zrobione:** `Engine/TimeFormat.swift` (expanded `24:59` / `1:05:00`, compact `24m` / `3h 42m`, zaokrąglanie w górę), `Views/MenuBarLabel.swift` (zegar co 1 s wywołuje `refresh()`, w stanie idle napis `tempo`), `TempoApp` trzyma jeden `TimerEngine` i czyta `menuBarStyle` z `@AppStorage`. Tymczasowy start 1 min pod `#if DEBUG` w `TempoApp.init`.
- **Działa / sprawdzone:** `xcodebuild test` przechodzi (18 testów). Wygląd i odliczanie w pasku do sprawdzenia w Xcode (Cmd+R).
- **Problemy:** brak.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 4, panel timera. Usunąć tymczasowy start z `TempoApp.init`.

### 2026-10-28 Etap 2: silnik timera
- **Zrobione:** `Engine/TimerState.swift` i `Engine/TimerEngine.swift` (tylko Foundation i Observation). Odliczanie liczone z `endDate`, zegar wstrzykiwany (`now`), akcje start, pause, resume, cancel, restart, `remaining(at:)` i `refresh()`. 11 testów w `TimerEngineTests.swift`.
- **Działa / sprawdzone:** `xcodebuild test -only-testing:TempoTests` przechodzi (12 testów razem z szablonowym), potwierdzone w 3 kolejnych przebiegach.
- **Problemy:** jeden przebieg zgłosił "Testing failed" bez błędu kompilacji i nie powtórzył się w kolejnych trzech. Przyczyny nie ustaliłem, do obserwowania.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 3, odliczanie w pasku menu (wywoływanie `refresh()` co sekundę).

### 2026-10-28 Etap 1: projekt i pasek menu
- **Zrobione:** `TempoApp` używa `MenuBarExtra` (styl `.window`) z napisem `tempo`. `ContentView` to pusty panel 320 pt, tło `#2A2A2C` 85%, margines 16 pt. `LSUIElement = YES` dodane w ustawieniach buildu (Debug i Release). Repo prywatne na GitHubie.
- **Działa / sprawdzone:** `xcodebuild build` przechodzi. Do sprawdzenia w Xcode (Cmd+R): napis w pasku menu, brak ikony w Docku, pusty panel po kliknięciu.
- **Problemy:** brak.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 2, silnik timera (Engine/, testy jednostkowe).
