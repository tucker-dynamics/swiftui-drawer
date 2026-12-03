#!/bin/bash
# Runs the package tests and the demo app's UI tests on a simulator this script creates and then deletes.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

xcodebuild -version

# Use a task-owned simulator so an existing one is never erased or reset.
simulator_id="$(python3 - <<'PY'
import json, subprocess, sys
data = json.loads(subprocess.check_output(['xcrun', 'simctl', 'list', '--json']))
def version(runtime):
    return tuple(int(part) for part in runtime['version'].split('.'))
runtimes = sorted((r for r in data['runtimes'] if r.get('isAvailable') and
                   '.iOS-' in r['identifier'] and version(r) >= (26, 0)), key=version, reverse=True)
def iphones(runtime):
    return [d for d in runtime.get('supportedDeviceTypes', []) if d.get('productFamily') == 'iPhone']
choice = next(((r, d) for r in runtimes for d in iphones(r) if d['name'] == 'iPhone 17 Pro'), None)
if choice is None:
    choice = next(((r, iphones(r)[0]) for r in runtimes if iphones(r)), None)
if choice is None:
    raise SystemExit('Install an iOS 26 or newer Simulator runtime in Xcode.')
runtime, device = choice
print(f"Simulator: {device['name']} on iOS {runtime['version']}", file=sys.stderr)
print(subprocess.check_output(['xcrun', 'simctl', 'create', "Tucker's Drawer tests",
      device['identifier'], runtime['identifier']], text=True).strip())
PY
)"

derived_data="${DRAWER_DERIVED_DATA:-$(mktemp -d "${TMPDIR:-/tmp}/tucker-drawer.XXXXXX")}"

# shellcheck disable=SC2329 # invoked by the EXIT trap below
cleanup() {
  xcrun simctl shutdown "$simulator_id" >/dev/null 2>&1 || true
  xcrun simctl delete "$simulator_id" >/dev/null 2>&1 || true
  # Build products can take gigabytes; keep them only when the caller chose the folder.
  if [[ -z "${DRAWER_DERIVED_DATA:-}" ]]; then
    rm -rf "$derived_data"
  fi
}
trap cleanup EXIT

destination="platform=iOS Simulator,id=$simulator_id"

echo '== Package tests'
xcodebuild test -scheme TuckerDrawer -destination "$destination" \
  -derivedDataPath "$derived_data" -quiet

echo '== Demo app UI tests'
# Unsigned, one simulator at a time: simulator UI tests need neither signing nor parallel clones.
xcodebuild test -project Demo/DrawerDemo.xcodeproj -scheme DrawerDemo -destination "$destination" \
  -derivedDataPath "$derived_data" -parallel-testing-enabled NO -collect-test-diagnostics never \
  -quiet CODE_SIGNING_ALLOWED=NO

echo 'All checks passed.'
