#!/bin/bash
#
# Run the unit tests of a watch face in the simulator, which must be open
# (`connectiq` starts it).
#
# Usage:
#   export CONNECTIQ_DEVELOPER_KEY=/path/to/developer_key.der
#   tools/run_tests.sh watch-faces/<name> [watch...]
#
# Without watches, it tests those in test-watches.txt of the watch face, one id
# per line. List one watch for each screen size that the watch face supports,
# because some tests check that the text fits.
# Ends with an error if a build or a test fails.
# Needs the Connect IQ SDK with its bin folder on PATH.

set -eu

if [[ -z "${CONNECTIQ_DEVELOPER_KEY:-}" ]]; then
  echo "Set CONNECTIQ_DEVELOPER_KEY to the full path of your developer key" >&2
  exit 1
fi
if (($# == 0)); then
  echo "Usage: CONNECTIQ_DEVELOPER_KEY=/path/to/developer_key.der" \
    "tools/run_tests.sh watch-faces/<name> [watch...]" >&2
  exit 1
fi

face_dir="$1"
shift
watches=("$@")

cd "${face_dir}"
if ((${#watches[@]} == 0)); then
  if [[ ! -s test-watches.txt ]]; then
    echo "List the watches to test in ${face_dir}/test-watches.txt" >&2
    exit 1
  fi
  # The second check keeps a last line that does not end with a newline.
  while read -r watch || [[ -n "${watch}" ]]; do
    watches+=("${watch}")
  done <test-watches.txt
fi

failed=()
for watch in "${watches[@]}"; do
  echo "${watch}"
  program="bin/test-${watch}.prg"
  if ! monkeyc -f monkey.jungle -d "${watch}" -o "${program}" \
    -y "${CONNECTIQ_DEVELOPER_KEY}" -t; then
    failed+=("${watch}")
    continue
  fi
  # The exit code does not say whether the tests passed, so look at the output.
  output="$(monkeydo "${program}" "${watch}" -t 2>&1 || true)"
  if grep "^PASSED" <<<"${output}"; then
    continue
  fi
  echo "${output}"
  failed+=("${watch}")
done

if ((${#failed[@]} > 0)); then
  echo "Failed: ${failed[*]}" >&2
  exit 1
fi
echo "All passed"
