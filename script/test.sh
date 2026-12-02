#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -d /Applications/Xcode.app/Contents/Developer ]]; then export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer; fi
SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
export SDKROOT
# Never load the user's workspace/preferences from a unit-test process.
METATRON_TEST_PROFILE=""
if [[ -z "${METATRON_PROFILE_DIRECTORY:-}" ]]; then
  METATRON_TEST_PROFILE="$(mktemp -d "${TMPDIR:-/tmp}/metatron-tests.XXXXXX")"
  export METATRON_PROFILE_DIRECTORY="$METATRON_TEST_PROFILE"
fi
cleanup_test_profile() {
  if [[ -n "$METATRON_TEST_PROFILE" ]]; then
    local domain
    domain="$(python3 - "$METATRON_TEST_PROFILE" <<'PYDOMAIN'
import hashlib, os, sys
print("local.metatron.profile." + hashlib.sha256(os.path.realpath(sys.argv[1]).encode()).hexdigest())
PYDOMAIN
)"
    /usr/bin/defaults delete "$domain" >/dev/null 2>&1 || true
    rm -rf -- "$METATRON_TEST_PROFILE"
  fi
}
trap cleanup_test_profile EXIT
xcrun swift test --build-system native -j 4 "$@"
