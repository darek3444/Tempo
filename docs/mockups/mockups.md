# Makiety: Tempo

Pliki makiet zapisz w `docs/mockups/` pod nazwami poniżej.

## Ekrany

### 01-pasek-menu.png
Pasek menu w dwóch wariantach: compact (`24m`) i expanded (`24:59`), oraz stan bezczynności (sama ikona). Kliknięcie otwiera panel (02). Czas pochodzi z silnika timera, wariant z ustawień.

### 02-panel-bezczynny.png
Panel przed startem. Na górze tytuł zadania (lub pole `What Are You Working On?`), pod nim suwak z podziałką, rząd presetów `5m 10m 25m` i menu `...` po prawej. Na dole `Start` po lewej i duży licznik po prawej. Przesunięcie suwaka zmienia licznik, kliknięcie presetu od razu startuje odliczanie, kliknięcie licznika pozwala wpisać minuty.

### 03-panel-odliczanie.png
Panel w trakcie odliczania. Znacznik na suwaku jest czerwony i przesuwa się w lewo. Zamiast presetów są `Cancel` i `Restart`, na dole `Pause` (lub `Resume`) i licznik. Tytuł zadania nad suwakiem.

### 04-panel-stoper.png
Panel w trybie stopera. Licznik rośnie od `0:00` bez końca. Bez suwaka i presetów, są `Start`, potem `Pause` / `Resume` oraz `Cancel` i `Restart`.

### 05-menu-kropki.png
Rozwinięte menu `...`: `Timer` / `Stopwatch`, `Show Floating Window`, `Settings...`, `Quit`. Kliknięcie zmienia tryb albo otwiera okno ustawień (07).

### 06-plywajace-okienko.png
Czarne zaokrąglone okienko z dużym białym licznikiem, nad nim jednowierszowy tytuł zadania szarym tekstem. Leży nad wszystkimi oknami, można je przeciągnąć. Dane z silnika timera i z pola tytułu w panelu. Gdy timer stoi, pokazuje ostatnio ustawiony czas.

### 07-ustawienia.png
Osobne ciemne okno z sekcjami oddzielonymi liniami: Timer Presets (3 pola), Alarm Volume + autowyciszenie, Menu Bar Icon (Compact / Expanded) + Increase Contrast, Show Floating Window, Launch At Login. Każda zmiana zapisuje się od razu.

### 08-koniec.png
Moment końca odliczania: panel otwarty sam, licznik `0:00`, przycisk `Restart`, obok systemowe powiadomienie (`Time's Up` + tytuł zadania). Alarm to szybkie pikanie, gra do kliknięcia albo 5 sekund, jeśli włączone autowyciszenie.

## Referencje

- **Onigiri - Pomodoro & Timer (Mac)** — bierzemy cały układ panelu (suwak z podziałką, presety tekstem, `Start` po lewej i duży licznik po prawej), okno ustawień, pływające czarne okienko i automatyczne pokazanie panelu po końcu odliczania. https://apps.apple.com/us/app/onigiri-pomodoro-timer/id1639917298?mt=12
- **Mój zrzut z ustawieniami Onigiri** — bierzemy listę ustawień i ich kolejność, z przełącznikiem pływającego okienka.
- **Zrzut ze strony Onigiri w App Store** — bierzemy wygląd stanu odliczania: czerwony znacznik na suwaku oraz `Cancel` / `Restart` / `Pause`.

Przypomnienie: zrzuty inspiracji wrzuć do `docs/mockups/inspiracje/`.
