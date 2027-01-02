**English** · [Русский](README.ru.md) · [简体中文](docs/lang/README.zh.md) · [日本語](docs/lang/README.ja.md) · [한국어](docs/lang/README.ko.md) · [Deutsch](docs/lang/README.de.md) · [Français](docs/lang/README.fr.md) · [Español](docs/lang/README.es.md) · [Italiano](docs/lang/README.it.md) · [Polski](docs/lang/README.pl.md) · [Čeština](docs/lang/README.cs.md)

# XREAL One, One Pro and 1S: unpinned 21:9 ultrawide and a smooth animated menu

**Version 0.9.9.9 · Pilot 2.1 · system 714**

A firmware mod for XREAL glasses. It lets the 21:9 screen follow your head and replaces the menu with an animated Liquid Glass one. Everything runs on the glasses; a Mac is needed only to install it.

![21:9: Anchor or Follow](docs/images/en/ultrawide.png)

**[Download: XREAL Updater 1.1 with the firmware for all models (DMG)](https://github.com/Skiters/xreal-one-firmware-mod/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## What's new

- **Unpinned 21:9.** Stock firmware can only anchor the ultrawide screen in space. Here the 2560×1080 screen can move with your head. Switch in the menu, or with a short press of X.
- **Smooth animations.** The highlight glides between items and only the changed areas are redrawn. In an intermediate build on One Pro an average menu frame took 10–13 ms instead of 84–98 ms.
- **Liquid Glass menu.** Nine sections, a quick panel and glass that refracts the live video. The glass can be turned off.
- **Screen shape.** Flat or five levels of curve.
- **AI HDR switch** in the menu on One Pro and One, for 16:9 at 60 or 90 Hz.
- **Refresh test** showing how many frames per second the glasses receive.

XREAL's own menu items appear in your chosen language; the new labels are in English. The new menu and its animations are drawn for Latin-script languages. With Chinese, Japanese or Korean selected the original menu is shown. The Thai language is not available in this firmware.

| Main menu | Quick panel |
|---|---|
| ![Main menu](docs/images/en/menu.png) | ![Quick panel](docs/images/en/quick-panel.png) |
| **Screen curvature** | **AI HDR** |
| ![Screen curvature](docs/images/en/curve.png) | ![AI HDR](docs/images/en/ai-hdr.png) |
| **Refresh test** | **21:9: Anchor or Follow** |
| ![Refresh test](docs/images/en/refresh-test.png) | ![21:9: Anchor or Follow](docs/images/en/ultrawide.png) |

*Rendered on a computer from the 0.9.9.8 menu code. Colors and brightness differ through the lenses.*

## Which file

| Glasses | File on the disk image |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S and One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

Requirements: system **15.1.03.714_20261119**, Pilot 2.1 (stock or Liquid Glass) and a Mac with macOS 12 or later. Windows and Linux installers are planned for early January 2027. On 1S the AI HDR switch stays stock, the glass is static at a 1920×1200 input, and only 21:9 can be unpinned.

## Installation

The installer follows the language of your Mac; you can switch it with the globe menu at the bottom left.

<img src="docs/images/updater-en.png" alt="XREAL Updater 1.1" width="480">

1. Open the DMG and connect the glasses with a USB-C data cable.
2. Click «Download XREAL original OTA» and keep that file for going back.
3. Click «Choose file…» and pick the file for your model.
4. Click «Install 0.9.9.9» and keep the cable connected until the check finishes.
5. In the glasses press X twice, then open the format page → UltraWide → 21:9 → Follow.

**Going back:** choose the original file and click «Restore original», or use the XREAL update website.

> This is an experimental, unofficial mod, not affiliated with XREAL. You install it at your own risk. Not supported: HDR10 input, 21:9 at 120 Hz, 240 Hz.

## More

[Detailed notes (in Russian)](docs/LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-firmware-mod/releases/tag/liquid-glass-0.9.9.9-all) · [Installer source code](mac/README.md) · [Report a problem](https://github.com/Skiters/xreal-one-firmware-mod/issues/new)

Thanks to [@davnozdu](https://github.com/davnozdu) for finding the pause between menu drawing bands in their [fork](https://github.com/davnozdu/xreal-one-pro-russian); we use that fix.
