# Design: Tempo

Nie ma osobnego systemu stylów. Kierunek: minimalizm w stylu Onigiri. Ciemne, półprzezroczyste panele, duże cienkie cyfry, mało tekstu, wszystkie etykiety małymi literami.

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
| Tytuł zadania w okienku | 13 pt | regular, 60% |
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
- **Pływające okienko**: czarny zaokrąglony prostokąt z małym krzyżykiem w lewym górnym rogu, widocznym dopiero po najechaniu kursorem (chowa okienko, przywraca je menu `...`), nad licznikiem tytuł zadania w jednym wierszu (obcięty kropkami, gdy za długi).

## Teksty w interfejsie

Po angielsku, małymi literami, maksymalnie krótko. Bez wykrzykników.

| Miejsce | Tekst |
|---|---|
| Przyciski | `start`, `pause`, `resume`, `cancel`, `restart` |
| Pole tytułu | `what are you working on?` |
| Powiadomienie na koniec timera | `time's up` + tytuł zadania |
| Menu `...` | `timer`, `stopwatch`, `show floating window`, `settings...`, `quit` |
| Ustawienia | `timer presets (min):`, `alarm volume:`, `automatically mute after 5 seconds`, `menu bar icon:`, `compact`, `expanded`, `increase contrast`, `show floating window`, `launch at login` |

## Zasada przewodnia

Jeśli coś da się usunąć bez utraty funkcji, usuwamy. Aplikacja ma być spokojna, a nie efektowna.
