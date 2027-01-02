[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · **Italiano** · [Polski](README.pl.md) · [Čeština](README.cs.md)

# XREAL One, One Pro e 1S: ultrawide 21:9 sganciato e menu con animazioni fluide

**Versione 0.9.9.9 · Pilot 2.1 · sistema 714**

Una mod del firmware degli occhiali XREAL. Lo schermo 21:9 può seguire la testa e il menu diventa un menu Liquid Glass animato. Tutto funziona negli occhiali; il Mac serve solo per installare.

![21:9: fisso o al seguito](../images/en/ultrawide.png)

**[Scarica: XREAL Updater 1.1 con il firmware per tutti i modelli (DMG)](https://github.com/Skiters/xreal-one-firmware-mod/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## Novità

- **21:9 sganciato.** Il firmware originale può solo ancorare lo schermo ultrawide nello spazio. Qui lo schermo 2560×1080 può muoversi con la testa. Si cambia dal menu o con una breve pressione di X.
- **Animazioni fluide.** L’evidenziazione scorre tra le voci e vengono ridisegnate solo le aree cambiate. In una versione intermedia su One Pro un fotogramma del menu richiedeva in media 10–13 ms invece di 84–98 ms.
- **Menu Liquid Glass.** Nove sezioni, pannello rapido e un vetro che rifrange il video dal vivo (disattivabile).
- **Forma dello schermo.** Piatto o cinque livelli di curvatura.
- **Interruttore AI HDR** nel menu di One Pro e One (16:9 a 60 o 90 Hz).
- **Test di frequenza**: fotogrammi al secondo ricevuti dagli occhiali.

Le voci di menu di XREAL appaiono nella tua lingua; le nuove etichette sono in inglese. Il thailandese non è disponibile in questo firmware.

| Menu principale | Pannello rapido |
|---|---|
| ![Menu principale](../images/en/menu.png) | ![Pannello rapido](../images/en/quick-panel.png) |
| **Curvatura dello schermo** | **AI HDR** |
| ![Curvatura dello schermo](../images/en/curve.png) | ![AI HDR](../images/en/ai-hdr.png) |
| **Test della frequenza** | **21:9: fisso o al seguito** |
| ![Test della frequenza](../images/en/refresh-test.png) | ![21:9: fisso o al seguito](../images/en/ultrawide.png) |

*Immagini generate al computer dal codice del menu 0.9.9.8, in inglese. Attraverso le lenti colori e luminosità cambiano.*

## Quale file

| Occhiali | File nell’immagine disco |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S e One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

Requisiti: sistema **15.1.03.714_20261119**, Pilot 2.1 (originale o Liquid Glass) e un Mac con macOS 12 o successivo. Gli installer per Windows e Linux sono previsti per inizio gennaio 2027. Su 1S l’interruttore AI HDR resta quello originale, il vetro è statico con ingresso 1920×1200 e si può sganciare solo il 21:9.

## Installazione

L’installer usa la lingua del tuo Mac; puoi cambiarla dal menu con il globo in basso a sinistra.

<img src="../images/updater-it.png" alt="XREAL Updater 1.1" width="480">

1. Apri il DMG e collega gli occhiali con un cavo USB-C dati.
2. Premi «Scarica l’originale XREAL» e conserva il file per tornare indietro.
3. Premi «Scegli file…» e seleziona quello del tuo modello.
4. Premi «Installa 0.9.9.9» e non staccare il cavo fino alla fine della verifica.
5. Negli occhiali premi X due volte, poi Formato → Ultrawide → 21:9 → Follow.

**Ritorno all’originale:** scegli il file originale e premi «Ripristina originale», oppure usa il sito di aggiornamento XREAL.

> Mod sperimentale e non ufficiale, non affiliata a XREAL. Installazione a proprio rischio. Non supportati: ingresso HDR10, 21:9 a 120 Hz, 240 Hz.

## Altro

[Descrizione dettagliata (in russo)](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-firmware-mod/releases/tag/liquid-glass-0.9.9.9-all) · [Codice sorgente dell’installer](../../mac/README.md) · [Segnala un problema](https://github.com/Skiters/xreal-one-firmware-mod/issues/new)

Grazie a [@davnozdu](https://github.com/davnozdu) per aver trovato nel suo [fork](https://github.com/davnozdu/xreal-one-pro-russian) la pausa tra le fasce di disegno del menu; usiamo quella correzione.
