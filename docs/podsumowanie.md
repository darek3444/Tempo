# Podsumowanie: Tempo v1

28 października 2026. Cały projekt od pierwszej sesji do instalacji w jeden dzień, 11 etapów z planu plus kilka rund poprawek po oglądaniu w Xcode.

## Co działało
- **Silnik w osobnych plikach.** Odliczanie liczone z `endDate`, zegar wstrzykiwany do klasy. Dzięki temu testy przesuwają czas i sprawdzają pauzę, wznowienie, uśpienie Maca i stoper bez czekania. 55 testów, wszystkie zielone.
- **Jeden etap, plan, test, dokumentacja, commit.** Plik `postep.md` prowadzony po każdym kroku pozwolił odtworzyć, co i dlaczego zostało zrobione.
- **Sprawdzanie wyglądu bez oczu użytkownika.** Test renderujący prawdziwe okna do PNG (`bitmapImageRepForCachingDisplay`) i wyciągający obrazy z wyniku testu (`xcresulttool export attachments`) pozwolił obejrzeć panel, ustawienia i okienko przed każdym pokazaniem. `ImageRenderer` nadaje się tylko do widoków SwiftUI bez kontrolek AppKit.
- **Zrzuty z Xcode od użytkownika.** Najszybszy sposób na poprawki wyglądu. Cztery rundy poprawek wystarczyły, bo każda zaczynała się od zrzutu.
- **Zbadanie Onigiri z dysku.** `Info.plist`, napisy z binarki i strona App Store potwierdziły, że nie ma tam funkcji poza naszym zakresem.

## Co było trudne
- **`MenuBarExtra` nie otwiera się programowo.** Plan wymagał, żeby panel sam się otwierał na koniec odliczania. Próby symulowanego kliknięcia zawiesiły dwa testy. Rozwiązaniem był własny `NSStatusItem` i `NSPanel`, co kosztowało zmianę stosu w połowie projektu.
- **Prawy klik w element paska.** Akcja przycisku nie dostawała prawego kliknięcia, a bezpośrednie `window.sendEvent` blokowało wątek. Działa lokalny monitor zdarzeń (`addLocalMonitorForEvents`), a testuje się go przez `NSApp.sendEvent`.
- **Przesuwanie okien.** `isMovableByWindowBackground` nie działa na widoku SwiftUI, bo ten przechwytuje kliknięcia. Rozwiązanie: `DraggableHostingView` dla okna bez kontrolek i `WindowDragGesture` dla okien z przyciskami. Krzyżyk w okienku musiał być osobnym przyciskiem AppKit.
- **Szkło (`NSGlassEffectView`) w prostokątnym oknie.** Szare rogi, dopóki zawartość nie dostała kontenera z zaokrągleniem i obcięciem. Czarna ramka okien to był cień okna.
- **Menu `...`.** Systemowe menu zawsze podświetla kolorem akcentu i `Picker` dodawał pustą przestrzeń na górze. Własne wiersze menu (`NSMenuItem.view`) rozwiązały oba problemy.
- **Moje błędy.** Jeden commit trafił na GitHub z aplikacją, która wywalała się przy starcie (`NSApp` bywa puste w `init` aplikacji), bo komenda łączyła testy z commitem przez `grep`, który zwrócił sukces na tekst "TEST FAILED". Naprawione od razu, ale nie powinno się zdarzyć: wynik testów trzeba sprawdzać osobno przed commitem.
- **Dwie kopie aplikacji.** Play w Xcode, Spotlight i testy uruchamiały różne kopie (DerivedData Debug, Release, Aplikacje). Powodowało to dwa liczniki w pasku i ryzyko zarejestrowania złej kopii przy `launch at login`.
- **Losowe testy.** Panel chowa się po utracie fokusu, więc test oparty o czekanie bywał chwiejny przy używanym Macu.

## Co dodać do mojego systemu stylów
- **Szklany panel:** `NSGlassEffectView` w kontenerze z `cornerRadius` i `masksToBounds` (bez tego szare rogi), bez własnego tła SwiftUI, `hasShadow = false` jeśli widać czarną ramkę.
- **Pływające okienko:** pełna czerń, rogi 18 pt, licznik 33 pt light, krzyżyk widoczny dopiero po najechaniu, całe okno przeciągane za tło.
- **Menu rozwijane:** własne wiersze z białym podświetleniem (biały 92%, czarny tekst) zamiast systemowego niebieskiego, bez nagłówka.
- **Obwódka napisu w pasku (increase contrast):** szerokość napisu plus 14 pt, wysokość 15 pt, zaokrąglenie 6 pt, grubość 1 pt.
- **Ikona (styl Kaizen):** ciepła czerń `#2A2720` do `#12110D`, złoto `#F2CE6B` do `#B88829`, biel `#FBF8EE` do `#E6E0CF`, złoty punkt w złotym pierścieniu i biały łuk po prawej, cała grupa wyśrodkowana, kwadrat 824 z 1024 pt z cieniem. Generator w `tools/make-icon.swift` można skopiować do kolejnych projektów.
- **Rozmiary okna z paska:** szerokość 270 pt, margines 14 pt, licznik 44 pt, przyciski 15 pt, ustawienia 300 pt.
- **Czcionka paska:** rozmiar paska minus 1,5 pt, cyfry o równej szerokości, żeby napis nie skakał.

## Co poprawić w promptach na następny projekt
- **Rozstrzygnąć na początku, czy aplikacja musi sama otwierać panel.** Jeśli tak, od razu `NSStatusItem` i własny panel, nie `MenuBarExtra`.
- **Dopisać zasadę o testach przed commitem:** "wynik testów sprawdzaj osobnym poleceniem, commit tylko po zielonych". Łączenie przez `&&` z `grep` ukryło porażkę.
- **Zasada o jednej kopii aplikacji:** w szablonie wpisać, że przed każdym sprawdzeniem trzeba zatrzymać wszystkie kopie, a instalację robić z Findera. Dopisać krok czyszczenia DerivedData przed pierwszą instalacją.
- **Przyciski odpowiedzi "jest problem" bez opisu** kosztują rundę pytań. W szablonie poprosić o numer punktu i zrzut ekranu.
- **Wygląd do ustalenia wcześniej:** szkło kontra pełne tło, rozmiary okien i podświetlenie menu wyszły dopiero przy oglądaniu. Dobrze mieć je w `design.md` przed etapem 1, razem z zrzutem wzorca.
- **Szablon definicji ukończenia z podziałem na "sprawdzone testem" i "sprawdzone przez użytkownika".** Dziś część punktów (uśpienie Maca, pełny ekran, powiadomienie) nie ma pewnego potwierdzenia.
- **Podpisywanie:** w `decyzje.md` stało "Sign to Run Locally", a projekt używa automatycznego podpisu kontem osobistym (Personal Team). Wpisać prawdziwy sposób od razu.
- **Dłuższy plan na jeden dzień:** wszystkie 11 etapów weszło, bo etapy 2, 3 i 6 były małe. Termin "dziś" działa, jeśli nie ma zasady "jeden etap na sesję".
- **Zdecydować wcześniej, co dzieje się ze stanem po zamknięciu aplikacji.** W v1 odliczanie ginie przy zamknięciu, w wersji na iPhone'a to będzie wymóg.
