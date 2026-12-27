#!/bin/bash
#
# Export the store package of a beta: the same watch face with its own app id,
# because the store keeps a beta and the public version apart.
#
# Usage:
#   export CONNECTIQ_DEVELOPER_KEY=/path/to/developer_key.der
#   tools/export_beta.sh watch-faces/<name>
#
# Writes bin/<name>-beta.iq in the folder of the watch face.
# Needs the Connect IQ SDK with its bin folder on PATH.
#
# The beta id is in beta-id.txt of the watch face. For a new watch face, create
# one and keep it, because a new id would be a new app in the store:
#   uuidgen | tr -d - | tr A-F a-f > watch-faces/<name>/beta-id.txt

set -eu

if [[ -z "${CONNECTIQ_DEVELOPER_KEY:-}" ]]; then
  echo "Set CONNECTIQ_DEVELOPER_KEY to the full path of your developer key" >&2
  exit 1
fi
if (($# != 1)); then
  echo "Usage: CONNECTIQ_DEVELOPER_KEY=/path/to/developer_key.der" \
    "tools/export_beta.sh watch-faces/<name>" >&2
  exit 1
fi

face_dir="$1"

cd "${face_dir}"
name="$(basename "${PWD}")"
beta_id="$(cat beta-id.txt)"
if [[ ! "${beta_id}" =~ ^[0-9a-f]{32}$ ]]; then
  echo "beta-id.txt must hold 32 characters, only 0-9 and a-f" >&2
  exit 1
fi

# Build from a copy, because the compiler looks for the code and resources next
# to the manifest.
rm -rf bin/beta
mkdir -p bin/beta
cp -R monkey.jungle source resources* bin/beta/
sed "s/<iq:application id=\"[^\"]*\"/<iq:application id=\"${beta_id}\"/" \
  manifest.xml >bin/beta/manifest.xml
if ! grep -q "<iq:application id=\"${beta_id}\"" bin/beta/manifest.xml; then
  echo "Could not set the beta id in the manifest" >&2
  exit 1
fi

monkeyc -e -r -f bin/beta/monkey.jungle -o "bin/${name}-beta.iq" \
  -y "${CONNECTIQ_DEVELOPER_KEY}" -w -l 3
rm -rf bin/beta
