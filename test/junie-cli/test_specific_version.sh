#!/usr/bin/env bash

set -e

source dev-container-features-test-lib

check "junie version is equal to 888.26" sh -c "junie --version | grep '888.26'"

reportResults
