#!/bin/bash
set -e

VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}')

flutter clean
flutter pub get
flutter build apk --release

mkdir -p releases

cp build/app/outputs/flutter-apk/app-release.apk \
   "releases/khep-v${VERSION}.apk"

echo "Release created: releases/khep-v${VERSION}.apk"
