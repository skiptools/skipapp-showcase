#!/bin/bash
# Build from committed Showcase sources without modifying the app or its signing configuration.
set -euo pipefail
cd "$(dirname "$0")"
root=$PWD
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
export SKIP_MODE=lite
unset SKIP_DEPENDENCY_ROOT SKIP_UI_PATH
for tool in git xcodebuild gradle python3; do command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }; done
repo=$(git rev-parse --show-toplevel)
revision=$(git rev-parse HEAD)
ui=3ce0d9419a5d514f9d55295efa6422fcc74aa862
mkdir -p work
cd work
echo "Showcase $revision, SkipUI $ui"
git init -q --bare skip-ui.git
if ! git -C skip-ui.git cat-file -e "$ui^{commit}" 2>/dev/null; then
    git -C skip-ui.git fetch --depth=1 https://github.com/skiptools/skip-ui.git "$ui"
fi
# Remove files that disappeared between revisions, preserving build caches.
if [[ -f .showcase-revision && $(cat .showcase-revision) != "$revision" ]]; then
    rm -rf skipapp-showcase
fi
echo "$revision" >.showcase-revision
mkdir -p skip-ui skipapp-showcase
git -C skip-ui.git archive "$ui" | tar xf - -C skip-ui
git -C "$repo" archive "$revision" -- . ':(exclude)Android/image-back' | tar xf - -C skipapp-showcase
cp ../EntryObserver.kt skip-ui/Sources/SkipUI/Skip/
nav=skip-ui/Sources/SkipUI/SkipUI/Containers/Navigation.swift
grep -q 'We place nav bars within each entry' "$nav"
sed -i '' 's|// We place nav bars within each entry.*|// SKIP INSERT: modifier = modifier.observeEntry(arguments.state.id.hashCode())|' "$nav"
cp -R ../Showcase.xcworkspace .
sed -i '' 's/^PRODUCT_BUNDLE_IDENTIFIER = .*/PRODUCT_BUNDLE_IDENTIFIER = showcase.gallery.existing/' skipapp-showcase/Skip.env
SKIP_ACTION=none xcodebuild -workspace Showcase.xcworkspace -scheme Showcase \
    -destination 'generic/platform=iOS Simulator' -derivedDataPath "$PWD/derived" \
    -skipPackagePluginValidation -disableAutomaticPackageResolution -quiet \
    SKIP_ACTION=none ONLY_ACTIVE_ARCH=YES ARCHS=arm64
(
    export BUILT_PRODUCTS_DIR="$PWD/derived/Build/Products/Debug-iphonesimulator"
    export PATH="$PWD/derived/SourcePackages/artifacts/skip/skip/skip.artifactbundle/macos:$PATH"
    cd skipapp-showcase
    gradle -p Android :app:assembleRelease -x lintVitalRelease --max-workers=6 -Pkotlin.incremental=false
    cp .build/Android/app/outputs/apk/release/app-release.apk "$root/work/showcase.apk"
)
gradle -p ../driver assembleDebug
cp ../driver/build/outputs/apk/debug/ImageDriver-debug.apk driver.apk
