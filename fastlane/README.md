fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## Android

### android internal

```sh
[bundle exec] fastlane android internal
```

Собрать AAB и залить в Google Play (дорожка internal testing) вместе с «Что нового»

### android release_notes

```sh
[bundle exec] fastlane android release_notes
```

Залить «Что нового» на все языки для уже загруженной сборки (версия из pubspec). Опция: track:production

### android promote_to_production

```sh
[bundle exec] fastlane android promote_to_production
```

Промоушен уже загруженной сборки: internal -> production

----


## iOS

### ios beta

```sh
[bundle exec] fastlane ios beta
```

Собрать IPA, залить в TestFlight и записать «Что нового» во все языки версии

### ios release_notes

```sh
[bundle exec] fastlane ios release_notes
```

Записать «Что нового» во все языки версии App Store (версия из pubspec), без сборки

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
