# Dziennik postępu: Tempo

Po każdej sesji dopisz wpis na górze listy.

## Szablon wpisu

### [data] Etap [numer]: [nazwa]
- **Zrobione:**
- **Działa / sprawdzone:**
- **Problemy:**
- **Nowe pomysły (przenieść do "NIE robimy teraz"):**
- **Następny krok:**

---

## Wpisy

### 2026-10-28 Etap 1: projekt i pasek menu
- **Zrobione:** `TempoApp` używa `MenuBarExtra` (styl `.window`) z napisem `tempo`. `ContentView` to pusty panel 320 pt, tło `#2A2A2C` 85%, margines 16 pt. `LSUIElement = YES` dodane w ustawieniach buildu (Debug i Release). Repo prywatne na GitHubie.
- **Działa / sprawdzone:** `xcodebuild build` przechodzi. Do sprawdzenia w Xcode (Cmd+R): napis w pasku menu, brak ikony w Docku, pusty panel po kliknięciu.
- **Problemy:** brak.
- **Nowe pomysły (przenieść do "NIE robimy teraz"):** brak.
- **Następny krok:** etap 2, silnik timera (Engine/, testy jednostkowe).
