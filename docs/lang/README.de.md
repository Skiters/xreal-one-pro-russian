[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Deutsch** · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Čeština](README.cs.md)

# XREAL One, One Pro und 1S: lösbares 21:9-Ultrawide und ein flüssig animiertes Menü

**Version 0.9.9.9 · Pilot 2.1 · System 714**

Eine Firmware-Mod für XREAL-Brillen. Der 21:9-Bildschirm kann deinem Kopf folgen, und das Menü wird durch ein animiertes Liquid-Glass-Menü ersetzt. Alles läuft auf der Brille; der Mac wird nur zur Installation gebraucht.

![21:9: fixiert oder mitbewegt](../images/en/ultrawide.png)

**[Download: XREAL Updater 1.1 mit Firmware für alle Modelle (DMG)](https://github.com/Skiters/xreal-one-firmware-mod/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## Neu

- **21:9 ohne Fixierung.** Die Originalfirmware kann den Ultrawide-Bildschirm nur im Raum verankern. Hier kann sich der 2560×1080-Bildschirm mit dem Kopf bewegen. Umschalten im Menü oder mit kurzem Druck auf X.
- **Flüssige Animationen.** Die Markierung gleitet zwischen den Einträgen, und nur geänderte Bereiche werden neu gezeichnet. In einem Zwischenstand auf der One Pro dauerte ein Menübild im Schnitt 10–13 ms statt 84–98 ms.
- **Liquid-Glass-Menü.** Neun Bereiche, ein Schnellmenü und Glas, das das laufende Video bricht (abschaltbar).
- **Bildschirmform.** Flach oder fünf Krümmungsstufen.
- **AI-HDR-Schalter** im Menü bei One Pro und One (16:9 bei 60 oder 90 Hz).
- **Bildratentest**: zeigt, wie viele Bilder pro Sekunde die Brille empfängt.

Die Menüeinträge von XREAL erscheinen in deiner Sprache, die neuen Beschriftungen auf Englisch. Thai ist in dieser Firmware nicht verfügbar.

| Hauptmenü | Schnellmenü |
|---|---|
| ![Hauptmenü](../images/en/menu.png) | ![Schnellmenü](../images/en/quick-panel.png) |
| **Bildschirmkrümmung** | **AI HDR** |
| ![Bildschirmkrümmung](../images/en/curve.png) | ![AI HDR](../images/en/ai-hdr.png) |
| **Bildratentest** | **21:9: fixiert oder mitbewegt** |
| ![Bildratentest](../images/en/refresh-test.png) | ![21:9: fixiert oder mitbewegt](../images/en/ultrawide.png) |

*Am Computer aus dem Menücode von 0.9.9.8 gerendert, Menüsprache Englisch. Durch die Linsen wirken Farben und Helligkeit anders.*

## Welche Datei

| Brille | Datei im Disk-Image |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S und One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

Voraussetzungen: System **15.1.03.714_20261119**, Pilot 2.1 (original oder Liquid Glass) und ein Mac mit macOS 12 oder neuer. Installer für Windows und Linux sind für Anfang Januar 2027 geplant. Auf der 1S bleibt der AI-HDR-Schalter original, das Glas ist bei 1920×1200 statisch, und nur 21:9 lässt sich lösen.

## Installation

Der Installer nutzt die Sprache deines Mac; unten links lässt sie sich über das Globus-Menü ändern.

<img src="../images/updater-de.png" alt="XREAL Updater 1.1" width="480">

1. DMG öffnen und die Brille mit einem USB-C-Datenkabel verbinden.
2. Auf «XREAL-Original laden» klicken (originale XREAL-Firmware laden) und die Datei für die Rückkehr aufbewahren.
3. Auf «Datei wählen…» klicken (Datei wählen) und die Datei für dein Modell auswählen.
4. Auf «Installieren: 0.9.9.9» klicken (installieren) und das Kabel bis zum Ende der Prüfung stecken lassen.
5. In der Brille zweimal X drücken, dann Format → Ultrawide → 21:9 → Follow.

**Zurück zum Original:** Originaldatei wählen und «Original wiederherstellen» klicken, oder die XREAL-Update-Website nutzen.

> Experimentelle, inoffizielle Mod ohne Verbindung zu XREAL. Installation auf eigenes Risiko. Nicht unterstützt: HDR10-Eingang, 21:9 bei 120 Hz, 240 Hz.

## Mehr

[Ausführliche Beschreibung (Russisch)](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-firmware-mod/releases/tag/liquid-glass-0.9.9.9-all) · [Quellcode des Installers](../../mac/README.md) · [Problem melden](https://github.com/Skiters/xreal-one-firmware-mod/issues/new)

Dank an [@davnozdu](https://github.com/davnozdu), der in seinem [Fork](https://github.com/davnozdu/xreal-one-pro-russian) die Pause zwischen den Zeichenstreifen des Menüs gefunden hat; wir nutzen diese Korrektur.
