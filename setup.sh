#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Guided entry point; preserves the existing firmware, ABI and trial guards.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
candidate_sha=565035103cf62ecadbe4fb7c73144a2e15d43963a89cfd09242bfafa7e161509
usage() {
    cat <<'HELP'
Usage: bash setup.sh COMMAND
  verify-release          Verify firmware checksum and run offline Python tests
  preflight               Read-only host, stock hardware and fingerprint checks
  build SOURCE_DIRECTORY  Build the NFC driver against matching MATRIX core source
  stage MODULE_PATH       Stage the verified release (sudo; does not activate)
See QUICKSTART.md for the supervised trial, activation and rollback.
HELP
}
check() {
    local label=$1; shift
    if "$@" >/dev/null 2>&1; then
        printf 'PASS: %s\n' "$label"
    else
        printf 'MISSING/UNVERIFIED: %s\n' "$label"
        result=1
    fi
}
tested_host() {
    [[ -r /proc/device-tree/model ]] || return 1
    [[ "$(tr -d '\000' </proc/device-tree/model)" == 'Raspberry Pi 3 Model B Rev 1.2' &&
       "$(dpkg --print-architecture)" == armhf &&
       "$(uname -r)" == 6.12.62+rpt-rpi-v7 &&
       "$(grep -E '^VERSION_CODENAME=' /etc/os-release | cut -d= -f2 | tr -d '"')" == bookworm ]]
}
stock_hashes() {
    sha256sum --check --status <<'HASHES'
99c6534df83bc842e090aed22b83aaf4f9103830a721f81da3e9dcdd8e6dc89a  /usr/local/sbin/matrixio-initialize
bd9fe1928454aad9e25fdc54ad28fb174ab6c8c54594162d6050c426ecfee1ce  /usr/local/lib/matrixio/system_creator.bit
HASHES
}
verify_release() {
    (cd "$here/matrix_nfc/firmware/release" && sha256sum -c candidate.sha256)
    (cd "$here" && python3 -B -m unittest discover -s matrix_nfc/tests -v)
}
preflight() {
    local result=0
    printf 'Kernel: %s\n' "$(uname -r)"
    printf 'Architecture: %s\n' "$(dpkg --print-architecture 2>/dev/null || echo unknown)"
    if [[ -r /proc/device-tree/model ]]; then tr -d '\000' </proc/device-tree/model; printf '\n'; fi
    check 'hardware-tested Pi / OS / kernel configuration' tested_host
    check 'matching kernel headers and symbol versions' test -r "/lib/modules/$(uname -r)/build/Module.symvers"
    check 'working stock initializer service' systemctl is-active --quiet matrixio-initialize.service
    check 'MATRIX microphone driver installed' /sbin/modinfo -n matrixio_mic
    check 'Everloop device present' test -c /dev/matrixio_everloop
    check 'exact stock initializer and FPGA fingerprint' stock_hashes
    if [[ "$result" != 0 ]]; then
        echo 'Not ready for NFC staging. See QUICKSTART.md and INSTALL.md. Do not bypass checks.'
    else
        echo 'Preflight passed. Complete the supervised trial before activation.'
    fi
    return "$result"
}
case "${1:-}" in
    verify-release)
        [[ $# -eq 1 ]] || { usage; exit 2; }
        verify_release
        ;;
    preflight)
        [[ $# -eq 1 ]] || { usage; exit 2; }
        preflight
        ;;
    build)
        [[ $# -eq 2 ]] || { usage; exit 2; }
        [[ "$EUID" != 0 ]] || { echo 'Build as your normal user.' >&2; exit 1; }
        preflight
        [[ -r "$2/matrixio-core.c" && -r "$2/matrixio-core.h" ]] || {
            echo 'Pass the matching MATRIX kernel core source directory.' >&2; exit 1;
        }
        bash "$here/matrix_nfc/driver/build.sh" "$2"
        ;;
    stage)
        [[ $# -eq 2 && "$EUID" == 0 ]] || { usage; exit 2; }
        preflight
        [[ -f "$2" ]] || { echo 'Pass the verified module printed by build.' >&2; exit 1; }
        verify_release
        bash "$here/matrix_nfc/deploy/stage.sh" "$here/matrix_nfc/firmware/release/creator-nfc-v1.bit" "$candidate_sha" "$2"
        ;;
    --help|-h|'') usage ;;
    *) usage >&2; exit 2 ;;
esac
