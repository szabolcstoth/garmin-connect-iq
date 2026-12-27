#!/bin/bash
#
# Build a watch face and run it in the simulator, which is started if needed.
#
# Usage:
#   export CONNECTIQ_DEVELOPER_KEY=/path/to/developer_key.der
#   tools/run_simulator.sh watch-faces/<name> [watch]
#
# The watch is an id from manifest.xml, and fr955 if you leave it out.
# Keeps running to show the output of the watch face; stop it with Ctrl+C.
# Needs the Connect IQ SDK with its bin folder on PATH.

set -eu

if [[ -z "${CONNECTIQ_DEVELOPER_KEY:-}" ]]; then
  echo "Set CONNECTIQ_DEVELOPER_KEY to the full path of your developer key" >&2
  exit 1
fi
if (($# < 1 || $# > 2)); then
  echo "Usage: CONNECTIQ_DEVELOPER_KEY=/path/to/developer_key.der" \
    "tools/run_simulator.sh watch-faces/<name> [watch]" >&2
  exit 1
fi

face_dir="$1"
watch="${2:-fr955}"

cd "${face_dir}"
monkeyc -f monkey.jungle -d "${watch}" -o "bin/${watch}.prg" \
  -y "${CONNECTIQ_DEVELOPER_KEY}" -w -l 3

connectiq &

# Without this, Ctrl+C would count as a failed try below.
trap 'exit 130' INT

# No need to wait for the simulator: monkeydo gives it about 5 seconds to start,
# and fails after that. It also fails if the watch face crashes. The first load
# after a test run can crash with "Symbol Not Found", because the simulator is
# still in test mode, so only a repeated crash is a real one.
for try in 1 2 3; do
  if monkeydo "bin/${watch}.prg" "${watch}"; then
    exit 0
  fi
  echo "Try ${try} of 3 failed" >&2
done
exit 1
