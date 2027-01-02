#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

# Gradle 8.9 is not compatible with Java 25. Prefer an installed JDK 17.
if /usr/libexec/java_home -v 17 >/dev/null 2>&1; then
  export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
elif [[ -x "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/java" ]]; then
  export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
else
  echo "JDK 17 не найден. Установи JDK 17 или открой проект в Android Studio с JBR 17." >&2
  exit 1
fi
export PATH="$JAVA_HOME/bin:$PATH"

SDK_DIR="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
if [[ ! -d "$SDK_DIR" ]]; then
  echo "Android SDK не найден: $SDK_DIR" >&2
  echo "Установи Android SDK Platform 35 в Android Studio → SDK Manager." >&2
  exit 1
fi
export ANDROID_HOME="$SDK_DIR"
export ANDROID_SDK_ROOT="$SDK_DIR"
printf 'sdk.dir=%s\n' "$SDK_DIR" > local.properties

echo "Используется Java:"
java -version
echo "Используется Android SDK: $ANDROID_HOME"

./gradlew clean assembleDebug
APK="app/build/outputs/apk/debug/app-debug.apk"
if [[ -f "$APK" ]]; then
  echo "APK создан: $APK"
  open -R "$APK" 2>/dev/null || true
else
  echo "Сборка завершилась, но APK не найден: $APK" >&2
  exit 1
fi
