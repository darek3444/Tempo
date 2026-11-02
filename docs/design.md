# Design: Tempo

Nie ma osobnego systemu stylów. Kierunek: minimalizm w stylu Onigiri. Ciemne, półprzezroczyste panele, duże cienkie cyfry, mało tekstu, wszystkie etykiety po angielsku, każdy wyraz od wielkiej litery.

Tylko tryb ciemny. Panel i ustawienia są szklane, w stylu systemu Apple, lekko przezroczyste. Pływające okienko jest czarne. Wszystkie okna można przeciągać za tło.

## Kolory

| Rola | HEX | Uwagi |
|---|---|---|
| Tło panelu, ustawień i okienka | szkło (`NSGlassEffectView`, styl Apple) | lekko przezroczyste, bez własnego koloru tła |
| Tło pływającego okienka | `#000000` | pełna czerń, bez szkła (wzór: okienko Onigiri) |
| Tło pól i przycisków | `#3A3A3C` | pola w ustawieniach, presety |
| Tekst główny | `#FFFFFF` | licznik, przyciski |
| Tekst drugorzędny | `#FFFFFF` 60% | etykiety, tytuł zadania |
| Podziałka suwaka | `#FFFFFF` 25% | cienkie pionowe kreski |
| Linie podziału | `#FFFFFF` 12% | między sekcjami ustawień |
| Akcent | `#FF453A` | znacznik postępu w trakcie odliczania |
| Błąd | `#FF453A` | ten sam co akcent, aplikacja prawie nie ma stanów błędu |

## Typografia

Czcionka systemowa Apple (SF Pro). W natywnej aplikacji na Maca wygląda naturalnie i nie trzeba nic dołączać, więc nie używamy Google Fonts.

Wszystkie cyfry z równą szerokością (monospaced digits), żeby licznik nie skakał.

| Element | Rozmiar | Grubość |
|---|---|---|
| Licznik w panelu | 44 pt | light |
| Licznik w pływającym okienku | 33 pt | light |
| Tytuł zadania w panelu | 17 pt | regular (większy niż przyciski) |
| Tytuł zadania w okienku | 13 pt bazowo, skaluje się z okienkiem | regular, 60% |
| Przyciski i presety w panelu | 15 pt | regular |
| Etykiety w ustawieniach | 13 pt | regular |
| Drobny tekst (podpisy) | 11 pt | regular, 60% |
| Licznik w pasku menu | systemowy rozmiar paska | medium |

## Odstępy i zaokrąglenia

- Skala odstępów: 4, 8, 12, 16, 24 pt
- Wewnętrzny margines panelu: 14 pt
- Szerokość panelu: 270 pt, okno ustawień 300 pt, pływające okienko 140 x 58 pt
- Zaokrąglenie panelu: 14 pt
- Zaokrąglenie pływającego okienka: 18 pt
- Zaokrąglenie pól i przycisków: 8 pt

## Komponenty

Bez zewnętrznych bibliotek. Tylko natywne elementy SwiftUI, plus kilka własnych:

- **Suwak z podziałką** (własny): poziomy pasek gęstych kresek, biały pionowy znacznik pozycji. W trakcie odliczania znacznik czerwony i przesuwa się w lewo.
- **Presety**: sam tekst (`5m`, `10m`, `25m`), bez ramek, w jednym rzędzie.
- **Menu `...`**: w prawym górnym rogu panelu, chowa rzadsze opcje (przełącznik timer/stoper, pokaż okienko, ustawienia, quit).
- **Pola z strzałkami** (Stepper) w ustawieniach.
- **Checkboxy i radio** w ustawieniach: natywne, ciemne.
- **Pływające okienko**: czarny zaokrąglony prostokąt z małym krzyżykiem w lewym górnym rogu, widocznym dopiero po najechaniu kursorem (chowa okienko, przywraca je menu `...`), nad licznikiem tytuł zadania w jednym wierszu (obcięty kropkami, gdy za długi). Rozmiar zmienia się razem ze wszystkim (napis, licznik, zaokrąglenie, krzyżyk): suwakiem `Floating Window Size` w ustawieniach, szczypaniem dwoma palcami na okienku albo przeciągnięciem za dowolny róg (kursor zmiany rozmiaru nad rogiem, róg przeciwległy zostaje na miejscu, w lewym górnym rogu łapie się skraj, bo resztę zajmuje krzyżyk). Zakres od 60% do 300% rozmiaru bazowego (140 x 58 pt), proporcje stałe.

## Teksty w interfejsie

Po angielsku, każdy wyraz od wielkiej litery (jak w menu Onigiri: `Show Floating Display`), maksymalnie krótko. Bez wykrzykników. Wyjątki: skrócone czasy (`5m`, `24m`, `3h 42m`) i tytuł zadania wpisany przez użytkownika. Wszystkie napisy są w `Views/Strings.swift`, a test `StringsTests` pilnuje reguły.

| Miejsce | Tekst |
|---|---|
| Przyciski | `Start`, `Pause`, `Resume`, `Cancel`, `Restart` |
| Pole tytułu | `What Are You Working On?` |
| Powiadomienie na koniec timera | `Time's Up` + tytuł zadania |
| Menu `...` | `Timer`, `Stopwatch`, `Show Floating Window`, `Full Screen`, `Settings...`, `Quit` |
| Pełny ekran | `Onyx`, `Gold`, `Midnight`, `Exit Full Screen`, podpowiedź `Space: Pause Or Resume  ·  Esc: Exit` |
| Ustawienia | `Timer Presets (Min):`, `Alarm Volume:`, `Alarm Sound:` (`Beep`, `Tink`, `Glass`, `Hero`), `Automatically Mute After 5 Seconds`, `Menu Bar Icon:`, `Compact`, `Expanded`, `Increase Contrast`, `Show Floating Window`, `Launch At Login` |

## Pełny ekran
Okno bez ramki na cały ekran, nad paskiem menu. Licznik ma wysokość ok. 42% ekranu (lub 20% szerokości, co mniejsze), czcionka Light, cyfry o stałej szerokości. Nad licznikiem tytuł zadania, pod nim przyciski w kształcie kapsuły (Start; Cancel, Restart, Pause/Resume; po końcu Restart). Spacja przełącza start/pauza/wznów, Esc zamyka. Trzy kropki w prawym dolnym rogu zmieniają styl, krzyżyk w prawym górnym zamyka.

| Styl | Tło | Cyfry | Tekst pomocniczy |
|---|---|---|---|
| Onyx | `#000000` | `#FFFFFF` | `#999999` |
| Gold | `#14130F` | `#F2CE6B` | `#A8A292` |
| Midnight | `#0B1426` | `#E6F0FF` | `#8FA3C2` |

Kontrast cyfr do tła co najmniej 7:1, tekstu pomocniczego co najmniej 4,5:1 (pilnuje test).

## Zasada przewodnia

Jeśli coś da się usunąć bez utraty funkcji, usuwamy. Aplikacja ma być spokojna, a nie efektowna.
