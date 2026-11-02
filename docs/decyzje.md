# Decyzje: Tempo

## Stack
- **Język:** Swift
- **Interfejs:** SwiftUI, z małymi fragmentami AppKit tam, gdzie SwiftUI nie wystarcza
- **Narzędzie:** Xcode (darmowy, z App Store), kod pisany z Claude Code
- **System docelowy:** tylko moja wersja macOS (sprawdzić w menu Apple > Ten Mac i wpisać jako minimalną wersję w projekcie)

**Dlaczego:** aplikacja ma być natywna i siedzieć w pasku menu. SwiftUI daje to najprościej, a ta sama logika timera przyda się potem w wersji na iPhone'a.

## Kluczowe elementy techniczne

| Funkcja | Rozwiązanie |
|---|---|
| Ikona i panel w pasku menu | `NSStatusItem` + własny `NSPanel` (zmiana z `MenuBarExtra`, patrz niżej) |
| Brak ikony w Docku | `LSUIElement = YES` w Info.plist |
| Pływające okienko | `NSPanel` z AppKit: poziom `.floating`, widoczne na wszystkich Spaces, przeciągane za tło |
| Odliczanie | zapisujemy godzinę zakończenia (`endDate`), pozostały czas = `endDate - teraz`; dzięki temu uśpienie Maca nie psuje licznika |
| Odświeżanie licznika | `TimelineView` lub timer co 1 s, tylko do odświeżania widoku |
| Powiadomienia | `UserNotifications` |
| Dźwięk | dźwięk systemowy macOS (np. Glass), bez dołączania plików audio |
| Start przy logowaniu | `SMAppService.mainApp` |
| Ustawienia | `@AppStorage` (UserDefaults) |
| Testy | testy jednostkowe silnika timera w Xcode |

### Zmiana: własny element paska zamiast MenuBarExtra (2026-10-28)
`MenuBarExtra` nie ma API do programowego otwarcia panelu, a plan wymaga, żeby panel sam się otwierał na koniec odliczania (etap 8). Próby kliknięcia przycisku paska przez zdarzenia myszy nie działały, a jedna zawiesiła test. Dlatego `StatusItemController` tworzy `NSStatusItem` z napisem (cyfry o równej szerokości) i `NSPanel` pod nim, z tłem `NSVisualEffectView` i zaokrągleniem 16 pt. Przy okazji napis w pasku nie skacze.

**Zmiana (2026-10-28): stoper zamiast pomodoro.** Po pierwszym oglądaniu w Xcode tryb pomodoro okazał się niepotrzebny, więc go usunęliśmy, a w jego miejsce wszedł stoper (liczy w górę bez końca).

**Zmiana (2026-10-30): osobny identyfikator dla wersji Debug.** Kopia z Xcode i z testów ma identyfikator `com.dariuszstrzepek.Tempo.debug`, a zainstalowana (Release) `com.dariuszstrzepek.Tempo`. Wcześniej obie były jedną aplikacją dla systemu, przez co kopia Debug wpływała na ikonę w powiadomieniach (cztery rejestracje w LaunchServices), przepisywała wpis startu przy logowaniu i dzieliła z zainstalowaną kopią ustawienia. Zmiana to jedna linia w `project.pbxproj` (konfiguracja Debug aplikacji).

## Model danych

Bazy danych nie ma. Są dwa rodzaje danych.

### Ustawienia (zapisywane, `@AppStorage`)

| Klucz | Typ | Domyślnie |
|---|---|---|
| `preset1Minutes` | Int | 5 |
| `preset2Minutes` | Int | 10 |
| `preset3Minutes` | Int | 25 |
| `alarmVolume` | Double (0–1) | 0.8 |
| `autoMuteAfter5s` | Bool | true |
| `alarmSound` | String (`beep` / `tink` / `glass` / `hero`) | `beep` |
| `fullscreenTheme` | String (`onyx` / `gold` / `midnight`) | `onyx` |
| `menuBarStyle` | String (`compact` / `expanded`) | `expanded` |
| `increaseContrast` | Bool | false |
| `showFloatingWindow` | Bool | false, zerowane przy każdym starcie (okienko nie startuje z aplikacją) |
| `floatingWindowX` | Double | prawy górny róg ekranu |
| `floatingWindowY` | Double | prawy górny róg ekranu |
| `floatingWindowScale` | Double (0,6 do 3,0) | 1.0 |
| `launchAtLogin` | Bool | false |
| `taskTitle` | String | pusty, zerowany przy `quit` i przy każdym starcie aplikacji |

### Stan timera (tylko w pamięci, ginie po zamknięciu aplikacji)

| Pole | Typ | Opis |
|---|---|---|
| `mode` | enum `timer` / `stopwatch` | wybrany tryb |
| `state` | enum `idle` / `running` / `paused` / `finished` | stan odliczania |
| `elapsedWhenPaused` | TimeInterval | upłynęło, gdy stoper `paused` |
| `startDate` | Date? | początek, gdy stoper `running` |
| `duration` | TimeInterval | długość bieżącego odliczania |
| `endDate` | Date? | godzina zakończenia, gdy `running` |
| `remainingWhenPaused` | TimeInterval? | pozostały czas, gdy `paused` |

## Źródło danych
Brak zewnętrznych danych. Wszystko lokalnie na Macu.

## Hosting i instalacja
- Brak hostingu, nie ma czego wrzucać do sieci.
- Instalacja: wersja Release skopiowana do folderu Aplikacje.
- Podpis: automatyczny kontem osobistym (Personal Team) w Xcode, tak jest ustawiony projekt (wcześniej opisane błędnie jako "Sign to Run Locally"). Płatne konto deweloperskie Apple nie jest potrzebne, bo aplikacja działa tylko na moim Macu.

## Repozytorium
Prywatne repo na GitHubie. W repo nie ma żadnych prywatnych danych, ale projekt jest tylko dla mnie.

## Na później (iPhone)
Logika timera (model, stany, stoper) ma być w osobnych plikach, niezależnych od paska menu i AppKit, żeby wersja na iPhone'a mogła ją przejąć bez przepisywania.
