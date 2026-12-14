#!/bin/bash
# Build the Play Store release (Android AAB) with the values from release.env.
#
# Usage: scripts/build-playstore-release.sh
#
# Version and build number come from `version:` in pubspec.yaml; raise the
# build number (after the +) before every Play upload.
#
# All keys of release.env (including USE_FIREBASE) are passed as
# --dart-define via --dart-define-from-file. The Gradle build reads
# USE_FIREBASE from the same dart-defines.
#
# Like the CI, the build requires an empty .env (see below).

set -e  # Exit on error

# Change to project root directory
cd "$(dirname "$0")/.."

if [ ! -f "release.env" ]; then
  echo "Error: release.env file not found in project root"
  exit 1
fi

# Without the registry URL the app cannot load a single Gemeinde.
if ! grep -qE '^TENANT_REGISTRY_URL=https://[^[:space:]]+' release.env; then
  echo "Error: release.env needs TENANT_REGISTRY_URL=https://..."
  exit 1
fi

# .env is a required asset and is bundled into the app. Keep it empty and put
# local values into another file (e.g. local.env), so nothing leaks into the AAB.
if [ ! -f ".env" ]; then
  touch .env
elif [ -s ".env" ]; then
  echo "Error: .env is not empty and would be bundled into the AAB."
  echo "Move its values to another file (e.g. local.env) and empty .env."
  exit 1
fi

VERSION=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
echo "Building release AAB $VERSION with values from release.env..."
flutter build appbundle --release \
  --dart-define-from-file=release.env

echo ""
echo "✅ Build complete!"
echo "📦 AAB location: build/app/outputs/bundle/release/app-release.aab"
echo "📏 Size: $(du -h build/app/outputs/bundle/release/app-release.aab | cut -f1)"
