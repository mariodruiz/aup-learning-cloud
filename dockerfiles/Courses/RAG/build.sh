#!/usr/bin/env bash
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT

set -euo pipefail

cp -r ../../../projects/RAG ./course_data
trap 'rm -rf course_data' EXIT

rm -rf course_data/data_cada course_data/.ipynb_checkpoints
find course_data -name __pycache__ -type d -prune -exec rm -rf {} +

docker build ${BASE_IMAGE:+--build-arg BASE_IMAGE="$BASE_IMAGE"} \
  ${HOST_RENDER_GID:+--build-arg HOST_RENDER_GID="$HOST_RENDER_GID"} \
  -t ghcr.io/amdresearch/auplc-rag:latest .
