#!/bin/bash

set -e

source dev-container-features-test-lib

check "pipx list --short | grep black" bash -c "pipx list --short | grep black"
check "black runs" black --version
# tools from the python feature and the pipx-package share the same PIPX_HOME
check "python feature tools still listed" bash -c "pipx list --short | grep flake8"
# TEMPORARILY DISABLED: pipx (>= 1.19.3) refuses the python feature's group-writable /usr/local/python for non-root users
# ("cannot trust the Python interpreter at /usr/local/python"). Re-enable once fixed upstream in devcontainers/features python.
# check "injection tqdm present" bash -c "pipx runpip black list | grep -i tqdm"

source "$(dirname "$0")/_ownership_checks.sh"

reportResults
