#!/bin/bash

set -e

source dev-container-features-test-lib

check "pipx list --short | grep black" bash -c "pipx list --short | grep black"
check "black runs" black --version
check "black venv uses the python feature interpreter" bash -c "readlink -f /usr/local/py-utils/venvs/black/bin/python | grep -q '^/usr/local/python/'"

source "$(dirname "$0")/_ownership_checks.sh"

reportResults
