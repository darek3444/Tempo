# Tempo

Minimalistyczny timer i stoper w pasku menu Maca, który pokazuje, nad czym teraz pracuję. Aplikacja tylko dla mnie. Pełny opis: docs/brief.md.

## Stack
- Swift, SwiftUI, małe fragmenty AppKit (NSPanel) tam, gdzie SwiftUI nie wystarcza
- macOS 27.0 lub nowszy, tylko tryb ciemny
- Bez zewnętrznych pakietów, bez bazy danych. Ustawienia w @AppStorage (UserDefaults)
- Podpis automatyczny kontem osobistym (Personal Team), bez płatnego konta Apple

## Komendy
Uruchamiaj z głównego folderu Tempo/, bez cd.
- Build: xcodebuild -project Tempo/Tempo/Tempo.xcodeproj -scheme Tempo -destination 'platform=macOS' build
- Testy: xcodebuild -project Tempo/Tempo/Tempo.xcodeproj -scheme Tempo -destination 'platform=macOS' test -only-testing:TempoTests
- Aplikację do oglądania uruchamiam ja w Xcode (Cmd+R). Nie ma lintu.

## Struktura
- docs/ : brief, plan, decyzje, design, postep, mockups/ (mockups.md i Inspiracje/)
- Tempo/Tempo/Tempo.xcodeproj : projekt Xcode (schemat Tempo)
- Tempo/Tempo/Tempo/ : kod aplikacji
  - Engine/ : model timera i stopera, tylko Foundation (bez AppKit, SwiftUI i paska menu)
  - Views/ : widoki SwiftUI (panel, ustawienia, okienko)
  - Platform/ : kod zależny od macOS (NSPanel, powiadomienia, dźwięk, start przy logowaniu)
- Tempo/Tempo/TempoTests/ : testy jednostkowe silnika

## Zasady
- Teksty w aplikacji po angielsku, każdy wyraz od wielkiej litery, dokładnie według tabeli w docs/design.md i pliku Views/Strings.swift (wyjątek: jednostki typu `5m` i tytuł zadania wpisany przez użytkownika). Nowy napis dopisuj do Strings.swift, test StringsTests pilnuje reguły
- Styl wyłącznie według docs/design.md: kolory, czcionki, odstępy. Bez nowych kolorów
- Ekrany według docs/mockups/mockups.md i zrzutów w docs/mockups/Inspiracje/, z sekcją "Referencje"
- Logika timera w osobnych plikach (Engine/), niezależnych od AppKit i paska menu, pod przyszłą wersję na iPhone'a
- Odliczanie liczone z endDate, nie z tykającego licznika
- Przed większą zmianą plan i czekanie na moją akceptację
- Jedna funkcja naraz, nic spoza docs/plan.md
- Nie dodawaj pakietów ani zależności bez pytania
- Komentarze w kodzie tylko tam, gdzie są naprawdę potrzebne
- Po każdym etapie: 3-4 zdania, co powstało i dlaczego tak
- Po każdym etapie: dokładnie co kliknąć i co zobaczę po Cmd+R w Xcode
- Git robisz Ty: po każdym działającym etapie commit z krótkim opisem po polsku, potem push na prywatne repo. Tylko po moim "ok" po sprawdzeniu w Xcode. Bez force push i bez zmiany historii
- Testów UI nie rób przez `window.sendEvent` na oknach paska menu: blokuje wątek i zawiesza testy. Zdarzenia myszy przepuszczaj przez `NSApp.sendEvent` albo wywołuj metodę kontrolera
- Wynik testów sprawdzaj osobnym poleceniem przed commitem. Nie łącz `grep` z `&&` przy commicie, bo `grep` zwraca sukces także na tekst "TEST FAILED"
- Zanim poprosisz mnie o sprawdzenie w Xcode, upewnij się przez `ps`, że działa jedna kopia Tempo (Xcode, Spotlight i Aplikacje potrafią uruchomić trzy). Instalację rób z Findera, nie ze Spotlight
- Zmiany wyglądu porównuj wymiarami (px lub pt) ze zrzutem wzorca, zanim je pokażesz. Nie zgaduj proporcji
- Odpowiadaj po polsku, bez emotek, prostym językiem. Uczę się

## Nie rób
- Nie dodawaj funkcji z listy "NIE robimy teraz" w docs/plan.md
- Nie ruszaj Info.plist, uprawnień ani ustawień podpisu bez pytania
- Nie klikaj za mnie zgód systemowych (powiadomienia, start przy logowaniu)
- Nie używaj emoji w kodzie, tekstach aplikacji ani odpowiedziach

## Dokumentacja
docs/brief.md (po co), docs/plan.md (etapy, definicja ukończenia, "NIE robimy teraz"), docs/decyzje.md (stack, klucze ustawień, model stanu), docs/design.md (kolory, typografia, teksty), docs/postep.md (dziennik sesji).
