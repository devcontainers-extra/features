#!/usr/bin/env bash

set -e

source dev-container-features-test-lib

check "junie is installed" junie --version

reportResults
