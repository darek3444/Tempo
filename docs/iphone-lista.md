# Wersja na iPhone'a: lista rzeczy do zrobienia

Punkt wyjścia do planowania w czacie. Stan po v1 (28 października 2026).

## Da się przejąć bez zmian (czysty Swift, Foundation i Observation)
- `Engine/TimerEngine.swift`: stany, timer liczony z `endDate`, stoper z `startDate`, pauza i wznowienie, zdarzenia końca.
- `Engine/TimerState.swift`, `Engine/TimerMode.swift` (tryby `timer` i `stopwatch`, `TimerEvent`).
- `Engine/TimeFormat.swift`: `24:59`, `1:05:00`, `24m`, `3h 42m`, zaokrąglanie w górę dla odliczania i w dół dla stopera.
- `Engine/SliderScale.swift`: minuty na pozycję suwaka.
- Testy: `TimerEngineTests`, `StopwatchTests`, `TimeFormatTests`, `SliderScaleTests` (zależą tylko od `FakeClock`).
- Wymagany iOS 17 lub nowszy (`@Observable`). Najlepiej wydzielić folder `Engine/` do osobnego pakietu Swift (lokalnego, bez zewnętrznych zależności), żeby oba projekty używały tego samego kodu.

## Do przejęcia z poprawkami (SwiftUI, ale z elementami tylko na Maca)
- `Views/NotchedSlider.swift`: własny suwak z podziałką. Działa na iOS, zmienić rozmiary pod dotyk (większy cel) i rozważyć haptykę przy zmianie minuty.
- `ContentView.swift`: układ (tytuł, suwak, presety, przycisk, licznik). Zmienić rozmiary, usunąć `WindowDragGesture`, menu `...` zastąpić menu SwiftUI (`Menu`) albo przeniesionymi opcjami, bo własne menu AppKit odpada.
- `Views/SettingsView.swift`: `.toggleStyle(.checkbox)` i `.pickerStyle(.radioGroup)` istnieją tylko na macOS. Na iPhonie zwykła lista `Form` z `Toggle`, `Stepper`, `Slider`. Usunąć `launch at login`, `increase contrast` i `menu bar icon`.
- `Views/Theme.swift`: kolory można zostawić, szkło zamienić na `glassEffect` z SwiftUI albo materiały.
- `Views/FloatingView.swift`: logika wyświetlania czasu i tytułu do ponownego użycia w widżecie i Live Activity.

## Napisać od nowa (zależne od macOS)
- `Platform/StatusItemController.swift`, `OptionsMenu.swift`, `FloatingWindowController.swift`, `SettingsWindowController.swift`, `AppActions.swift`: na iPhonie nie ma paska menu ani pływających okien.
- `Platform/AlarmPlayer.swift`: `NSSound` zamienić na `AVAudioPlayer` (można zachować generator pikania `BeepSound`, tylko zapis do bufora zamiast NSSound) i skonfigurować `AVAudioSession`, żeby alarm grał mimo ustawienia wyciszenia tam, gdzie to dozwolone.
- `Platform/Notifier.swift`: `UserNotifications` działa też na iOS, ale zmienia się model: powiadomienie trzeba zaplanować z góry (patrz niżej).
- `Platform/LoginItem.swift`: na iOS nie ma odpowiednika, pozycja znika.
- `Platform/EndOfCountdown.swift`: sama logika (dźwięk, powiadomienie) zostaje, ale bez otwierania panelu.

## Nowe rzeczy, których na Macu nie było (to jest główna praca)
1. **Działanie w tle.** iOS zawiesza aplikację, więc zwykły timer przestaje biec. Trzeba zaplanować lokalne powiadomienie na `endDate` przy starcie timera i anulować je przy pauzie i anulowaniu. Silnik już liczy od `endDate`, więc po powrocie do aplikacji czas jest poprawny.
2. **Stan po zamknięciu aplikacji.** Na Macu w v1 zginął razem z procesem. Na iPhonie trzeba zapisywać stan (`mode`, `state`, `endDate` lub `startDate`, `duration`, `remainingWhenPaused`, `elapsedWhenPaused`) w `UserDefaults` i odtwarzać przy starcie. Dodać do silnika `Codable` na tych polach.
3. **Live Activity i Dynamic Island** (ActivityKit) jako odpowiednik napisu w pasku menu i pływającego okienka: licznik na ekranie blokady i w wyspie, z tytułem zadania.
4. **Widżet** (opcjonalnie) z ostatnim timerem i szybkim startem. Wymaga grupy aplikacji (App Group) do współdzielenia ustawień.
5. **Skróty i akcje:** App Intents do startu timera z Siri i skrótów, odpowiednik prawego kliknięcia na Macu.
6. **Dźwięk i haptyka** na koniec odliczania, z poszanowaniem trybu skupienia.
7. **Projekt Xcode:** nowy target iOS w tym samym repozytorium (albo osobny projekt używający pakietu z silnikiem), własna ikona w tym samym stylu (generator `tools/make-icon.swift` zmienić na kwadrat bez marginesu 100 pt, bo iOS sam nakłada maskę).
8. **Zmiana decyzji o stosie:** w `docs/decyzje.md` dopisać wybór iOS 17+, ActivityKit, App Intents i podpis (Personal Team wystarcza do instalacji na własnym telefonie, ale profil trzeba odnawiać co 7 dni, płatne konto usuwa ten limit).

## Kolejność prac
1. Wyciągnąć `Engine/` do pakietu i podpiąć go w obu projektach (Mac nadal działa, testy zielone).
2. Dodać do silnika zapis i odczyt stanu, z testami.
3. Prosty ekran timera i stopera na iPhonie z presetami, suwakiem i tytułem.
4. Powiadomienie zaplanowane na `endDate`, dźwięk, ustawienia.
5. Live Activity, potem widżet i skróty.
