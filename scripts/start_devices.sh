#!/bin/bash
# Start the iOS Simulator and the Android Emulator for local development.
#
# Both devices are started and waited for; afterwards the app is launched on
# one of them ("flutter run" can only attach to a single device).
#
# Usage:
#   ./scripts/start_devices.sh                  # boot both, run the app on iOS
#   ./scripts/start_devices.sh --android        # boot both, run the app on Android
#   ./scripts/start_devices.sh --no-run         # boot both, start nothing
#   ./scripts/start_devices.sh "iPhone 17 Pro"  # pick a different iOS simulator
#   IOS_DEVICE="iPad (A16)" AVD_NAME=Pixel_10a ./scripts/start_devices.sh

set -euo pipefail

RUN_TARGET=ios
IOS_DEVICE="${IOS_DEVICE:-iPhone 17}"

for arg in "$@"; do
  case "$arg" in
    --android) RUN_TARGET=android ;;
    --ios) RUN_TARGET=ios ;;
    --no-run) RUN_TARGET=none ;;
    -*) echo "Unknown option: $arg" >&2; exit 2 ;;
    *) IOS_DEVICE="$arg" ;;
  esac
done

ANDROID_SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
EMULATOR="$ANDROID_SDK/emulator/emulator"
ADB="$ANDROID_SDK/platform-tools/adb"
IOS_UDID=""

# ---------------------------------------------------------------- iOS ------

start_ios() {
  if ! command -v xcrun >/dev/null 2>&1; then
    echo "⏭  iOS: Xcode command line tools not found — skipping."
    return
  fi

  # Resolve the first available simulator with that name to a UDID.
  local udid
  udid=$(xcrun simctl list devices available |
    grep -F "$IOS_DEVICE (" |
    head -n 1 |
    sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
  IOS_UDID="$udid"

  if [ -z "$udid" ]; then
    echo "❌ iOS: no available simulator named '$IOS_DEVICE'."
    echo "   Available devices:"
    xcrun simctl list devices available | grep -E '^\s+\S' | sed 's/^/     /'
    return 1
  fi

  if xcrun simctl list devices | grep -F "$udid" | grep -q '(Booted)'; then
    echo "✅ iOS: '$IOS_DEVICE' is already running."
  else
    echo "▶️  iOS: booting '$IOS_DEVICE' ($udid) ..."
    xcrun simctl boot "$udid"
    xcrun simctl bootstatus "$udid" -b >/dev/null
    echo "✅ iOS: '$IOS_DEVICE' is ready."
  fi

  open_simulator_ui
}

# Xcode 26 replaced Simulator.app with DeviceHub.app; support both.
open_simulator_ui() {
  local devicehub="$(xcode-select -p)/../Applications/DeviceHub.app"

  if open -a Simulator 2>/dev/null; then
    return
  fi
  if [ -d "$devicehub" ] && open "$devicehub" 2>/dev/null; then
    # DeviceHub shows the device that was last selected by hand, not the one
    # just booted — and offers no way to change that from the command line.
    echo "👉 iOS: if DeviceHub shows another device, switch it to '$IOS_DEVICE'."
    echo "   (Display only — 'flutter run -d' targets the device you name.)"
    return
  fi
  echo "ℹ️  iOS: could not open the simulator window — the device is booted and usable regardless."
}

# ------------------------------------------------------------ Android ------

start_android() {
  if [ ! -x "$EMULATOR" ]; then
    echo "⏭  Android: emulator not found at $EMULATOR — skipping."
    return
  fi

  local avd
  avd="${AVD_NAME:-$("$EMULATOR" -list-avds | head -n 1)}"

  if [ -z "$avd" ]; then
    echo "❌ Android: no AVD configured. Create one in Android Studio › Device Manager."
    return 1
  fi

  if "$ADB" devices | grep -q '^emulator-.*device$'; then
    echo "✅ Android: an emulator is already running."
    return
  fi

  echo "▶️  Android: booting '$avd' ..."
  "$EMULATOR" -avd "$avd" >/dev/null 2>&1 &

  "$ADB" wait-for-device
  # wait-for-device returns as soon as adb connects; wait for the full boot.
  until [ "$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; do
    sleep 2
  done
  echo "✅ Android: '$avd' is ready."
}

# The app talks to the local CMS via localhost (central 1339, Wolkenheim
# 1340). The Android emulator is its own VM, so forward those ports to the
# Mac. The forwarding is lost when the emulator restarts, hence on every run.
forward_cms_ports() {
  [ -x "$ADB" ] || return 0
  serial=$("$ADB" devices | awk '/^emulator-.*device$/ {print $1; exit}') || true
  [ -n "$serial" ] || return 0
  ok=true
  for port in 1339 1340; do
    "$ADB" -s "$serial" reverse "tcp:$port" "tcp:$port" >/dev/null || {
      echo "⚠️  Android: adb reverse tcp:$port failed — the Android app cannot reach the local CMS."
      ok=false
    }
  done
  if [ "$ok" = true ]; then
    echo "✅ Android: localhost:1339 and :1340 forwarded to the Mac."
  fi
}

# --------------------------------------------------------------------------

flutter_cmd() {
  if command -v fvm >/dev/null 2>&1; then
    fvm flutter "$@"
  else
    flutter "$@"
  fi
}

start_ios
start_android
forward_cms_ports

echo
if [ "$RUN_TARGET" = "none" ]; then
  flutter_cmd devices
  exit 0
fi

target=""
case "$RUN_TARGET" in
  ios)
    target="$IOS_UDID"
    ;;
  android)
    target=$("$ADB" devices | awk '/^emulator-.*device$/ {print $1; exit}')
    ;;
esac

if [ -z "$target" ]; then
  echo "❌ No $RUN_TARGET device available to run on."
  flutter_cmd devices
  exit 1
fi

cd "$(dirname "$0")/.."

# Local values (incl. USE_FIREBASE) come from local.env when it exists, so .env
# can stay empty for release builds; without it the app falls back to .env.
run_args=(-d "$target")
if [ -f "local.env" ]; then
  echo "🔧 Using values from local.env"
  run_args+=(--dart-define-from-file=local.env)
fi

echo "🚀 Running the app on $RUN_TARGET device ($target) ..."
flutter_cmd run "${run_args[@]}"
