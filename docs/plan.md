# Plan: Tempo

## Zakres MVP (wersja 1)
1. **Pasek menu i pływające okienko.** Licznik w pasku menu, kliknięcie otwiera panel. Osobno pływające czarne okienko z dużym licznikiem i tytułem zadania nad nim, zawsze na wierzchu.
2. **Zwykły timer.** Suwak, wpisanie liczby minut, 3 presety, przyciski start / pause / resume / cancel / restart.
3. **Stoper.** Liczy czas w górę bez końca. Start, pause, resume, cancel, restart. (Zastąpił tryb pomodoro, decyzja z 28 października.)
4. **Tytuł zadania.** Wpisywany w panelu, widoczny nad licznikiem w panelu i w pływającym okienku.
5. **Koniec odliczania i ustawienia.** Dźwięk, systemowe powiadomienie, panel sam się otwiera. Okno ustawień: presety, głośność, autowyciszenie, wygląd ikony w pasku, pływające okienko wł./wył., start przy logowaniu.

## NIE robimy teraz
- wersja na iPhone'a (następny etap po v1)
- synchronizacja między urządzeniami
- lista zadań, historia, statystyki
- kilka timerów naraz
- tryb jasny
- własne pliki dźwiękowe alarmu (wybór spośród dźwięków systemowych jest zrobiony od 2 listopada)
- globalne skróty klawiszowe
- zachowanie trwającego odliczania po zamknięciu aplikacji
- ~~własna ikona aplikacji~~ (zrobiona na prośbę 28 października, styl logo Kaizen, patrz `tools/make-icon.swift`)

Każdy nowy pomysł w trakcie budowy ląduje tutaj, a nie w planie.

## Definicja ukończenia v1
Wersja 1 jest gotowa, gdy:
Stan na zamknięcie v1 (28 października 2026). Zaznaczone `[x]` jest potwierdzone, reszta czeka na sprawdzenie.

- [x] aplikacja jest zainstalowana w folderze Aplikacje (`/Applications/Tempo.app`)
- [x] aplikacja startuje sama po zalogowaniu (potwierdzone po restarcie Maca 28 października: wpis w systemie wskazuje `/Applications/Tempo.app`, a proces wstał sam)
- [x] nie ma ikony w Docku, jest tylko w pasku menu (`LSUIElement = true` w zbudowanej aplikacji)
- [x] zwykły timer odlicza z presetu, z suwaka i z wpisanej liczby minut (sprawdzone przez Ciebie w Xcode)
- [x] stoper liczy w górę bez końca, da się go zatrzymać, wznowić i wyzerować (testy plus prawy klik sprawdzony przez Ciebie)
- [x] tytuł zadania widać w panelu i w pływającym okienku (widziałeś go na zrzutach)
- [x] pływające okienko jest nad wszystkimi oknami, da się je przesunąć i pamięta pozycję (przesuwanie potwierdziłeś, okno jest na warstwie `floating`; pozycja po restarcie i widoczność nad pełnoekranową przeglądarką niesprawdzone) Potwierdzone przez Ciebie po restarcie (pozycja, pełny ekran).
- [x] na koniec odliczania jest dźwięk, powiadomienie i panel sam się otwiera (dźwięk i otwieranie panelu sprawdzone w testach i przez Ciebie przy poprawkach; powiadomienie systemowe niepotwierdzone) Potwierdzone przez Ciebie (dźwięk, powiadomienie, otwieranie panelu).
- [x] ustawienia zostają po restarcie aplikacji (tytuł i preset przetrwały kolejne uruchomienia z Xcode)
- [x] odliczanie pokazuje poprawny czas po uśpieniu i wybudzeniu Maca (silnik testowany skokiem zegara, prawdziwego uśpienia nie sprawdzono) Potwierdzone przez Ciebie (prawdziwe uśpienie Maca).

Punkt o pomodoro został usunięty na Twoją prośbę, w jego miejsce wszedł stoper.

**Termin:** środa, 28 października 2026 (dziś). Zmieniony z 1 listopada.

## Etapy

### Etap 1: projekt i pasek menu
- [x] Nowy projekt macOS w Xcode (SwiftUI, nazwa Tempo)
- [x] Prywatne repo na GitHubie, pierwszy commit
- [x] Aplikacja bez ikony w Docku (`LSUIElement`)
- [x] W pasku menu widać napis "tempo", kliknięcie otwiera pusty panel

**Sprawdzenie:** po uruchomieniu w pasku menu jest napis, w Docku nic nie ma.

### Etap 2: silnik timera
- [x] Model timera liczony od godziny zakończenia, nie od tykającego licznika
- [x] Stany: idle, running, paused, finished
- [x] Akcje: start(minuty), pause, resume, cancel, restart
- [x] Testy jednostkowe: pauza i wznowienie dają poprawny pozostały czas, czas liczy się poprawnie po "przeskoku" zegara

**Sprawdzenie:** wszystkie testy przechodzą.

### Etap 3: odliczanie w pasku menu
- [x] Pasek menu pokazuje pozostały czas na żywo
- [x] Dwa tryby ikony: compact (np. `24m`) i expanded (np. `24:59`)

**Sprawdzenie:** timer 1 min uruchomiony z kodu odlicza w pasku menu do zera.

### Etap 4: panel timera
- [x] Suwak z podziałką i białym znacznikiem
- [x] Wpisanie liczby minut z klawiatury
- [x] 3 presety (domyślnie 5, 10, 25 min)
- [x] Przyciski start / pause / resume / cancel / restart zależnie od stanu
- [x] Duży licznik w prawym dolnym rogu panelu

**Sprawdzenie:** kliknięcie presetu 5m od razu startuje odliczanie, pasek menu się aktualizuje.

### Etap 5: stoper (zamiast pomodoro)
- [x] Przełącznik timer / stopwatch w menu `...`
- [x] Stoper liczy w górę bez końca (start, pause, resume, cancel, restart)
- [x] Stoper nie ma suwaka ani presetów

**Sprawdzenie:** stoper po 90 sekundach pokazuje 1:30, po pauzie stoi, po resume liczy dalej.

### Etap 6: tytuł zadania
- [x] Pole tekstowe w panelu ("what are you working on?")
- [x] Tytuł widoczny nad licznikiem w panelu
- [x] Tytuł zostaje do ręcznego wyczyszczenia (zmiana 28 października: znika też po wyjściu z aplikacji, jest zerowany przy `quit` i przy każdym starcie)

**Sprawdzenie:** wpisany tytuł widać nad licznikiem i nie znika po zakończeniu timera.

### Etap 7: pływające okienko
- [x] Czarne zaokrąglone okienko z dużym licznikiem
- [x] Tytuł zadania nad licznikiem (ukryty, gdy pusty)
- [x] Zawsze na wierzchu, widoczne na wszystkich biurkach (Spaces)
- [x] Da się je przeciągnąć, pamięta pozycję
- [x] Pokaż / ukryj z menu `...` w panelu
- [x] Dodane na prośbę (29 października): zmiana rozmiaru okienka suwakiem w ustawieniach i szczypaniem dwoma palcami (60% do 300%)
- [x] Dodane na prośbę (30 października): zmiana rozmiaru okienka przeciągnięciem za róg, bez wchodzenia do ustawień

**Sprawdzenie:** okienko zostaje nad pełnoekranową przeglądarką, a po restarcie aplikacji wraca w to samo miejsce.

### Etap 8: koniec odliczania
- [x] Dźwięk alarmu (systemowy)
- [x] Systemowe powiadomienie z tytułem zadania
- [x] Panel otwiera się sam
- [x] Opcja automatycznego wyciszenia po 5 sekundach
- [x] Dodane na prośbę (2 listopada): wybór dźwięku alarmu w ustawieniach (Beep oraz Tink, Glass, Hero z biblioteki Apple, z podglądem)
- [x] Dodane na prośbę (2 listopada): tryb pełnoekranowy (przycisk w okienku i pozycja w menu `...`), trzy style kolorów, Spacja start/pauza/wznów, Esc zamyka; na koniec odliczania panel z paska się nie otwiera
- [x] Dodane na prośbę: prawy klik (dwa palce) w napis w pasku jest przełącznikiem: startuje timer (ostatni czas, także po końcu) albo stoper, gdy biegnie zatrzymuje, gdy wstrzymany wznawia

**Sprawdzenie:** po końcu timera 10 s słychać dźwięk, pojawia się powiadomienie i otwiera się panel.

### Etap 9: okno ustawień
- [x] Timer presets (3 pola z strzałkami)
- [x] Alarm volume, automatically mute after 5 seconds
- [x] Menu bar icon: compact / expanded, increase contrast
- [x] Show floating window
- [x] Launch at login
- [x] Wszystko zapisuje się automatycznie

**Sprawdzenie:** zmiana presetu na 15 min jest widoczna w panelu także po wyłączeniu i włączeniu aplikacji.

### Etap 10: wygląd
- [x] Kolory, czcionki, odstępy i zaokrąglenia według design.md
- [x] Porównanie z makietami z docs/mockups/ (przez zrzuty prawdziwych okien z testów i zrzuty Onigiri, do potwierdzenia okiem w Xcode)

**Sprawdzenie:** każdy ekran wygląda jak jego makieta.

### Etap 11: wdrożenie
- [x] Zbudowanie wersji Release
- [x] Skopiowanie Tempo.app do folderu Aplikacje
- [x] Włączenie startu przy logowaniu
- [x] Tag `v1.0` w repo
- [ ] Dzień normalnego używania i zapisanie błędów w postep.md (w toku, trwa zwykłe używanie)

**Sprawdzenie:** po restarcie Maca Tempo startuje samo i przechodzi wszystkie punkty z definicji ukończenia.
