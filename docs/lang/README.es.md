[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · **Español** · [Italiano](README.it.md) · [Polski](README.pl.md) · [Čeština](README.cs.md)

# XREAL One, One Pro y 1S: pantalla ultrapanorámica 21:9 liberada y menú con animaciones fluidas

**Versión 0.9.9.9 · Pilot 2.1 · sistema 714**

Una modificación del firmware de las gafas XREAL. La pantalla 21:9 puede seguir tu cabeza y el menú se sustituye por uno Liquid Glass animado. Todo funciona en las gafas; el Mac solo se necesita para instalar.

**[Descargar: XREAL Updater 1.0.1 con el firmware para todos los modelos (DMG)](https://github.com/Skiters/xreal-one-pro-russian/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.0.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## Novedades

- **21:9 sin anclar.** El firmware original solo puede fijar la pantalla ultrapanorámica en el espacio. Aquí la pantalla de 2560×1080 puede moverse con tu cabeza. Se cambia desde el menú o con una pulsación corta de X.
- **Animaciones fluidas.** El resaltado se desliza entre elementos y solo se redibujan las zonas que cambian. En una versión intermedia para One Pro, un fotograma del menú tardaba de media 10–13 ms en lugar de 84–98 ms.
- **Menú Liquid Glass.** Nueve secciones, panel rápido y un cristal que refracta el vídeo en directo (se puede desactivar).
- **Forma de la pantalla.** Plana o cinco niveles de curvatura.
- **Interruptor AI HDR** en el menú de One Pro y One (16:9 a 60 o 90 Hz).
- **Prueba de frecuencia**: fotogramas por segundo que reciben las gafas.

Los elementos de menú de XREAL aparecen en tu idioma; las etiquetas nuevas están en inglés. Algunas pantallas en español pueden verse con el estilo original. El tailandés no está disponible en este firmware.

## Qué archivo

| Gafas | Archivo de la imagen de disco |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S y One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

Requisitos: sistema **15.1.03.714_20261119**, Pilot 2.1 (original o Liquid Glass) y un Mac con macOS 12 o posterior. Los instaladores para Windows y Linux están previstos para principios de enero de 2027. En 1S el interruptor AI HDR sigue siendo el original, el cristal es estático con entrada 1920×1200 y solo se puede liberar el 21:9.

## Instalación

La interfaz del instalador está en ruso; los botones se muestran tal como aparecen.

1. Abre el DMG y conecta las gafas con un cable USB-C de datos.
2. Pulsa «Скачать оригинал XREAL OTA» (descargar el firmware original de XREAL) y guarda el archivo para volver atrás.
3. Pulsa «Выбрать файл…» (elegir archivo) y elige el de tu modelo.
4. Pulsa «Установить 0.9.9.9» (instalar) y no desconectes el cable hasta que termine la comprobación.
5. En las gafas pulsa X dos veces y entra en Formato → Ultrapanorámica → 21:9 → Follow.

**Volver al original:** elige el archivo original y pulsa «Восстановить оригинал» (restaurar), o usa la web de actualización de XREAL.

> Modificación experimental y no oficial, sin relación con XREAL. La instalas bajo tu responsabilidad. No compatible: entrada HDR10, 21:9 a 120 Hz, 240 Hz.

## Más

[Descripción detallada (en ruso)](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-pro-russian/releases/tag/liquid-glass-0.9.9.9-all) · [Código fuente del instalador](../../mac/README.md) · [Informar de un problema](https://github.com/Skiters/xreal-one-pro-russian/issues/new)

Gracias a [@davnozdu](https://github.com/davnozdu) por encontrar en su [fork](https://github.com/davnozdu/xreal-one-pro-russian) la pausa entre las bandas de dibujo del menú; usamos esa corrección.
