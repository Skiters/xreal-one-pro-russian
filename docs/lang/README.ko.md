[English](../../README.md) · [Русский](../../README.ru.md) · [简体中文](README.zh.md) · [日本語](README.ja.md) · **한국어** · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Čeština](README.cs.md)

# XREAL One, One Pro, 1S: 고정 해제되는 21:9 울트라와이드와 부드러운 애니메이션 메뉴

**버전 0.9.9.9 · Pilot 2.1 · 시스템 714**

XREAL 안경용 펌웨어 모드입니다. 21:9 화면이 머리를 따라 움직이고, 메뉴가 애니메이션이 있는 Liquid Glass로 바뀝니다. 모든 기능은 안경에서 작동하며 Mac은 설치할 때만 필요합니다.

![21:9: 고정 또는 따라가기](../images/en/ultrawide.png)

**[다운로드: XREAL Updater 1.1 (모든 모델 펌웨어 포함, DMG)](https://github.com/Skiters/xreal-one-firmware-mod/releases/download/liquid-glass-0.9.9.9-all/XREAL-Updater-1.1-Liquid-Glass-0.9.9.9-macOS.dmg)**

## 새로운 기능

- **21:9 고정 해제.** 순정 펌웨어는 울트라와이드 화면을 공간에 고정만 할 수 있습니다. 여기서는 2560×1080 화면이 머리와 함께 움직입니다. 메뉴나 X 버튼 짧게 누르기로 전환합니다.
- **부드러운 애니메이션.** 선택 표시가 항목 사이를 미끄러지듯 이동하고 바뀐 영역만 다시 그립니다. One Pro용 중간 빌드에서 메뉴 평균 프레임 시간이 84–98ms에서 10–13ms로 줄었습니다.
- **Liquid Glass 메뉴.** 9개 섹션, 빠른 패널, 실시간 영상을 굴절시키는 유리 효과(끌 수 있음).
- **화면 모양.** 평면 또는 5단계 곡면.
- One Pro와 One 메뉴의 **AI HDR 스위치**(16:9, 60 또는 90Hz).
- 안경이 초당 받는 프레임 수를 보여주는 **주사율 테스트**.

**참고:** 새 메뉴와 애니메이션은 라틴 문자 언어에서만 표시됩니다. 중국어, 일본어, 한국어를 선택하면 순정 메뉴가 나타납니다. 새 메뉴를 사용하려면 안경 언어를 English로 설정하세요. 이 펌웨어에서는 태국어를 사용할 수 없습니다.

| 메인 메뉴 | 빠른 패널 |
|---|---|
| ![메인 메뉴](../images/en/menu.png) | ![빠른 패널](../images/en/quick-panel.png) |
| **화면 곡률** | **AI HDR** |
| ![화면 곡률](../images/en/curve.png) | ![AI HDR](../images/en/ai-hdr.png) |
| **주사율 테스트** | **21:9: 고정 또는 따라가기** |
| ![주사율 테스트](../images/en/refresh-test.png) | ![21:9: 고정 또는 따라가기](../images/en/ultrawide.png) |

*0.9.9.8 메뉴 코드를 컴퓨터에서 렌더링한 이미지입니다(영어 메뉴). 렌즈로 보면 색과 밝기가 다릅니다.*

## 파일 선택

| 안경 | 디스크 이미지의 파일 |
|---|---|
| **One Pro X1112010** | `OnePro-2.1-Liquid-Glass-099.9.bin` |
| **One, 1S, One Pro X1112011** | `XREAL-One-1S-Liquid-Glass-0.9.9.9.bin` |

필요 사항: 시스템 **15.1.03.714_20261119**, Pilot 2.1(순정 또는 Liquid Glass), macOS 12 이상의 Mac. Windows 및 Linux 설치 프로그램은 2027년 1월 초 예정입니다. 1S에서는 AI HDR 스위치가 순정 상태이며, 1920×1200 입력에서는 유리가 정적이고, 21:9만 고정 해제됩니다.

## 설치

설치 프로그램은 Mac의 언어를 따르며, 왼쪽 아래 지구본 메뉴에서 바꿀 수 있습니다.

<img src="../images/updater-ko.png" alt="XREAL Updater 1.1" width="480">

1. DMG를 열고 데이터 전송이 가능한 USB-C 케이블로 안경을 연결합니다.
2. «XREAL 순정 OTA 다운로드»를 눌러 복원용으로 보관합니다.
3. «파일 선택…»에서 모델에 맞는 파일을 고릅니다.
4. «설치 0.9.9.9»를 누르고 확인이 끝날 때까지 케이블을 뽑지 마세요.
5. 안경에서 X를 두 번 누른 뒤 화면 형식 → 울트라와이드 → 21:9 → 따라가기(Follow)를 선택합니다.

**원래대로:** 순정 파일을 고르고 «순정 복원»을 누르거나 XREAL 업데이트 웹사이트를 이용합니다.

> 실험적인 비공식 모드이며 XREAL과 관련이 없습니다. 설치에 따른 책임은 본인에게 있습니다. 미지원: HDR10 입력, 120Hz의 21:9, 240Hz.

## 더 보기

[자세한 설명(러시아어)](../LIQUID-GLASS.md) · [Release](https://github.com/Skiters/xreal-one-firmware-mod/releases/tag/liquid-glass-0.9.9.9-all) · [설치 프로그램 소스 코드](../../mac/README.md) · [문제 신고](https://github.com/Skiters/xreal-one-firmware-mod/issues/new)

[포크](https://github.com/davnozdu/xreal-one-pro-russian)에서 메뉴 그리기 구간 사이의 지연을 찾아낸 [@davnozdu](https://github.com/davnozdu) 님께 감사드립니다. 이 모드는 그 수정을 사용합니다.
