# XREAL Updater для Mac

Установщик прошивок для XREAL One, One Pro и 1S. Написан на Swift, сторонних библиотек нет. Интерфейс на 11 языках, язык выбирается в окне. Готовое приложение: [выпуск 0.9.9.9 для всех моделей](https://github.com/Skiters/xreal-one-firmware-mod/releases/tag/liquid-glass-0.9.9.9-all).

## Сборка

Нужны macOS и Xcode или Command Line Tools.

```sh
bash mac/build.sh 1.1
```

Результат: `mac/stage/XREAL Updater.app` для Apple Silicon и Intel, macOS 12 или новее. Подпись локальная, без нотарификации Apple.

## Что где

| Путь | Содержимое |
|---|---|
| `Sources/Zip.swift`, `Package.swift` | Чтение и проверка BIN |
| `Sources/Catalog.swift`, `Resources/catalog.json` | Известные сборки, их контрольные суммы, модели и разрешённые переходы |
| `Sources/Language.swift`, `Resources/strings.json` | Языки интерфейса; исходный текст русский |
| `Sources/Glasses.swift` | Связь с очками по USB |
| `Sources/Updater.swift` | Установка, сверка, диагностика, дамп, загрузка оригинала |
| `App/` | Окно программы |
| `Tests/main.swift` | Проверки на программной модели очков |
| `Tests/window/main.swift` | Снимки окна в разных состояниях |

Программа принимает только сборки из `catalog.json`. Новую прошивку нужно сначала добавить туда.

## Проверка без очков

Приложение с ключом `--json` читает один запрос и не записывает прошивку:

```sh
echo '{"op":"bin","path":"/путь/к/файлу.bin"}' | "mac/stage/XREAL Updater.app/Contents/MacOS/XREAL Updater" --json
```

`Tests/main.swift` проверяет весь процесс записи на модели очков. Для запуска нужны BIN всех выпусков и заводские файлы Pilot, которых в репозитории нет.
