#!/usr/bin/env bash
# Verify an Android-patched SDK. Never reset or write SDK files in this step.
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-}" in
  ''|--debug-apk|--profile-apk) ;;
  *) echo 'usage: tool/prism_verify.sh [--debug-apk | --profile-apk]' >&2; exit 2 ;;
esac
python3 tool/prism_prepare.py
python3 tool/prism_coverage.py --check
python3 tool/prism_device_smoke.py --self-test
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub --reporter expanded --concurrency=1 test
flutter test --no-pub --reporter expanded --concurrency=1 third_party/prism_ui/test
case "${1:-}" in
  --debug-apk) flutter build apk --debug --target-platform android-arm64 --no-pub ;;
  --profile-apk) flutter build apk --profile --dart-define=PILI_MOTION_LOG=true --target-platform android-arm64 --no-pub ;;
esac
if [[ "${PILI_IMPELLER:-0}" == 1 ]]; then
  flutter test --enable-impeller --no-pub --reporter expanded --concurrency=1 test/prism third_party/prism_ui/test
fi
