#!/bin/bash
# Пробная база и страница приглашения — только на этом компьютере.
# Проект demo-umra ненастоящий: до Firebase в интернете команда не дотянется.
cd "$(dirname "$0")" || exit 1

# Эмулятору нужна Java 21 или новее.
for java in /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home; do
  [ -x "$java/bin/java" ] && export JAVA_HOME="$java" PATH="$java/bin:$PATH"
done

exec firebase emulators:start --project demo-umra \
  --import=.emulator-data --export-on-exit=.emulator-data
