#!/bin/bash

set -e

source dev-container-features-test-lib

check "pipx list --short | grep black" bash -c "pipx list --short | grep black"
check "black runs" black --version

source "$(dirname "$0")/_ownership_checks.sh"

reportResults
