[English](../../README.md) · [Русский](../../README.ru.md) · **简体中文** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Čeština](README.cs.md)

# XREAL One、One Pro、1S：可解除固定的 21:9 超宽屏和流畅的动画菜单

**版本 0.9.9.9 · Pilot 2.1 · 系统 714**

XREAL 眼镜的固件模组。它让 21:9 屏幕跟随头部移动，并提供带动画的 Liquid Glass 菜单。所有功能都在眼镜上运行，Mac 只用于安装。

**[下载：XREAL Updater 1.0.1（含所有型号固件，DMG）](https://github.com/Skiters/xreal-one-pro-russian/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.0.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## 新增内容

- **解除固定的 21:9。** 原厂固件只能把超宽屏固定在空间中。在这里，2560×1080 的屏幕可以随头部移动。可在菜单中切换，或短按 X 键。
- **流畅动画。** 选中框在项目间平滑滑动，只重绘发生变化的区域。在 One Pro 的中间版本上，菜单平均帧耗时由 84–98 毫秒降至 10–13 毫秒。
- **Liquid Glass 菜单。** 九个分区、快捷面板，以及对实时画面产生折射的玻璃效果（可关闭）。
- **屏幕形状。** 平面或五档曲率。
- One Pro 和 One 的菜单中提供 **AI HDR 开关**（16:9，60 或 90 Hz）。
- **刷新率测试**，显示眼镜每秒接收的帧数。

**请注意：** 新菜单及其动画仅在拉丁字母语言下显示。选择中文、日语或韩语时显示原厂菜单。要使用新菜单，请将眼镜语言设为 English。本固件不提供泰语。

## 选择文件

| 眼镜型号 | 磁盘映像中的文件 |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One、1S、One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

要求：系统 **15.1.03.714_20261119**、Pilot 2.1（原厂或 Liquid Glass），以及 macOS 12 或更新版本的 Mac。Windows 和 Linux 安装程序计划于 2027 年 1 月初发布。1S 上 AI HDR 开关保持原厂，1920×1200 输入时玻璃为静态，仅 21:9 可解除固定。

## 安装

安装程序界面为俄语，下面按屏幕上显示的原样列出按钮。

1. 打开 DMG，用支持数据传输的 USB-C 线连接眼镜。
2. 点击「Скачать оригинал XREAL OTA」（下载 XREAL 原厂固件）并保存该文件以便恢复。
3. 点击「Выбрать файл…」（选择文件），选择对应型号的文件。
4. 点击「Установить 0.9.9.9」（安装），在检查完成前不要拔线。
5. 在眼镜上按两次 X，打开格式页面 → 超宽屏 → 21:9 → 跟随（Follow）。

**恢复原厂：** 选择原厂文件并点击「Восстановить оригинал」（恢复原厂），或使用 XREAL 更新网站。

> 这是实验性的非官方模组，与 XREAL 无关，安装风险自负。不支持：HDR10 输入、120 Hz 下的 21:9、240 Hz。

## 更多

[详细说明（俄语）](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-pro-russian/releases/tag/liquid-glass-0.9.9.9-all) · [安装程序源代码](../../mac/README.md) · [反馈问题](https://github.com/Skiters/xreal-one-pro-russian/issues/new)

感谢 [@davnozdu](https://github.com/davnozdu) 在其[分支](https://github.com/davnozdu/xreal-one-pro-russian)中发现菜单分带绘制之间的停顿，本项目采用了该修复。
