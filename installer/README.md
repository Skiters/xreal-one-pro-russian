# Building XREAL Updater for Windows

> Covers the 0.7 packages for system 603. The current release is [Liquid Glass 0.9.9.9](../README.md) for system 714; the sources of its Mac updater are in [mac](../mac/README.md), the firmware sources are not in this repository yet.

Windows stable release: 0.7.2. The current Windows entry point opens the new three-section preview. To build the preview EXE on Windows, run `./installer/build.ps1 -PreviewOnly` in PowerShell. The standalone output is `outputs/windows-preview/XREAL-Updater-Windows-Preview.exe`; users select a model-specific BIN separately.

Portable EXE; separate model-specific BINs. End-user instructions: [system 603 builds](../docs/SYSTEM-603.md).

## Build

Pinned dependencies: `requirements.txt`. Python 3.13 x64 and PyInstaller 6.22.3 were used. In the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File installer/build.ps1 -FirmwareDirectory outputs/v0.7.0 -FirmwareVersion 0.7.0
```

The directory must contain `XREAL-one-pro-Pilot2-RU-0.7.0.bin`, `XREAL-one-Pilot2-RU-0.7.0.bin`, `XREAL-1S-RU-Pilot1.9.1.bin`, and `build-report.json`. The approved translation-only One / One Pro BIN is also copied from `outputs/xreal-russian-firmware/` as `XREAL-One-OnePro-RU-Pilot1.9.1.bin`. Output: `outputs/release-0.7.2`. The EXE contains no firmware, credentials or network reporting. Release BINs are distributed as assets; vendor inputs and device backups remain local.

```powershell
python -m unittest discover -s installer -p 'test_*.py' -v
XREAL-Russian-Updater-0.7.2.exe --self-test report.json --bin selected.bin
```

`--self-test` validates the package and constructs Tk without firmware writes. `--check-device report.json --bin selected.bin` reads model, versions and ABI. `--verify-device` additionally reads installed files. These switches never flash. CLI failures write their report and return nonzero.

## Diagnostic support

GUI **Диагностика / отчёт об ошибке** shows a readable support report. Users can inspect, copy or save it as TXT. **Проверить сейчас** enumerates devices and issues version queries only; with a BIN it also validates the container, identity and required ABI by reading. It never calls `transmit` or update commands 4628/4629/4630. No serial numbers, USB paths, local file paths or machine/user names are included. No network transmission occurs.

Error reports contain `XR-<operation>-<stage>`, the original sanitized error, updater version, model/Pilot/SoC when available, BIN SHA256, and build ID. Codes identify stages, not uniquely every possible cause; the full report should accompany an issue. The latest operation is preserved when diagnostic checks follow it. Local detailed reports and stack traces remain under `%LOCALAPPDATA%/XREAL-Russian-Updater`; the shareable operation report is `support-report.txt`.

The app disables flashing while diagnostics are running. Choosing a BIN, listing devices, opening a diagnostic dialog, or starting the EXE never starts a firmware update. Device selection is bound to the exact HID path and serial internally; neither is exported in the support report. Unknown firmware targets, unsupported SoC/Pilot/SKU and mismatched CPU ABI are rejected before writing. A positive HID write alone is not success; protocol acknowledgement and full readback are required.

## Device dump

The Windows preview runs the read-only collector inside its device dump section. The standalone Windows dump tool is also available. The Mac app has the same section, implemented in Swift. See [dump contents and supported interfaces](DUMP-README.md).

## macOS

The Mac application is written in Swift and no longer uses this directory. Sources, build and tests: [mac](../mac/README.md). The Python-based Mac builds up to 0.7.2 remain in the Git history.
