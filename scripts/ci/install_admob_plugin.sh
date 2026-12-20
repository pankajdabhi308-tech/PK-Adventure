#!/usr/bin/env bash
set -euo pipefail

# Pinned, checksum-verified Godot 4.3 AdMob integration dependencies.
PLUGIN_URL="https://github.com/poingstudios/godot-admob-plugin/releases/download/v4.3.1/poing-godot-admob-v4.3.1.zip"
PLUGIN_SHA256="59d005134b5275a317231582e294c7e4ae3e2242aa467459004fcd90285b20b8"
ANDROID_URL="https://github.com/poingstudios/godot-admob-plugin/releases/download/v4.3.1/poing-godot-admob-android-v4.3.0.zip"
ANDROID_SHA256="b2429ce2f10c06bec55d3de5273eec6942e4129cf64fccf730d865b5e7d0bfb6"

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

curl --fail --location --retry 2 --silent --show-error "$PLUGIN_URL" -o "$WORK_DIR/admob-editor.zip"
echo "$PLUGIN_SHA256  $WORK_DIR/admob-editor.zip" | sha256sum --check --status

curl --fail --location --retry 2 --silent --show-error "$ANDROID_URL" -o "$WORK_DIR/admob-android.zip"
echo "$ANDROID_SHA256  $WORK_DIR/admob-android.zip" | sha256sum --check --status

mkdir -p "$WORK_DIR/editor" addons/admob/android/bin
unzip -q "$WORK_DIR/admob-editor.zip" -d "$WORK_DIR/editor"
PLUGIN_CFG="$(find "$WORK_DIR/editor" -type f -path '*/addons/admob/plugin.cfg' -print -quit)"
test -n "$PLUGIN_CFG"
PLUGIN_DIR="$(dirname "$PLUGIN_CFG")"
rm -rf addons/admob
mkdir -p addons
cp -R "$PLUGIN_DIR" addons/admob

unzip -q "$WORK_DIR/admob-android.zip" -d addons/admob/android/bin
test -f addons/admob/android/bin/ads/poing_godot_admob_ads.gd
test -f addons/admob/android/bin/ads/libs/poing-godot-admob-ads-debug.aar
test -f addons/admob/android/bin/ads/libs/poing-godot-admob-core-debug.aar

echo "Pinned Godot 4.3 AdMob editor and Android dependencies installed and checksum-verified."
