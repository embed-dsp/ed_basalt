#!/bin/bash

# Copyright (c) 2026 embed-dsp, All Rights Reserved.
# Author: Gudmundur Bogason <gb@embed-dsp.com>


# Strict mode: exit on error, unset variable, or pipeline failure
set -euo pipefail


# One repo id per download; local dir is derived as its basename under /opt/llm_models/jesdga/
DIR_LIST=(
    "jesdga/Qwen3.6-35B-A3B-Basalt"
    "jesdga/Qwen3.8-27B-Basalt"
    "jesdga/Inkling-2-Mini-Basalt"
    "jesdga/Gemma-4-Basalt"
    "jesdga/Gemma-4-Basalt"
    "jesdga/Gemma-4-Basalt"
)

# One file per download, parallel to DIR_LIST
NAME_LIST=(
    "Qwen3.6-35B-A3B-NVFP4.basalt"
    "Qwen3.8-27B-QUASAR-NVFP4.basalt"
    "Inkling-2-Mini-NVFP4-MX8.basalt"
    "Gemma-4-12B-it-F8.basalt"
    "Gemma-4-26B-A4B-it-NVFP4-F8.basalt"
    "Gemma-4-31B-it-NVFP4-F8.basalt"
)

for i in "${!DIR_LIST[@]}"; do
    hf download "${DIR_LIST[$i]}" "${NAME_LIST[$i]}" --local-dir "/opt/llm_models/${DIR_LIST[$i]}"
done
