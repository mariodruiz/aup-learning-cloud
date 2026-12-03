#!/usr/bin/env bash
# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT

/usr/local/bin/start-lemonade.sh > /dev/null 2>&1 &
exec "$@"
