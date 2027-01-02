[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · **日本語** · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Čeština](README.cs.md)

# XREAL One、One Pro、1S：固定解除できる21:9ウルトラワイドと滑らかなアニメーションメニュー

**バージョン 0.9.9.9 · Pilot 2.1 · システム 714**

XREALグラス用のファームウェアMODです。21:9画面が頭の動きに追従し、メニューがアニメーション付きのLiquid Glassになります。すべてグラス上で動作し、Macはインストールにのみ使います。

![21:9：固定または追従](../images/en/ultrawide.png)

**[ダウンロード：XREAL Updater 1.1（全モデルのファームウェア入り、DMG）](https://github.com/Skiters/xreal-one-firmware-mod/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## 新機能

- **21:9の固定解除。** 純正ファームウェアではウルトラワイドは空間に固定されるだけですが、ここでは2560×1080の画面が頭と一緒に動きます。メニューかXボタンの短押しで切り替えます。
- **滑らかなアニメーション。** ハイライトが項目間を滑るように移動し、変化した部分だけを再描画します。One Pro向けの中間ビルドでは、メニューの平均フレーム時間が84〜98msから10〜13msになりました。
- **Liquid Glassメニュー。** 9つのセクション、クイックパネル、映像を屈折させるガラス効果（オフにできます）。
- **画面の形状。** 平面または5段階の曲面。
- One ProとOneのメニューに**AI HDRスイッチ**（16:9、60または90Hz）。
- グラスが毎秒受け取るフレーム数を表示する**リフレッシュテスト**。

**ご注意：** 新しいメニューとアニメーションはラテン文字の言語でのみ表示されます。中国語・日本語・韓国語を選んでいる場合は純正メニューになります。新メニューを使うにはグラスの言語を English にしてください。このファームウェアではタイ語は使えません。

| メインメニュー | クイックパネル |
|---|---|
| ![メインメニュー](../images/en/menu.png) | ![クイックパネル](../images/en/quick-panel.png) |
| **画面の湾曲** | **AI HDR** |
| ![画面の湾曲](../images/en/curve.png) | ![AI HDR](../images/en/ai-hdr.png) |
| **リフレッシュレートテスト** | **21:9：固定または追従** |
| ![リフレッシュレートテスト](../images/en/refresh-test.png) | ![21:9：固定または追従](../images/en/ultrawide.png) |

*0.9.9.8のメニューコードからPCで描画した画像です（英語表示）。レンズ越しでは色や明るさが異なります。*

## ファイルの選び方

| グラス | ディスクイメージ内のファイル |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One、1S、One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

必要なもの：システム **15.1.03.714_20261119**、Pilot 2.1（純正またはLiquid Glass）、macOS 12以降のMac。Windows・Linux版インストーラは2027年1月上旬の予定です。1SではAI HDRスイッチは純正のまま、1920×1200入力ではガラスは静止し、固定解除できるのは21:9のみです。

## インストール

インストーラはMacの言語で表示されます。左下の地球アイコンのメニューで切り替えられます。

<img src="../images/updater-ja.png" alt="XREAL Updater 1.1" width="480">

1. DMGを開き、データ通信対応のUSB-Cケーブルでグラスを接続します。
2. 「XREAL純正OTAを取得」を押し、復元用に保存します。
3. 「ファイルを選択…」で、お使いのモデルのファイルを選びます。
4. 「インストール 0.9.9.9」を押し、確認が終わるまでケーブルを抜かないでください。
5. グラスでXを2回押し、フォーマット画面 → ウルトラワイド → 21:9 → 追従（Follow）を選びます。

**元に戻す：** 純正ファイルを選んで「純正に戻す」を押すか、XREALのアップデートサイトを使います。

> 実験的な非公式MODであり、XREALとは無関係です。自己責任でインストールしてください。非対応：HDR10入力、120Hzでの21:9、240Hz。

## 詳細

[詳しい説明（ロシア語）](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-firmware-mod/releases/tag/liquid-glass-0.9.9.9-all) · [インストーラのソースコード](../../mac/README.md) · [不具合を報告](https://github.com/Skiters/xreal-one-firmware-mod/issues/new)

[フォーク](https://github.com/davnozdu/xreal-one-pro-russian)でメニュー描画の帯の間の待ち時間を見つけた [@davnozdu](https://github.com/davnozdu) さんに感謝します。本MODはその修正を利用しています。
