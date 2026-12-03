#!/bin/bash

# Copyright (c) 2026 embed-dsp, All Rights Reserved.
# Author: Gudmundur Bogason <gb@embed-dsp.com>


# Strict mode: exit on error, unset variable, or pipeline failure
set -euo pipefail


# Release number; if omitted, use the latest release from GitHub
RELEASE="${1:-}"
if [ -z "$RELEASE" ]; then
    LATEST_TAG="$(wget -qO- "https://api.github.com/repos/jesdga95/basalt/releases/latest" \
        | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p')" || { echo "Error: failed to query latest release from GitHub" >&2; exit 1; }
    RELEASE="${LATEST_TAG#v}"
    if [ -z "$RELEASE" ]; then
        echo "Error: failed to parse latest release number" >&2
        exit 1
    fi
fi

# Release archive name and download URL
FILENAME="basalt-v${RELEASE}-linux-x64"
URL="https://github.com/jesdga95/basalt/releases/download/v${RELEASE}/${FILENAME}.tar.gz"

# Installation directory
INSTALL_DIR=/opt/basalt

# Directory for symbolic links to installed binaries
BIN_DIR=/opt/bin

# Directory of this script
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

# Scratch directory for the download and extraction; removed on exit
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "${WORK_DIR}"' EXIT

# echo "RELEASE=${RELEASE}"
# echo "FILENAME=${FILENAME}"
# echo "URL=${URL}"
# echo "INSTALL_DIR=${INSTALL_DIR}"
# echo "BIN_DIR=${BIN_DIR}"
# echo "SCRIPT_DIR=${SCRIPT_DIR}"
# echo "WORK_DIR=${WORK_DIR}"
# echo


# ----------------------------------------
# Download
# ----------------------------------------
wget -q -O "${WORK_DIR}/${FILENAME}.tar.gz" "$URL"


# ----------------------------------------
# Extract
# ----------------------------------------
tar zxf "${WORK_DIR}/${FILENAME}.tar.gz" -C "${WORK_DIR}"


# ----------------------------------------
# Create installation directory
# ----------------------------------------
CURRENT_USER="$(whoami)"

if [ ! -d "${INSTALL_DIR}" ]; then
    sudo mkdir -p "${INSTALL_DIR}"
    sudo chown "${CURRENT_USER}:${CURRENT_USER}" "${INSTALL_DIR}"
fi


# ----------------------------------------
# Remove old files
# ----------------------------------------
rm -rf "${INSTALL_DIR}/*"


# ----------------------------------------
# Copy new files
# ----------------------------------------
cp -a "${WORK_DIR}/${FILENAME}/." "${INSTALL_DIR}/"

cp "${SCRIPT_DIR}/run_basalt.sh"    "${INSTALL_DIR}/bin/"

mkdir -p "${INSTALL_DIR}/etc"
cp "${SCRIPT_DIR}/../etc/basalt_config.json"    "${INSTALL_DIR}/etc/"


# ----------------------------------------
# Create symbolic links
# ----------------------------------------
ln -sf "${INSTALL_DIR}/bin/run_basalt.sh" "$BIN_DIR/run_basalt"


# ----------------------------------------
# Create virtual python environment
# ----------------------------------------
echo "Creating virtual python environment in ${INSTALL_DIR} ..."
rm -rf "${INSTALL_DIR}/.venv"
python3 -m venv "${INSTALL_DIR}/.venv"
"${INSTALL_DIR}/.venv/bin/pip" install --upgrade pip
"${INSTALL_DIR}/.venv/bin/pip" install -r "${INSTALL_DIR}/requirements.txt"
"${INSTALL_DIR}/.venv/bin/pip" list
echo


# ----------------------------------------
# Summary
# ----------------------------------------
echo "basalt v${RELEASE} installed:"
echo "  ${INSTALL_DIR}/bin/basalt"
echo "  ${INSTALL_DIR}/bin/run_basalt.sh"
echo "  ${INSTALL_DIR}/etc/basalt_config.json"
echo "  ${BIN_DIR}/run_basalt -> ${INSTALL_DIR}/bin/run_basalt.sh"
