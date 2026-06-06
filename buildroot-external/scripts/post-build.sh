#!/bin/bash
# shellcheck disable=SC1090,SC1091
set -e

SCRIPT_DIR=${BR2_EXTERNAL_OVYONOS_PATH}/scripts
BOARD_DIR=${2}

. "${BR2_EXTERNAL_OVYONOS_PATH}/meta"
. "${BOARD_DIR}/meta"

. "${SCRIPT_DIR}/rootfs-layer.sh"
. "${SCRIPT_DIR}/name.sh"
. "${SCRIPT_DIR}/rauc.sh"


# ovyonos tasks
fix_rootfs
install_tini_docker
setup_localtime
setup_vconsole

# Write os-release
# shellcheck disable=SC2153
(
    echo "NAME=\"${OVYONOS_NAME}\""
    echo "VERSION=\"$(OVYONOS_version) (${BOARD_NAME})\""
    echo "ID=${OVYONOS_ID}"
    echo "VERSION_ID=$(OVYONOS_version)"
    echo "PRETTY_NAME=\"${OVYONOS_NAME} $(OVYONOS_version)\""
    echo "CPE_NAME=cpe:2.3:o:ovyon:${OVYONOS_ID}:$(OVYONOS_version):*:${DEPLOYMENT}:*:*:*:${BOARD_ID}:*"
    echo "HOME_URL=https://www.ovyon.io/"
    echo "VARIANT=\"${OVYONOS_NAME} ${BOARD_NAME}\""
    echo "VARIANT_ID=${BOARD_ID}"
    echo "SUPERVISOR_MACHINE=${SUPERVISOR_MACHINE}"
    echo "SUPERVISOR_ARCH=${SUPERVISOR_ARCH}"
) > "${TARGET_DIR}/usr/lib/os-release"

# Write machine-info
(
    echo "CHASSIS=${CHASSIS}"
    echo "DEPLOYMENT=${DEPLOYMENT}"
) > "${TARGET_DIR}/etc/machine-info"


# Setup RAUC
prepare_rauc_signing
write_rauc_config
install_rauc_certs
install_bootloader_config

# Fix overlay presets
"${HOST_DIR}/bin/systemctl" --root="${TARGET_DIR}" preset-all
