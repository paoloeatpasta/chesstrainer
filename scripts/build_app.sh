#!/bin/bash
# Build, sign, verify (and optionally install) a CLT-only SwiftUI .app bundle.
# Usage: build_app.sh <project_dir> <AppName> [install]
# Expects: <project_dir>/src/*.swift, <project_dir>/build/<AppName>.app with
# Contents/Info.plist and Contents/Resources/ already in place.
set -euo pipefail
PROJ="$1"; APP="$2"; DO_INSTALL="${3:-}"
SDK=$(xcrun --show-sdk-path)
BUNDLE="$PROJ/build/$APP.app"
mkdir -p "$BUNDLE/Contents/MacOS"
swiftc -O -parse-as-library -sdk "$SDK" \
  -framework SwiftUI -framework AppKit -framework Foundation \
  "$PROJ"/src/*.swift -o "$BUNDLE/Contents/MacOS/$APP"
codesign --force --sign - --deep "$BUNDLE"
codesign --verify "$BUNDLE"
echo "BUNDLE OK: $BUNDLE"
if [ "$DO_INSTALL" = "install" ]; then
  rm -rf "/Applications/$APP.app"
  cp -R "$BUNDLE" "/Applications/$APP.app"
  codesign --verify "/Applications/$APP.app"
  echo "INSTALLED: /Applications/$APP.app"
fi
