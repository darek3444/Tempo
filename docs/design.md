# Design: Tempo

Nie ma osobnego systemu stylów. Kierunek: minimalizm w stylu Onigiri. Ciemne, półprzezroczyste panele, duże cienkie cyfry, mało tekstu, wszystkie etykiety małymi literami.

Tylko tryb ciemny.

## Kolory

| Rola | HEX | Uwagi |
|---|---|---|
| Tło panelu | `#2A2A2C` | z przezroczystością ok. 85% i rozmyciem tła (systemowy materiał) |
| Tło pływającego okienka | `#000000` | pełna czerń |
| Tło pól i przycisków | `#3A3A3C` | pola w ustawieniach, presety |
| Tekst główny | `#FFFFFF` | licznik, przyciski |
| Tekst drugorzędny | `#FFFFFF` 60% | etykiety, tytuł zadania |
| Podziałka suwaka | `#FFFFFF` 25% | cienkie pionowe kreski |
| Linie podziału | `#FFFFFF` 12% | między sekcjami ustawień |
| Akcent | `#FF453A` | znacznik postępu w trakcie odliczania, faza focus |
| Sukces | `#32D74B` | faza break i long break |
| Błąd | `#FF453A` | ten sam co akcent, aplikacja prawie nie ma stanów błędu |

## Typografia

Czcionka systemowa Apple (SF Pro). W natywnej aplikacji na Maca wygląda naturalnie i nie trzeba nic dołączać, więc nie używamy Google Fonts.

Wszystkie cyfry z równą szerokością (monospaced digits), żeby licznik nie skakał.

| Element | Rozmiar | Grubość |
|---|---|---|
| Licznik w panelu | 56 pt | light |
| Licznik w pływającym okienku | 44 pt | light |
| Tytuł zadania w okienku | 13 pt | regular, 60% |
| Przyciski i presety w panelu | 17 pt | regular |
| Etykiety w ustawieniach | 15 pt | regular |
| Drobny tekst (faza, cykl) | 12 pt | regular, 60% |
| Licznik w pasku menu | systemowy rozmiar paska | medium |

## Odstępy i zaokrąglenia

- Skala odstępów: 4, 8, 12, 16, 24 pt
- Wewnętrzny margines panelu: 16 pt
- Szerokość panelu: ok. 320 pt
- Zaokrąglenie panelu: 16 pt
- Zaokrąglenie pływającego okienka: 22 pt
- Zaokrąglenie pól i przycisków: 8 pt

## Komponenty

Bez zewnętrznych bibliotek. Tylko natywne elementy SwiftUI, plus kilka własnych:

- **Suwak z podziałką** (własny): poziomy pasek gęstych kresek, biały pionowy znacznik pozycji. W trakcie odliczania znacznik czerwony i przesuwa się w lewo.
- **Presety**: sam tekst (`5m`, `10m`, `25m`), bez ramek, w jednym rzędzie.
- **Menu `...`**: w prawym górnym rogu panelu, chowa rzadsze opcje (przełącznik timer/pomodoro, pokaż okienko, ustawienia, quit).
- **Pola z strzałkami** (Stepper) w ustawieniach.
- **Checkboxy i radio** w ustawieniach: natywne, ciemne.
- **Pływające okienko**: czarny zaokrąglony prostokąt, nad nim tytuł zadania w jednym wierszu (obcięty kropkami, gdy za długi).

## Teksty w interfejsie

Po angielsku, małymi literami, maksymalnie krótko. Bez wykrzykników.

| Miejsce | Tekst |
|---|---|
| Przyciski | `start`, `pause`, `resume`, `cancel`, `restart` |
| Fazy pomodoro | `focus`, `break`, `long break` |
| Numer cyklu | `focus 2/4` |
| Pole tytułu | `what are you working on?` |
| Powiadomienie na koniec focus | `time for a break` + tytuł zadania |
| Powiadomienie na koniec przerwy | `back to work` + tytuł zadania |
| Powiadomienie na koniec timera | `time's up` + tytuł zadania |
| Menu `...` | `timer`, `pomodoro`, `show floating window`, `settings...`, `quit` |
| Ustawienia | `timer presets (min):`, `pomodoro (min):`, `alarm volume:`, `automatically mute after 5 seconds`, `menu bar icon:`, `compact`, `expanded`, `increase contrast`, `show floating window`, `launch at login` |
| Pola pomodoro w ustawieniach | `focus`, `break`, `long break`, `cycles` |

## Zasada przewodnia

Jeśli coś da się usunąć bez utraty funkcji, usuwamy. Aplikacja ma być spokojna, a nie efektowna.
