[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · **Čeština**

# XREAL One, One Pro a 1S: uvolnitelná obrazovka 21:9 a plynule animované menu

**Verze 0.9.9.9 · Pilot 2.1 · systém 714**

Úprava firmwaru brýlí XREAL. Obrazovka 21:9 může sledovat pohyb hlavy a menu nahrazuje animované menu Liquid Glass. Vše běží přímo v brýlích, Mac je potřeba jen k instalaci.

![21:9: ukotvený nebo sledující](../images/en/ultrawide.png)

**[Stáhnout: XREAL Updater 1.1 s firmwarem pro všechny modely (DMG)](https://github.com/Skiters/xreal-one-firmware-mod/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## Co je nového

- **Uvolněné 21:9.** Původní firmware umí širokou obrazovku jen ukotvit v prostoru. Tady se obrazovka 2560×1080 může pohybovat s hlavou. Přepíná se v menu nebo krátkým stiskem X.
- **Plynulé animace.** Zvýraznění klouže mezi položkami a překreslují se jen změněné oblasti. U průběžného sestavení pro One Pro trval snímek menu v průměru 10–13 ms místo 84–98 ms.
- **Menu Liquid Glass.** Devět sekcí, rychlý panel a sklo, které láme živé video (lze vypnout).
- **Tvar obrazovky.** Rovná nebo pět stupňů zakřivení.
- **Přepínač AI HDR** v menu One Pro a One (16:9 při 60 nebo 90 Hz).
- **Test obnovovací frekvence**: kolik snímků za sekundu brýle přijímají.

Položky menu XREAL se zobrazují ve zvoleném jazyce, nové popisky anglicky. Thajština v tomto firmwaru není k dispozici.

| Hlavní nabídka | Rychlý panel |
|---|---|
| ![Hlavní nabídka](../images/en/menu.png) | ![Rychlý panel](../images/en/quick-panel.png) |
| **Zakřivení obrazovky** | **AI HDR** |
| ![Zakřivení obrazovky](../images/en/curve.png) | ![AI HDR](../images/en/ai-hdr.png) |
| **Test frekvence** | **21:9: ukotvený nebo sledující** |
| ![Test frekvence](../images/en/refresh-test.png) | ![21:9: ukotvený nebo sledující](../images/en/ultrawide.png) |

*Obrázky vykreslené na počítači z kódu nabídky 0.9.9.8, v angličtině. Přes čočky se barvy a jas liší.*

## Který soubor

| Brýle | Soubor na obrazu disku |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S a One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

Požadavky: systém **15.1.03.714_20261119**, Pilot 2.1 (původní nebo Liquid Glass) a Mac s macOS 12 nebo novějším. Instalátory pro Windows a Linux jsou plánovány na začátek ledna 2027. U 1S zůstává přepínač AI HDR původní, při vstupu 1920×1200 je sklo statické a uvolnit lze jen 21:9.

## Instalace

Instalátor používá jazyk vašeho Macu; změnit ho lze v nabídce s glóbusem vlevo dole.

<img src="../images/updater-cs.png" alt="XREAL Updater 1.1" width="480">

1. Otevřete DMG a připojte brýle datovým kabelem USB-C.
2. Klikněte na «Stáhnout originál XREAL» a soubor si uschovejte pro návrat.
3. Klikněte na «Vybrat soubor…» a zvolte soubor pro svůj model.
4. Klikněte na «Instalovat 0.9.9.9» a neodpojujte kabel, dokud kontrola neskončí.
5. V brýlích stiskněte dvakrát X, potom Formát → Ultraširoký → 21:9 → Follow.

**Návrat k originálu:** vyberte původní soubor a klikněte na «Obnovit originál», nebo použijte aktualizační web XREAL.

> Experimentální neoficiální úprava bez vazby na XREAL. Instalace na vlastní riziko. Nepodporováno: vstup HDR10, 21:9 při 120 Hz, 240 Hz.

## Více

[Podrobný popis (rusky)](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-firmware-mod/releases/tag/liquid-glass-0.9.9.9-all) · [Zdrojový kód instalátoru](../../mac/README.md) · [Nahlásit problém](https://github.com/Skiters/xreal-one-firmware-mod/issues/new)

Děkujeme [@davnozdu](https://github.com/davnozdu) za nalezení prodlevy mezi pásy vykreslování menu v jeho [forku](https://github.com/davnozdu/xreal-one-pro-russian); tuto opravu používáme.
