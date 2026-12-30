#!/bin/bash
set -e

# Automatically increment the build number (the +N suffix) for every release.
# Pass --no-bump to rebuild the current version without changing it.
if [ "$1" != "--no-bump" ]; then
  CURRENT_VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}')
  VERSION_NAME="${CURRENT_VERSION%%+*}"
  BUILD_NUMBER="${CURRENT_VERSION##*+}"
  if [ "$BUILD_NUMBER" = "$CURRENT_VERSION" ] || ! [[ "$BUILD_NUMBER" =~ ^[0-9]+$ ]]; then
    BUILD_NUMBER=0
  fi
  NEW_VERSION="${VERSION_NAME}+$((BUILD_NUMBER + 1))"
  perl -0pi -e "s/^version: .*/version: ${NEW_VERSION}/m" pubspec.yaml
  echo "Bumped version: $CURRENT_VERSION -> $NEW_VERSION"
fi

VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}')

if [ ! -f android/app/google-services.json ]; then
  echo "ERROR: android/app/google-services.json is missing."
  echo "Download it from Firebase Console (Project settings > Your apps > Android) and try again."
  exit 1
fi

flutter clean
flutter pub get
flutter build apk --release

mkdir -p releases

APK="releases/khep-v${VERSION}.apk"
CERT_FILE="releases/khep-v${VERSION}-cert.txt"

cp build/app/outputs/flutter-apk/app-release.apk "$APK"

find_apksigner() {
  if command -v apksigner >/dev/null 2>&1; then
    command -v apksigner
    return
  fi
  for root in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Library/Android/sdk" "/opt/homebrew/share/android-commandlinetools"; do
    [ -n "$root" ] && [ -d "$root/build-tools" ] || continue
    candidate=$(find "$root/build-tools" -name apksigner -type f 2>/dev/null | sort -V | tail -1)
    if [ -n "$candidate" ]; then
      echo "$candidate"
      return
    fi
  done
}

APKSIGNER=$(find_apksigner || true)

{
  echo "khep v${VERSION} Android signing certificate fingerprints"
  echo "APK: khep-v${VERSION}.apk"
  echo
  if [ -n "$APKSIGNER" ]; then
    "$APKSIGNER" verify --print-certs "$APK" | grep -E "SHA-1 digest|SHA-256 digest"
  else
    keytool -printcert -jarfile "$APK" | grep -E "SHA1:|SHA256:"
  fi
} > "$CERT_FILE"

echo "Release created: $APK"
echo "Certificate fingerprints saved: $CERT_FILE"
cat "$CERT_FILE"
