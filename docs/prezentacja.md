# Tempo: materiały do przygotowania prezentacji

Plik roboczy do przygotowania wystąpienia o Tempo. Gotowa prezentacja (12 slajdów, z notatkami prelegenta): https://claude.ai/artifact/D2mNEw6asWC497NqxkgRjW (prywatna, udostępnij ją w menu Share, jeśli ma ją zobaczyć ktoś jeszcze).

## 1. Zanim zaczniesz: ustal trzy rzeczy
- **Dla kogo:** [do uzupełnienia: znajomi, zespół, rekruter, klasa]. Od odbiorcy zależy, czy mocniej akcentować produkt (slajdy 2–8), czy sposób powstania (9–10).
- **Ile czasu:** w tej wersji zakładam około 8 do 10 minut, razem z krótkim pokazem na żywo.
- **Jedno zdanie, które ma zostać w głowie:** *Tempo to minimalistyczny timer i stoper w pasku menu Maca, który pokazuje, nad czym teraz pracuję.*

## 2. Aktualne liczby (stan na 30 października 2026)
Prezentacja zawiera starsze wartości na slajdzie "Liczby". Przed wystąpieniem popraw je według tej tabeli.

| Co | Wartość | Uwaga |
|---|---|---|
| Wersja aplikacji | 1.0 (tagi `v1.0` do `v1.0.4`) | |
| Start projektu | 28 października 2026, od 11:44 | pierwszy commit 11:57 |
| Etapy planu | 11 | wszystkie zrobione |
| Testy jednostkowe | **86** | slajd ma jeszcze 73 |
| Commity | 39 | |
| Kod aplikacji | około 1700 linii Swift w 22 plikach | |
| Kod testów | około 1150 linii w 15 plikach | |
| Rozmiar aplikacji | **1,5 MB** | slajd ma jeszcze 1,4 MB |
| Zewnętrzne pakiety | 0 | |
| Czas od założenia projektu do tagu `v1.0` | około 5,5 godziny czasu zegarowego (11:44 do 17:10) | to górna granica, w tym czasie czekałem też na Twoje sprawdzenia |
| Czas do zamknięcia wersji 1 (ikona, dokumenty, poprawki) | około 8,5 godziny czasu zegarowego (do 20:16) | jw. |

Nie podawaj liczb, których nie masz: nie znam czystego czasu pracy nad kodem ani kosztu, i nie ma ich w dokumentach.

## 3. Szkielet: 12 slajdów
Czasy są orientacyjne i dają razem około 8 minut mówienia plus pokaz.

| # | Slajd | Główna myśl | Co powiedzieć (2 zdania) | Czas |
|---|---|---|---|---|
| 1 | Tempo | O czym to jest | Tempo to mała aplikacja z paska menu Maca. Łączy timer i stoper, a nad licznikiem pokazuje tytuł zadania. | 0:30 |
| 2 | Problem | Skąd pomysł | Łatwo się rozpraszam i gubię, co miałem robić. Potrzebowałem timera z jednym kliknięciem, zawsze na oku, bez zbędnych funkcji. | 0:45 |
| 3 | Rozwiązanie | Czas w trzech miejscach | Ten sam czas widać w pasku menu, w panelu i w pływającym okienku nad innymi oknami. | 0:45 |
| 4 | Panel | Start w jednym kliknięciu | Preset od razu startuje odliczanie, suwak i wpisywanie minut dają dowolny czas, tytuł zadania stoi nad licznikiem. | 0:45 |
| 5 | Tryby | Timer i stoper | Timer odlicza w dół, stoper liczy w górę. Prawy klik w napis w pasku przełącza start, pauzę i wznowienie. | 0:45 |
| 6 | Koniec odliczania | Nie da się go przegapić | Gra szybkie pikanie, przychodzi powiadomienie z tytułem zadania i panel otwiera się sam. | 0:45 |
| 7 | Okienko | Czarne, przeciągane, skalowane | Okienko rozciągam za róg, suwakiem albo szczypaniem, a krzyżyk pojawia się dopiero po najechaniu. | 0:45 |
| 8 | Ustawienia | Spokojny wygląd | Szklane okna, duże cienkie cyfry, ustawienia zapisują się od razu. | 0:30 |
| 9 | Pod maską | Trzy warstwy | Silnik jest osobno i nie zna paska menu ani okien. Odliczanie liczy się od godziny zakończenia, więc uśpienie Maca niczego nie psuje. | 1:00 |
| 10 | Liczby | Skala przedsięwzięcia | Plan miał 11 etapów, jest 86 testów, aplikacja waży 1,5 MB i nie ma żadnych zewnętrznych pakietów. | 0:30 |
| 11 | Co dalej | Wersja na iPhone'a | Cały silnik da się przenieść bez zmian. Nowe są: działanie w tle, zapis stanu i Live Activity. | 0:45 |
| 12 | Zamknięcie | Gotowe do pracy | Tempo jest zainstalowane i startuje samo po zalogowaniu. Kod i dokumentacja są w repozytorium. | 0:15 |

Notatki prelegenta do każdego slajdu są już w samej prezentacji (widok prelegenta).

## 4. Pokaz na żywo (około 3 minuty)
Przygotuj to przed wystąpieniem, nie w trakcie:
1. Uruchom Tempo z folderu Aplikacje (nie ze Spotlight). Pole tytułu ma być puste (czyści się samo przy starcie).
2. Zamknij inne aplikacje, które pokazują powiadomienia. Sprawdź, że dźwięk jest włączony.
3. Okienko pływające jest schowane (tak startuje). Pokażesz je z menu `...`.

Przebieg:
1. **Pasek i panel.** Pokaż napis z czasem w pasku, kliknij go. Wpisz w pole tytuł, np. "Prezentacja".
2. **Czas.** Kliknij licznik, wpisz `1` i Enter, potem `Start`. Przy okazji pokaż suwak i presety.
3. **Okienko.** `...` potem `Show Floating Window`. Przeciągnij je, potem rozciągnij za dolny prawy róg, żeby było widać z tyłu sali.
4. **Prawy klik.** Kliknij napis w pasku dwoma palcami: pauza, jeszcze raz: wznowienie. Błysk na przycisku to potwierdzenie.
5. **Stoper (opcjonalnie).** `...` potem `Stopwatch`, `Start`, po kilku sekundach `Cancel`.
6. **Koniec odliczania.** Poczekaj do końca minuty: pikanie, powiadomienie z tytułem (z ikoną Tempo) i panel otwiera się sam. Alarm cichnie po kliknięciu albo po 5 sekundach.

Plan awaryjny: jeśli pokaz zawiedzie, masz makiety na slajdach 4, 7 i 8. Nie ustawiaj demo na 25 minut, użyj `1`.

## 5. Opowieść o powstaniu (jeśli odbiorców interesuje proces)
- **Plan przed kodem:** brief, plan etapów, decyzje o stosie i opis wyglądu powstały zanim ruszył pierwszy wiersz kodu. Każdy etap miał własne "sprawdzenie".
- **Najpierw silnik, potem okna:** logika timera jest w osobnych plikach i ma testy ze sztucznym zegarem. Dzięki temu pauzę, wznowienie i uśpienie Maca sprawdza się bez czekania.
- **Zmiana kursu w połowie:** pomodoro okazało się niepotrzebne i zastąpił je stoper. Zmieniłem też stos: `MenuBarExtra` nie pozwala otworzyć panelu programowo, a potrzebowałem, żeby panel otwierał się sam na koniec odliczania, więc zrobiłem własny element paska.
- **Najlepsze poprawki przyszły z oglądania:** kolejne rundy po zrzutach ekranu (wygląd menu, obwódka, krzyżyk, przesuwanie okien, ikona).
- **Pełne podsumowanie:** `docs/podsumowanie.md` (co działało, co było trudne, czego nauczyłem się do następnego projektu).

## 6. Trzy historie na "co było trudne" (do wyboru)
1. **Panel, który nie chciał się otworzyć sam.** SwiftUI ma gotowy element paska menu, ale bez funkcji programowego otwarcia. Rozwiązanie: własny element paska i panel. Wniosek: jeśli aplikacja musi sama otwierać okno, nie zaczynaj od gotowego elementu.
2. **Prawy klik, który nie działał.** Przycisk paska nie dostaje prawego kliknięcia, a symulowane zdarzenia myszy wieszały testy. Działa lokalny monitor zdarzeń, a test przepuszcza zdarzenie przez ścieżkę aplikacji.
3. **Ikona, której nie było w powiadomieniach.** Ikona w paczce była dobra, ale system trzymał starą, zastępczą w pamięci podręcznej. Pomogło dopiero wyczyszczenie pamięci ikon. Wniosek: różnicę między "mój plik jest zły" a "system trzyma starą wersję" trzeba umieć rozpoznać, zanim zacznie się poprawiać kod.

## 7. Pytania, które mogą paść (i uczciwe odpowiedzi)
- **Dlaczego nie ma tego w App Store?** To aplikacja tylko dla mnie. Podpisuje ją osobiste konto Apple, a płatne konto deweloperskie nie jest potrzebne.
- **Czy zadziała na starszym macOS?** Nie, wymaga macOS 27 lub nowszego (korzysta z nowego szklanego materiału).
- **Co się dzieje z odliczaniem po zamknięciu aplikacji?** Ginie. To świadoma decyzja na wersję 1. W wersji na iPhone'a trzeba będzie zapisywać stan.
- **Jak to testowałeś?** 86 testami jednostkowymi (silnik, formaty, okna, menu) i oglądaniem prawdziwych okien. Prawdziwych gestów (przeciąganie myszą, szczypanie) nie da się zasymulować w teście, więc te sprawdzałem ręcznie.
- **Ile to trwało?** Od założenia projektu do zainstalowanej wersji `v1.0` około 5,5 godziny czasu zegarowego jednego dnia (28 października), a do zamknięcia wersji 1 około 8,5 godziny. Kolejne poprawki (rozmiar okienka, ikona w powiadomieniach, osobny identyfikator Debug) doszły 29 i 30 października. Czystego czasu pracy nad kodem nie mierzyłem.
- **Czemu własny panel zamiast gotowego elementu?** Patrz historia 1 w punkcie 6.
- **Co dalej?** Wersja na iPhone'a: ten sam silnik, powiadomienie zaplanowane z góry, zapis stanu i Live Activity. Lista w `docs/iphone-lista.md`.

## 8. Czego nie obiecywać
- Że to gotowy produkt dla wszystkich: to aplikacja osobista, bez wsparcia, bez synchronizacji, bez historii i statystyk.
- Że odliczanie przetrwa zamknięcie aplikacji albo restart.
- Że wersja na iPhone'a jest już w toku: jest tylko lista prac i plan.

## 9. Lista kontrolna przed wystąpieniem
- [ ] Popraw na slajdzie "Liczby": 73 testy na **86**, 1,4 MB na **1,5 MB**.
- [ ] Zastąp makiety slajdów 4, 7 i 8 prawdziwymi zrzutami ekranu (opcjonalnie, wyglądają lepiej).
- [ ] Udostępnij prezentację w menu Share, jeśli ma ją zobaczyć ktoś poza Tobą.
- [ ] Uruchom Tempo z Aplikacji, sprawdź, że działa jedna kopia i że pole tytułu jest puste.
- [ ] Przećwicz pokaz z timerem na 1 minutę razem z końcem odliczania.
- [ ] Wyłącz powiadomienia innych aplikacji na czas pokazu.
- [ ] Miej pod ręką `docs/podsumowanie.md` na pytania o proces.

## 10. Gdzie co leży
- Repozytorium (prywatne): github.com/darek3444/Tempo
- Opis produktu: `docs/brief.md`, plan: `docs/plan.md`, decyzje: `docs/decyzje.md`, wygląd: `docs/design.md`
- Dziennik prac: `docs/postep.md`, podsumowanie: `docs/podsumowanie.md`
- Wersja na iPhone'a: `docs/iphone-lista.md`
- Instrukcja obsługi i instalacji: `README.md`
