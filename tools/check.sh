#!/usr/bin/env bash
# Import a clean project and run all suites without a display or an Android SDK.
set -euo pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT_BIN:-godot}"
log="$(mktemp)"
trap 'rm -f "$log"' EXIT

check_godot() {
    local expected="$1"
    shift
    if ! "$godot_bin" --headless "$@" >"$log" 2>&1 ||
        grep -Eq '^(ERROR:|SCRIPT ERROR:|FAILED )' "$log" ||
        ! grep -Fq "$expected" "$log"; then
        cat "$log" >&2
        return 1
    fi
    grep '^PASS ' "$log" || true
}

check_godot "" --editor --import
check_godot "PASS speech" --script tests/speech.gd
check_godot "PASS horizon_ground" --script tests/horizon_ground.gd
check_godot "PASS horizon " --fixed-fps 60 --script tests/horizon.gd
check_godot "PASS horizon_trek " --fixed-fps 60 --script tests/horizon_trek.gd
if [[ "${DINO_ALL:-}" == 1 ]]; then
    check_godot "PASS horizon_roster" --fixed-fps 60 --script tests/horizon_roster.gd
fi
check_godot "PASS interaction" --fixed-fps 60 --script tests/interaction.gd
check_godot "PASS diopedia" --fixed-fps 60 --script tests/diopedia.gd
check_godot "PASS signatures" --fixed-fps 60 --script tests/signatures.gd
check_godot "PASS framing" --fixed-fps 60 --script tests/framing.gd
check_godot "PASS actions" --fixed-fps 60 --script tests/actions.gd
check_godot "PASS partners" --fixed-fps 60 --script tests/partners.gd
check_godot "PASS outdoors" --fixed-fps 60 --script tests/outdoors.gd
check_godot "PASS treks" --fixed-fps 60 --script tests/treks.gd
check_godot "PASS exploration" --script tests/exploration.gd
check_godot "PASS trials" --script tests/trials.gd
expected=90
if [[ "${DINO_ALL:-}" == 1 ]]; then expected=810; fi
check_godot "PASS $expected islands" --script tests/playthrough.gd
