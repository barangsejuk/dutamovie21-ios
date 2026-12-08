#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "== Generating Xcode project =="
xcodegen generate

echo "== Building Release iphoneos (arm64) =="
rm -rf build/DerivedData build/Payload dist
xcodebuild build \
  -project DutaMovie21.xcodeproj \
  -scheme DutaMovie21 \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build/DerivedData \
  ARCHS=arm64 \
  ONLY_ACTIVE_ARCH=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  AD_HOC_CODE_SIGNING_ALLOWED=YES

APP_SRC="build/DerivedData/Build/Products/Release-iphoneos/DutaMovie21.app"
if [ ! -d "$APP_SRC" ]; then
  echo "ERROR: DutaMovie21.app not found at $APP_SRC"
  exit 1
fi
if [ ! -f "$APP_SRC/Assets.car" ]; then
  echo "ERROR: Assets.car not compiled inside DutaMovie21.app"
  exit 1
fi

echo "== Staging Payload and sealing entitlements with ldid =="
mkdir -p build/Payload dist
cp -R "$APP_SRC" build/Payload/DutaMovie21.app

ldid -SApp/DutaMovie21.entitlements "build/Payload/DutaMovie21.app/DutaMovie21"

echo "== Creating DutaMovie21-1.1.2-ios.ipa =="
ditto -c -k --sequesterRsrc --keepParent build/Payload dist/DutaMovie21-1.1.2-ios.ipa

ls -lh dist/DutaMovie21-1.1.2-ios.ipa
unzip -l dist/DutaMovie21-1.1.2-ios.ipa | head -n 40
