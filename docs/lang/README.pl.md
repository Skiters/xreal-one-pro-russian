[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · **Polski** · [Čeština](README.cs.md)

# XREAL One, One Pro i 1S: odpinany ekran 21:9 i płynnie animowane menu

**Wersja 0.9.9.9 · Pilot 2.1 · system 714**

Modyfikacja oprogramowania okularów XREAL. Ekran 21:9 może podążać za głową, a menu zastępuje animowane menu Liquid Glass. Wszystko działa w okularach; Mac jest potrzebny tylko do instalacji.

**[Pobierz: XREAL Updater 1.0.1 z oprogramowaniem dla wszystkich modeli (DMG)](https://github.com/Skiters/xreal-one-pro-russian/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.0.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## Nowości

- **Odpinany 21:9.** Fabryczne oprogramowanie potrafi tylko zakotwiczyć szeroki ekran w przestrzeni. Tutaj ekran 2560×1080 może poruszać się z głową. Przełączanie w menu lub krótkim naciśnięciem X.
- **Płynne animacje.** Podświetlenie przesuwa się między pozycjami, a odświeżane są tylko zmienione obszary. W wersji pośredniej na One Pro klatka menu trwała średnio 10–13 ms zamiast 84–98 ms.
- **Menu Liquid Glass.** Dziewięć sekcji, szybki panel i szkło załamujące obraz na żywo (można wyłączyć).
- **Kształt ekranu.** Płaski lub pięć poziomów wygięcia.
- **Przełącznik AI HDR** w menu One Pro i One (16:9 przy 60 lub 90 Hz).
- **Test odświeżania**: ile klatek na sekundę odbierają okulary.

Pozycje menu XREAL są wyświetlane w wybranym języku, a nowe napisy po angielsku. Język tajski nie jest dostępny w tym oprogramowaniu.

## Który plik

| Okulary | Plik na obrazie dysku |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S i One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

Wymagania: system **15.1.03.714_20261119**, Pilot 2.1 (fabryczny lub Liquid Glass) i Mac z macOS 12 lub nowszym. Instalatory dla Windows i Linux są planowane na początek stycznia 2027. W 1S przełącznik AI HDR pozostaje fabryczny, przy wejściu 1920×1200 szkło jest statyczne, a odpiąć można tylko 21:9.

## Instalacja

Interfejs instalatora jest po rosyjsku, dlatego przyciski podano tak, jak wyglądają na ekranie.

1. Otwórz DMG i podłącz okulary kablem USB-C do przesyłu danych.
2. Kliknij «Скачать оригинал XREAL OTA» (pobierz oryginalne oprogramowanie XREAL) i zachowaj plik na wypadek powrotu.
3. Kliknij «Выбрать файл…» (wybierz plik) i wskaż plik dla swojego modelu.
4. Kliknij «Установить 0.9.9.9» (zainstaluj) i nie odłączaj kabla do końca sprawdzania.
5. W okularach naciśnij dwa razy X, potem Format → Ultraszeroki → 21:9 → Follow.

**Powrót do oryginału:** wybierz oryginalny plik i kliknij «Восстановить оригинал» (przywróć), albo użyj strony aktualizacji XREAL.

> Eksperymentalna, nieoficjalna modyfikacja, niezwiązana z XREAL. Instalujesz na własne ryzyko. Nieobsługiwane: wejście HDR10, 21:9 przy 120 Hz, 240 Hz.

## Więcej

[Szczegółowy opis (po rosyjsku)](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-pro-russian/releases/tag/liquid-glass-0.9.9.9-all) · [Kod źródłowy instalatora](../../mac/README.md) · [Zgłoś problem](https://github.com/Skiters/xreal-one-pro-russian/issues/new)

Dziękujemy [@davnozdu](https://github.com/davnozdu) za znalezienie w swoim [forku](https://github.com/davnozdu/xreal-one-pro-russian) przerwy między pasmami rysowania menu; korzystamy z tej poprawki.
