#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_SERIAL:?Set ANDROID_SERIAL to one device from adb devices}"
adb -s "$ANDROID_SERIAL" install -r work/showcase.apk
adb -s "$ANDROID_SERIAL" install -r work/driver.apk
echo 'Open the newly installed Showcase, choose the Showcase tab, search for image and dismiss the keyboard. Leave the filtered list on screen.'
