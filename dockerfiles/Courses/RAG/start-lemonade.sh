#!/usr/bin/env bash
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT

set -u

if lemonade status >/dev/null 2>&1; then
    echo "Lemonade is already running"
    exit 0
fi

HF_HOME="${LEMONADE_HF_HOME}" nohup lemond "${LEMONADE_CACHE}" >> /tmp/lemond.log 2>&1 &

for _ in $(seq 120); do
    if lemonade status >/dev/null 2>&1; then
        echo "Lemonade ready on http://localhost:13305"
        exit 0
    fi
    sleep 1
done

echo "lemond did not come up - see /tmp/lemond.log" >&2
exit 1
