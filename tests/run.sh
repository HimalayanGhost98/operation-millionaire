#!/usr/bin/env bash
set -euo pipefail
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox" OM_TEST=isolated
godot --headless --path . --script tests/game.gd 2>&1 | tee "$sandbox/test.log"
grep -q 'failures: 0' "$sandbox/test.log"
if grep -q 'ERROR:' "$sandbox/test.log"; then exit 1; fi
