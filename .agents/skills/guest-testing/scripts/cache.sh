#!/usr/bin/env bash
# Keep guest images in a local cache and create test VMs from it without a download.
#
# Usage:
#   cache.sh vm NAME VM_DIR    create VM_DIR and VM_DIR.conf from the cache entry NAME
#
# The cache is ${QUICKEMU_TEST_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/quickemu-test}.
# An entry is a directory of files that quickget would put in a VM directory:
#   macos-RELEASE/          RecoveryImage.img OpenCore.qcow2 OVMF_CODE.fd OVMF_VARS-1920x1080.fd
#   windows-RELEASE-LOCALE/ the Windows ISO, plus virtio-win.iso and unattended.iso when present
# Copy OVMF_VARS-1920x1080.fd into an entry before the VM first boots, because the guest writes to it.
set -euo pipefail

CACHE="${QUICKEMU_TEST_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/quickemu-test}"
# VM directories link to cached ISOs, so the links need an absolute target
[[ "${CACHE}" == /* ]] || CACHE="${PWD}/${CACHE}"

function usage() {
    sed -n '2,/^set /{/^set /d;s/^# \{0,1\}//;p}' "${0}"
    exit 1
}

function vm() {
    local ENTRY="${CACHE}/${1}"
    local DIR="" FILE="" GUEST="" RELEASE="" ISO="" FIXED_ISO=""
    [ -d "${ENTRY}" ] || { echo "ERROR! No cache entry ${ENTRY}"; exit 1; }
    case "${1}" in
        windows-server-*) GUEST="windows-server"; RELEASE="${1#windows-server-}"; RELEASE="${RELEASE%%-*}";;
        macos-*) GUEST="macos"; RELEASE="${1#macos-}";;
        *) IFS=- read -r GUEST RELEASE _ <<< "${1}";;
    esac
    mkdir "${2}"
    DIR="$(cd "${2}" && pwd)"
    for FILE in "${ENTRY}"/*; do
        case "${FILE}" in
            # Guests only read ISOs, so a link saves the copy
            *.iso) ln -s "${FILE}" "${DIR}/";;
            *) cp --reflink=auto "${FILE}" "${DIR}/";;
        esac
        case "${FILE##*/}" in
            unattended.iso) ;;
            virtio-win.iso) FIXED_ISO="${DIR}/virtio-win.iso";;
            *.iso) ISO="${DIR}/${FILE##*/}";;
        esac
    done
    {
        echo "guest_os=\"${GUEST}\""
        echo "disk_img=\"${DIR}/disk.qcow2\""
        if [ "${GUEST}" == "macos" ]; then
            echo "img=\"${DIR}/RecoveryImage.img\""
            echo "disk_size=\"128G\""
            echo "macos_release=\"${RELEASE}\""
        else
            echo "iso=\"${ISO}\""
            [ -z "${FIXED_ISO}" ] || echo "fixed_iso=\"${FIXED_ISO}\""
            echo "disk_size=\"64G\""
            [ "${RELEASE}" != "11" ] || printf 'tpm="on"\nsecureboot="off"\n'
        fi
        echo "extra_args=\"-qmp unix:${DIR}/qmp.sock,server=on,wait=off\""
    } > "${DIR}.conf"
    cat "${DIR}.conf"
}

case "${1:-}" in
    vm) [ $# -eq 3 ] || usage; vm "${2}" "${3}";;
    *) usage;;
esac
