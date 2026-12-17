#!/usr/bin/env bash
# Usage: mk-unattended.sh QUICKGET VM_DIR LOCALE [DRIVERS]
# Rebuild VM_DIR/unattended.iso with unattended_windows() from the given quickget, to test answer-file changes.
# The agent MSIs must already be in VM_DIR/unattended, because web_get only checks that they exist.
set -euo pipefail
QUICKGET="${1}"; VM_PATH="${2}"
eval "$(sed -n '/^function unattended_windows() {/,/^}/p' "${QUICKGET}")"
function web_get() { [ -e "${2}/${3:-${1##*/}}" ] || { echo "ERROR! Missing ${2}/${3:-${1##*/}}"; exit 1; }; }
unattended_windows "${VM_PATH}" "${@:3}"
python3 -I -c "import sys, xml.dom.minidom as m; m.parse(sys.argv[1])" "${VM_PATH}/unattended/autounattend.xml"
rm -f "${VM_PATH}/unattended.iso"
mkisofs -quiet -R -J -o "${VM_PATH}/unattended.iso" "${VM_PATH}/unattended/"
ls -l "${VM_PATH}/unattended.iso"
