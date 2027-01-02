[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · **Français** · [Español](README.es.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Čeština](README.cs.md)

# XREAL One, One Pro et 1S : écran ultralarge 21:9 détachable et menu aux animations fluides

**Version 0.9.9.9 · Pilot 2.1 · système 714**

Un mod du firmware des lunettes XREAL. L’écran 21:9 peut suivre votre tête et le menu devient un menu Liquid Glass animé. Tout fonctionne dans les lunettes ; le Mac ne sert qu’à l’installation.

![21:9 : fixe ou suivi](../images/en/ultrawide.png)

**[Télécharger : XREAL Updater 1.1 avec le firmware pour tous les modèles (DMG)](https://github.com/Skiters/xreal-one-firmware-mod/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## Nouveautés

- **21:9 détaché.** Le firmware d’origine ne peut que fixer l’écran ultralarge dans l’espace. Ici, l’écran 2560×1080 peut suivre la tête. Bascule depuis le menu ou par un appui court sur X.
- **Animations fluides.** La sélection glisse d’un élément à l’autre et seules les zones modifiées sont redessinées. Sur une version intermédiaire pour One Pro, une image du menu prenait en moyenne 10–13 ms au lieu de 84–98 ms.
- **Menu Liquid Glass.** Neuf sections, un panneau rapide et un verre qui réfracte la vidéo en direct (désactivable).
- **Forme de l’écran.** Plat ou cinq niveaux de courbure.
- **Interrupteur AI HDR** dans le menu des One Pro et One (16:9 à 60 ou 90 Hz).
- **Test de fréquence** : nombre d’images par seconde reçues par les lunettes.

Les éléments de menu XREAL s’affichent dans votre langue ; les nouveaux libellés sont en anglais. Le thaï n’est pas disponible dans ce firmware.

| Menu principal | Panneau rapide |
|---|---|
| ![Menu principal](../images/en/menu.png) | ![Panneau rapide](../images/en/quick-panel.png) |
| **Courbure de l’écran** | **AI HDR** |
| ![Courbure de l’écran](../images/en/curve.png) | ![AI HDR](../images/en/ai-hdr.png) |
| **Test de fréquence** | **21:9 : fixe ou suivi** |
| ![Test de fréquence](../images/en/refresh-test.png) | ![21:9 : fixe ou suivi](../images/en/ultrawide.png) |

*Rendu sur ordinateur à partir du code du menu 0.9.9.8, en anglais. Couleurs et luminosité diffèrent à travers les verres.*

## Quel fichier

| Lunettes | Fichier de l’image disque |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S et One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

Prérequis : système **15.1.03.714_20261119**, Pilot 2.1 (d’origine ou Liquid Glass) et un Mac sous macOS 12 ou plus récent. Les installateurs Windows et Linux sont prévus début janvier 2027. Sur 1S, l’interrupteur AI HDR reste celui d’origine, le verre est statique en entrée 1920×1200 et seul le 21:9 peut être détaché.

## Installation

L’installateur suit la langue de votre Mac ; le menu globe en bas à gauche permet d’en changer.

<img src="../images/updater-fr.png" alt="XREAL Updater 1.1" width="480">

1. Ouvrez le DMG et branchez les lunettes avec un câble USB-C de données.
2. Cliquez sur «Télécharger l’original XREAL» et conservez ce fichier pour revenir en arrière.
3. Cliquez sur «Choisir un fichier…» et prenez celui de votre modèle.
4. Cliquez sur «Installer 0.9.9.9» et laissez le câble branché jusqu’à la fin de la vérification.
5. Dans les lunettes, appuyez deux fois sur X puis Format → Ultralarge → 21:9 → Follow.

**Retour à l’origine :** choisissez le fichier d’origine et cliquez sur «Restaurer l’original», ou utilisez le site de mise à jour XREAL.

> Mod expérimental et non officiel, sans lien avec XREAL. Installation à vos risques. Non pris en charge : entrée HDR10, 21:9 à 120 Hz, 240 Hz.

## En savoir plus

[Description détaillée (en russe)](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-firmware-mod/releases/tag/liquid-glass-0.9.9.9-all) · [Code source de l’installateur](../../mac/README.md) · [Signaler un problème](https://github.com/Skiters/xreal-one-firmware-mod/issues/new)

Merci à [@davnozdu](https://github.com/davnozdu), qui a trouvé dans son [fork](https://github.com/davnozdu/xreal-one-pro-russian) la pause entre les bandes de dessin du menu ; nous utilisons ce correctif.
