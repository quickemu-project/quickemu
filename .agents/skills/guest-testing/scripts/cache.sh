#!/usr/bin/env bash
# Keep guest images in a local cache and create test VMs from it without a download.
#
# Usage:
#   cache.sh esd LOCALE        download the Windows 11 ESD for LOCALE (en-gb or de-de) and check its SHA-1
#   cache.sh iso LOCALE        build windows-11-LOCALE/windows-11.iso (Professional) from that ESD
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

function esd() {
    local LOCALE="${1}" SHA="" URL=""
    case "${LOCALE}" in
        en-gb)
            SHA=1d405e937b62276da3db0f2217d3793be8fa6aab
            URL=http://dl.delivery.mp.microsoft.com/filestreamingservice/files/590d545a-fe7d-4885-9ae0-2f59b379f417/26100.4349.250607-1500.ge_release_svc_refresh_CLIENTCONSUMER_RET_x64FRE_en-gb.esd;;
        de-de)
            SHA=f1f75016fdee2d81d220be4ac2876f6f564e780f
            URL=http://dl.delivery.mp.microsoft.com/filestreamingservice/files/1094408c-5ad0-4d3c-aaa0-db1e353ec0d2/26100.4349.250607-1500.ge_release_svc_refresh_CLIENTCONSUMER_RET_x64FRE_de-de.esd;;
        *) usage;;
    esac
    local ESD="${CACHE}/win11-${LOCALE}.esd"
    mkdir -p "${CACHE}"
    # The Microsoft CDN drops long transfers, so resume until curl succeeds
    for _ in {1..10}; do
        curl --fail --location --continue-at - --output "${ESD}" "${URL}" && break
    done
    echo "${SHA}  ${ESD}" | sha1sum --check -
}

function iso() {
    local ESD="${CACHE}/win11-${1}.esd"
    local OUT="${CACHE}/windows-11-${1}/windows-11.iso"
    local INDEX="" TREE=""
    INDEX=$(wiminfo "${ESD}" | awk '/^Index:/{i=$2} /^Edition ID:/{if ($3 == "Professional" && !found++) print i}')
    [ -n "${INDEX}" ] || { echo "ERROR! ${ESD} has no Professional edition"; exit 1; }
    mkdir -p "$(dirname "${OUT}")"
    TREE=$(mktemp -d "$(dirname "${OUT}")/tree.XXXXXX")
    # ESD images: 1 is the setup media, 2 is Windows PE, 3 is Windows Setup, then the editions
    wimapply "${ESD}" 1 "${TREE}"
    wimexport "${ESD}" 2 "${TREE}/sources/boot.wim" --compress=LZX
    wimexport "${ESD}" 3 "${TREE}/sources/boot.wim" --compress=LZX --boot
    wimexport "${ESD}" "${INDEX}" "${TREE}/sources/install.esd" --compress=LZMS --solid
    mkisofs -quiet -iso-level 4 -udf -D -N -relaxed-filenames -joliet-long \
        -V CCCOMA_X64FRE -b boot/etfsboot.com -no-emul-boot -boot-load-size 8 \
        -eltorito-alt-boot -eltorito-platform efi -b efi/microsoft/boot/efisys.bin -no-emul-boot \
        -o "${OUT}" "${TREE}"
    rm -rf "${TREE}"
    ls -l "${OUT}"
}

function vm() {
    local ENTRY="${CACHE}/${1}"
    local DIR="" FILE="" GUEST="" RELEASE="" ISO="" FIXED_ISO=""
    [ -d "${ENTRY}" ] || { echo "ERROR! No cache entry ${ENTRY}"; exit 1; }
    case "${1}" in
        windows-server-*) GUEST="windows-server"; RELEASE="${1#windows-server-}"; RELEASE="${RELEASE%%-*}";;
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
    esd|iso) [ $# -eq 2 ] || usage; "${1}" "${2}";;
    vm) [ $# -eq 3 ] || usage; vm "${2}" "${3}";;
    *) usage;;
esac
