# Makiety: Tempo

Pliki makiet zapisz w `docs/mockups/` pod nazwami poniżej.

## Ekrany

### 01-pasek-menu.png
Pasek menu w dwóch wariantach: compact (`24m`) i expanded (`24:59`), oraz stan bezczynności (sama ikona). Kliknięcie otwiera panel (02). Czas pochodzi z silnika timera, wariant z ustawień.

### 02-panel-bezczynny.png
Panel przed startem. Na górze tytuł zadania (lub pole `what are you working on?`), pod nim suwak z podziałką, rząd presetów `5m 10m 25m` i menu `...` po prawej. Na dole `start` po lewej i duży licznik po prawej. Przesunięcie suwaka zmienia licznik, kliknięcie presetu od razu startuje odliczanie, kliknięcie licznika pozwala wpisać minuty.

### 03-panel-odliczanie.png
Panel w trakcie odliczania. Znacznik na suwaku jest czerwony i przesuwa się w lewo. Zamiast presetów są `cancel` i `restart`, na dole `pause` (lub `resume`) i licznik. Tytuł zadania nad suwakiem.

### 04-panel-pomodoro.png
Panel w trybie pomodoro. Nad licznikiem faza i cykl (`focus 2/4`), w przerwie znacznik i napis fazy zielone. Presety zastąpione długościami faz z ustawień. Przejście między fazami dzieje się samo, panel otwiera się przy każdej zmianie.

### 05-menu-kropki.png
Rozwinięte menu `...`: `timer` / `pomodoro`, `show floating window`, `settings...`, `quit`. Kliknięcie zmienia tryb albo otwiera okno ustawień (07).

### 06-plywajace-okienko.png
Czarne zaokrąglone okienko z dużym białym licznikiem, nad nim jednowierszowy tytuł zadania szarym tekstem. Leży nad wszystkimi oknami, można je przeciągnąć. Dane z silnika timera i z pola tytułu w panelu. Gdy timer stoi, pokazuje ostatnio ustawiony czas.

### 07-ustawienia.png
Osobne ciemne okno z sekcjami oddzielonymi liniami: timer presets (3 pola), pomodoro (focus, break, long break, cycles), alarm volume + autowyciszenie, menu bar icon (compact / expanded) + increase contrast, show floating window, launch at login. Każda zmiana zapisuje się od razu.

### 08-koniec.png
Moment końca odliczania: panel otwarty sam, licznik `0:00`, przycisk `restart`, obok systemowe powiadomienie (`time's up` / `time for a break` / `back to work` + tytuł zadania). Alarm gra do kliknięcia albo 5 sekund, jeśli włączone autowyciszenie.

## Referencje

- **Onigiri - Pomodoro & Timer (Mac)** — bierzemy cały układ panelu (suwak z podziałką, presety tekstem, `start` po lewej i duży licznik po prawej), okno ustawień, pływające czarne okienko i automatyczne pokazanie panelu po końcu odliczania. https://apps.apple.com/us/app/onigiri-pomodoro-timer/id1639917298?mt=12
- **Mój zrzut z ustawieniami Onigiri** — bierzemy listę ustawień i ich kolejność, z dodaną sekcją pomodoro i przełącznikiem pływającego okienka.
- **Zrzut ze strony Onigiri w App Store** — bierzemy wygląd stanu odliczania: czerwony znacznik na suwaku oraz `cancel` / `restart` / `pause`.

Przypomnienie: zrzuty inspiracji wrzuć do `docs/mockups/inspiracje/`.
