# Tempo

Minimalistyczny timer i stoper w pasku menu Maca. Pokazuje czas w pasku, ma panel z suwakiem i presetami, tytuł zadania, na które pracuję, i czarne pływające okienko nad innymi oknami. Wzorowany na Onigiri. Aplikacja tylko dla mnie, napisana w Swift i SwiftUI.

## Jak jej używać
- Kliknij napis z czasem w pasku, żeby otworzyć panel. Preset (`5m`, `10m`, `25m`) od razu startuje odliczanie. Czas można też ustawić suwakiem albo kliknąć licznik i wpisać minuty.
- Menu `...` w panelu: przełącznik `Timer` / `Stopwatch`, `Show Floating Window`, `Settings...`, `Quit`.
- Prawy klik (dwa palce) w napis w pasku to przełącznik: start, pauza, wznowienie. Po końcu timera startuje kolejny z tym samym czasem.
- Na koniec odliczania gra wybrany dźwięk (domyślnie szybkie pikanie, do wyboru Tink, Glass i Hero z biblioteki Apple w `Settings...`, po wybraniu odtwarza się podgląd), przychodzi powiadomienie i panel otwiera się sam. Dźwięk cichnie po kliknięciu w panelu albo po 5 sekundach.
- Rozmiar pływającego okienka zmienisz suwakiem `Floating Window Size` w `Settings...` , szczypaniem dwoma palcami na okienku albo przeciągnięciem za dowolny róg okienka (od 60% do 300%, przeciwległy róg zostaje na miejscu).
- Pływające okienko startuje schowane. Przeciągasz je za tło, krzyżyk w rogu (po najechaniu) je chowa.

## Zbudowanie i instalacja od nowa (np. po zmianie Maca)
Potrzebne: Xcode (z App Store), zalogowany w nim Apple ID (darmowe konto wystarcza, projekt podpisuje się automatycznie kontem osobistym) i macOS 27 lub nowszy.

1. Pobierz repozytorium: `git clone https://github.com/darek3444/Tempo.git`
2. Otwórz `Tempo/Tempo/Tempo.xcodeproj` w Xcode. W Signing & Capabilities wybierz swój zespół (Personal Team), jeśli Xcode o to poprosi.
3. Zbuduj wersję Release z terminala, z głównego folderu repozytorium:

```bash
xcodebuild -project Tempo/Tempo/Tempo.xcodeproj -scheme Tempo -configuration Release -destination 'platform=macOS' build
```

4. Skopiuj aplikację do folderu Aplikacje (komenda znajduje świeżo zbudowaną kopię):

```bash
ditto "$(ls -d ~/Library/Developer/Xcode/DerivedData/Tempo-*/Build/Products/Release/Tempo.app | head -1)" /Applications/Tempo.app
```

   Po budowie Release system rejestruje też świeżą kopię z folderu Xcode pod tym samym identyfikatorem co zainstalowana, a to psuje ikonę w powiadomieniach (zastępcza zamiast ikony Tempo). Wyrejestruj ją od razu po skopiowaniu:

```bash
/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/LaunchServices.framework/Versions/A/Support/lsregister -u "$(ls -d ~/Library/Developer/Xcode/DerivedData/Tempo-*/Build/Products/Release/Tempo.app | head -1)"
```

5. Uruchom Tempo z Findera (Aplikacje), nie ze Spotlight. Spotlight bywa, że otwiera starą kopię z folderu DerivedData. Zatwierdź zgodę na powiadomienia.
6. W `...` potem `Settings...` zaznacz `Launch At Login` i zatwierdź zgodę w Ustawieniach systemowych. Przełącznik działa tylko w kopii z folderu Aplikacje (kopia z Xcode go nie rusza, żeby nie przepisać wpisu w systemie). Żeby sprawdzić, na którą kopię wskazuje wpis, wpisz w terminalu `sfltool dumpbtm | grep -B2 -A8 Tempo` i poszukaj linii `URL:`.

Po każdej zmianie kodu trzeba zbudować Release i skopiować aplikację od nowa (kroki 3 i 4), po zamknięciu działającej kopii (`...` potem `Quit`).

## Gdzie zmienić ustawienia domyślne
Wszystko, co da się zmienić myszą, jest w oknie `Settings...`. Wartości domyślne są w kodzie:

| Co | Gdzie |
|---|---|
| Presety 5, 10, 25 min | `ContentView.swift` i `Views/SettingsView.swift` (`preset1Minutes`, `preset2Minutes`, `preset3Minutes`) |
| Czas po starcie aplikacji (25 min) | `TempoApp.swift`, linia `engine.select(minutes: 25)` |
| Głośność alarmu 0,8, autowyciszenie po 5 s | `Views/SettingsView.swift`, `Platform/AlarmPlayer.swift` |
| Wygląd napisu w pasku (`Expanded` / `Compact`), kontrast | `Views/SettingsView.swift`, `Platform/StatusItemController.swift` |
| Rozmiary i kolory okien | `docs/design.md` (opis) oraz `Views/Theme.swift`, `ContentView.swift`, `Views/FloatingView.swift` |
| Zakres suwaka (120 min) | `Engine/SliderScale.swift` |

Pełna lista kluczy zapisywanych ustawień jest w `docs/decyzje.md`. Żeby przywrócić ustawienia fabryczne, zamknij Tempo i wpisz w terminalu:

```bash
defaults delete com.dariuszstrzepek.Tempo
```

## Testy
```bash
xcodebuild -project Tempo/Tempo/Tempo.xcodeproj -scheme Tempo -destination 'platform=macOS' test -only-testing:TempoTests
```
Testy sprawdzają silnik timera i stopera, formatowanie czasu, skalę suwaka, dźwięk, menu i zachowanie okien. Podczas testów aplikacja uruchamia się jako host testów, więc na chwilę pojawia się kopia Tempo (zamknij ją, jeśli zostanie).

## Ikona
Generuje ją skrypt `tools/make-icon.swift` (styl logo Kaizen). Po zmianie kolorów albo kształtu:

```bash
swift tools/make-icon.swift Tempo/Tempo/Tempo/Assets.xcassets/AppIcon.appiconset
```

### Zastępcza ikona w powiadomieniach
Jeśli powiadomienia pokazują jasny kwadrat z siatką zamiast ikony Tempo, a Finder pokazuje ikonę poprawnie, system trzyma starą pamięć ikon. Naprawa (z hasłem administratora, w terminalu, po kolei), a potem restart Maca:

```bash
sudo rm -rf /Library/Caches/com.apple.iconservices.store
```

```bash
sudo find /private/var/folders -name com.apple.dock.iconcache -delete 2>/dev/null
```

```bash
sudo find /private/var/folders -name com.apple.iconservices -type d -exec rm -rf {} + 2>/dev/null
```

Wcześniej sprawdź, czy w systemie nie ma kilku rejestracji aplikacji o tym samym identyfikatorze (po budowie Release wyrejestruj kopię z folderu Xcode, patrz kroki instalacji wyżej).

## Struktura
- `Tempo/Tempo/Tempo/Engine/` logika timera i stopera, tylko Foundation (do przejęcia w wersji na iPhone'a)
- `Tempo/Tempo/Tempo/Views/` widoki SwiftUI
- `Tempo/Tempo/Tempo/Platform/` kod zależny od macOS: pasek menu, okna, dźwięk, powiadomienia, start przy logowaniu
- `docs/` brief, plan, decyzje, design, dziennik postępu, podsumowanie, lista do wersji na iPhone'a
