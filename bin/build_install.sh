#!/bin/bash

# Copyright (c) 2026 embed-dsp, All Rights Reserved.
# Author: Gudmundur Bogason <gb@embed-dsp.com>


# Strict mode: exit on error, unset variable, or pipeline failure
set -euo pipefail


# Directory of this script.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

# Repository root.
REPO_DIR="$(dirname "$SCRIPT_DIR")"

# Cloned basalt repository.
BASALT_DIR="${REPO_DIR}/github/basalt"

# Installation directory.
INSTALL_DIR=/opt/basalt

# Directory for symbolic links to installed binaries.
BIN_DIR=/opt/bin

# Release to build; if omitted, the latest release tag from github.
RELEASE="${1:-}"

# Scratch directory for the packaged archive; removed on exit
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "${WORK_DIR}"' EXIT

# echo "BASALT_DIR=${BASALT_DIR}"
# echo "INSTALL_DIR=${INSTALL_DIR}"
# echo "BIN_DIR=${BIN_DIR}"
# echo "RELEASE=${RELEASE}"
# echo "WORK_DIR=${WORK_DIR}"
# echo


# ----------------------------------------
# Checkout
# ----------------------------------------

# Source the CUDA environment. Basalt needs CUDA 13.0 or newer.
source "${REPO_DIR}/../../nvidia/ed_nvidia_cuda/bin/setenv_fedora_cuda_13.1.sh"

# Clone github repo if it does not exist.
if [ ! -d "$BASALT_DIR" ]; then
    mkdir -p "$(dirname "$BASALT_DIR")"
    git clone https://github.com/jesdga95/basalt.git "$BASALT_DIR"
fi

# Enter github repo.
cd "$BASALT_DIR"

# Fetch the latest tags from github.
git fetch --tags --force

# Check out the release tag (basalt tags releases as vN.N.N).
if [ -n "$RELEASE" ]; then
    TAG="v${RELEASE#v}"
else
    TAG="$(git for-each-ref --sort=-v:refname --count=1 --format='%(refname:short)' 'refs/tags/v*')"
fi
# echo "TAG=${TAG}"
git checkout "$TAG"


# ----------------------------------------
# Build
# ----------------------------------------

# Clean old build directory.
if [ -d "build" ]; then
    rm -rf build/*
fi

cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CUDA_ARCHITECTURES=120 \
    -DBUILD_TESTING=OFF \
    -DBASALT_MODELS=all

# Build. Ships the executables into the repository's bin/ directory:
# basalt, basalt-bench, basalt-probe, basalt-vision.
cmake --build build -j8


# ----------------------------------------
# Package
# ----------------------------------------

# Pack the built tree into the release archive, the same one github publishes.
ARCHIVE="$(python3 tools/package_release.py --tag "${TAG}" --platform linux-x64 --out "${WORK_DIR}")"
# echo "ARCHIVE=${ARCHIVE}"


# ----------------------------------------
# Install
# ----------------------------------------

# Create installation directory
CURRENT_USER="$(whoami)"

if [ ! -d "${INSTALL_DIR}" ]; then
    sudo mkdir -p "${INSTALL_DIR}"
    sudo chown "${CURRENT_USER}:${CURRENT_USER}" "${INSTALL_DIR}"
fi

# Remove old files
rm -rf "${INSTALL_DIR}/*"

# Copy new files
tar zxf "${ARCHIVE}" -C "${WORK_DIR}"
cp -a "${WORK_DIR}/basalt-${TAG}-linux-x64/." "${INSTALL_DIR}/"

cp "${SCRIPT_DIR}/run_basalt.sh" "${INSTALL_DIR}/bin/"

mkdir -p "${INSTALL_DIR}/etc"
cp "${REPO_DIR}/etc/basalt_config.json" "${INSTALL_DIR}/etc/"

# Create symbolic links
ln -sf "${INSTALL_DIR}/bin/run_basalt.sh" "$BIN_DIR/run_basalt"

# Create virtual python environment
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
echo "basalt ${TAG} built from source and installed:"
echo "  ${INSTALL_DIR}/bin/basalt"
echo "  ${INSTALL_DIR}/bin/basalt-bench"
echo "  ${INSTALL_DIR}/bin/basalt-probe"
echo "  ${INSTALL_DIR}/bin/basalt-vision"
echo "  ${INSTALL_DIR}/bin/run_basalt.sh"
echo "  ${INSTALL_DIR}/etc/basalt_config.json"
echo "  ${BIN_DIR}/run_basalt -> ${INSTALL_DIR}/bin/run_basalt.sh"
