#!/usr/bin/env bash
# Small macOS/Linux Gradle bootstrapper. Keeps this project self-contained
# without requiring gradle-wrapper.jar in the ZIP archive.
set -euo pipefail

GRADLE_VERSION="8.9"
GRADLE_HOME_BASE="${GRADLE_USER_HOME:-$HOME/.gradle}/manual-distributions"
GRADLE_DIR="$GRADLE_HOME_BASE/gradle-$GRADLE_VERSION"
GRADLE_BIN="$GRADLE_DIR/bin/gradle"
DIST_URL="https://services.gradle.org/distributions/gradle-$GRADLE_VERSION-bin.zip"

if [[ ! -x "$GRADLE_BIN" ]]; then
  mkdir -p "$GRADLE_HOME_BASE"
  TMP_ZIP="$GRADLE_HOME_BASE/gradle-$GRADLE_VERSION-bin.$$.zip"
  TMP_DIR="$GRADLE_HOME_BASE/.gradle-$GRADLE_VERSION.tmp.$$"
  trap 'rm -f "$TMP_ZIP"; rm -rf "$TMP_DIR"' EXIT

  echo "Gradle $GRADLE_VERSION не найден. Загружаю официальный дистрибутив..."
  if ! command -v curl >/dev/null 2>&1; then
    echo "Ошибка: для загрузки Gradle нужна команда curl." >&2
    exit 1
  fi
  if ! command -v unzip >/dev/null 2>&1; then
    echo "Ошибка: для распаковки Gradle нужна команда unzip." >&2
    exit 1
  fi
  curl --fail --location --retry 3 --connect-timeout 20 "$DIST_URL" -o "$TMP_ZIP"
  mkdir -p "$TMP_DIR"
  unzip -q "$TMP_ZIP" -d "$TMP_DIR"
  rm -f "$TMP_ZIP"
  rm -rf "$GRADLE_DIR"
  mv "$TMP_DIR/gradle-$GRADLE_VERSION" "$GRADLE_DIR"
  rm -rf "$TMP_DIR"
  trap - EXIT
fi

exec "$GRADLE_BIN" "$@"
