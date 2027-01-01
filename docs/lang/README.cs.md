[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · **Čeština**

# XREAL One, One Pro a 1S: uvolnitelná obrazovka 21:9 a plynule animované menu

**Verze 0.9.9.9 · Pilot 2.1 · systém 714**

Úprava firmwaru brýlí XREAL. Obrazovka 21:9 může sledovat pohyb hlavy a menu nahrazuje animované menu Liquid Glass. Vše běží přímo v brýlích, Mac je potřeba jen k instalaci.

**[Stáhnout: XREAL Updater 1.0.1 s firmwarem pro všechny modely (DMG)](https://github.com/Skiters/xreal-one-pro-russian/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.0.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## Co je nového

- **Uvolněné 21:9.** Původní firmware umí širokou obrazovku jen ukotvit v prostoru. Tady se obrazovka 2560×1080 může pohybovat s hlavou. Přepíná se v menu nebo krátkým stiskem X.
- **Plynulé animace.** Zvýraznění klouže mezi položkami a překreslují se jen změněné oblasti. U průběžného sestavení pro One Pro trval snímek menu v průměru 10–13 ms místo 84–98 ms.
- **Menu Liquid Glass.** Devět sekcí, rychlý panel a sklo, které láme živé video (lze vypnout).
- **Tvar obrazovky.** Rovná nebo pět stupňů zakřivení.
- **Přepínač AI HDR** v menu One Pro a One (16:9 při 60 nebo 90 Hz).
- **Test obnovovací frekvence**: kolik snímků za sekundu brýle přijímají.

Položky menu XREAL se zobrazují ve zvoleném jazyce, nové popisky anglicky. Thajština v tomto firmwaru není k dispozici.

## Který soubor

| Brýle | Soubor na obrazu disku |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S a One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

Požadavky: systém **15.1.03.714_20261119**, Pilot 2.1 (původní nebo Liquid Glass) a Mac s macOS 12 nebo novějším. Instalátory pro Windows a Linux jsou plánovány na začátek ledna 2027. U 1S zůstává přepínač AI HDR původní, při vstupu 1920×1200 je sklo statické a uvolnit lze jen 21:9.

## Instalace

Rozhraní instalátoru je v ruštině, tlačítka jsou proto uvedena tak, jak je uvidíte.

1. Otevřete DMG a připojte brýle datovým kabelem USB-C.
2. Klikněte na «Скачать оригинал XREAL OTA» (stáhnout původní firmware XREAL) a soubor si uschovejte pro návrat.
3. Klikněte na «Выбрать файл…» (vybrat soubor) a zvolte soubor pro svůj model.
4. Klikněte na «Установить 0.9.9.9» (instalovat) a neodpojujte kabel, dokud kontrola neskončí.
5. V brýlích stiskněte dvakrát X, potom Formát → Ultraširoký → 21:9 → Follow.

**Návrat k originálu:** vyberte původní soubor a klikněte na «Восстановить оригинал» (obnovit), nebo použijte aktualizační web XREAL.

> Experimentální neoficiální úprava bez vazby na XREAL. Instalace na vlastní riziko. Nepodporováno: vstup HDR10, 21:9 při 120 Hz, 240 Hz.

## Více

[Podrobný popis (rusky)](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-pro-russian/releases/tag/liquid-glass-0.9.9.9-all) · [Zdrojový kód instalátoru](../../mac/README.md) · [Nahlásit problém](https://github.com/Skiters/xreal-one-pro-russian/issues/new)

Děkujeme [@davnozdu](https://github.com/davnozdu) za nalezení prodlevy mezi pásy vykreslování menu v jeho [forku](https://github.com/davnozdu/xreal-one-pro-russian); tuto opravu používáme.
