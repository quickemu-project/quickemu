#!/usr/bin/env bash
# Usage: mac-install.sh VM_DIR
# From the macOS Recovery main window: open Terminal, erase the 128G disk and run startosinstall.
# Big Sur, Catalina and Mojave ignore shift+cmd+T; open Terminal from the Utilities menu, then run this.
set -euo pipefail
GUEST="$(dirname "${0}")/guest.py"
# shellcheck disable=SC2016
python3 -I "${GUEST}" "${1}" key shift+meta_l+t :: wait 8 :: type \
    'D=$(diskutil list physical | awk '"'"'/137.4 GB/{print $NF; exit}'"'"'); diskutil eraseDisk APFS Macintosh GPT $D && /Install\ macOS*.app/Contents/Resources/startosinstall --agreetolicense --nointeraction --volume /Volumes/Macintosh' \
    :: key ret
