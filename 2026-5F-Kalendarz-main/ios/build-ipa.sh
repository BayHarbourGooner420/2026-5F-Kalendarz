#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
swiftc -swift-version 5 KalendarzApp/Models.swift Tests/main.swift -o build/check
TZ=Europe/Warsaw ./build/check
xcodegen generate
xcodebuild -project Kalendarz.xcodeproj -scheme Kalendarz -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$PWD/build/DerivedData" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/Payload"
cp -R build/DerivedData/Build/Products/Release-iphoneos/Kalendarz.app "$stage/Payload/"
test -x "$stage/Payload/Kalendarz.app/Kalendarz"
(cd "$stage" && zip -qry Kalendarz-unsigned.ipa Payload)
mv "$stage/Kalendarz-unsigned.ipa" build/
unzip -tq build/Kalendarz-unsigned.ipa
