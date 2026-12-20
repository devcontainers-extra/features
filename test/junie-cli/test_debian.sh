#!/usr/bin/env bash

set -e

source dev-container-features-test-lib

check "junie is installed" junie --version
check "~/.local/share/junie is owned by the current user" test "$(stat -c %u "$HOME/.local/share/junie")" = "$(id -u)"

reportResults
