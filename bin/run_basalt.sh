#!/bin/bash

# Copyright (c) 2026 embed-dsp, All Rights Reserved.
# Author: Gudmundur Bogason <gb@embed-dsp.com>


# Strict mode: exit on error, unset variable, or pipeline failure
set -euo pipefail


# Directory of this script
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

# FIXME: This template only work with the Qwen3.8 templates
# BASALT_CHAT_TEMPLATE=/opt/llm_models/froggeric/Qwen-Fixed-Chat-Templates/v22.5/chat_template.jinja \

# --host 0.0.0.0: listen on all interfaces (reachable from the network).
# --host 127.0.0.1 (the engine default) for local-machine-only.
# --port: the TCP port to listen on (8080 is the engine default).
exec ${SCRIPT_DIR}/basalt serve --config "${SCRIPT_DIR}/../etc/basalt_config.json" --host 0.0.0.0 --port 8080
