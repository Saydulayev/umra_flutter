# Тексты «Что нового» для App Store и Google Play

Одна папка на версию (как `version:` в `pubspec.yaml`, без `+build`), внутри — по файлу на язык:

```
fastlane/release_notes/4.4.4/ru.txt
fastlane/release_notes/4.4.4/en.txt
...
```

Имя файла — код языка (`ru`, `en`, `ar`, `de`, `fr`, `id`, `tr`, `ur`). Он подходит ко всем
локалям магазина с этим языком (`en` → `en-US`, `en-GB`…; `de` → `de-DE`). Языкам магазина без
своего файла достаётся текст из `en.txt`.

Лимиты: Google Play — 500 символов на язык, App Store — 4000.

Залить тексты:

```bash
bundle exec fastlane ios release_notes        # App Store Connect, версия из pubspec
bundle exec fastlane android release_notes    # Google Play, уже загруженная сборка (internal)
```

`ios beta` и `android internal` заливают их сами, если папка для текущей версии есть.
