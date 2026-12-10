#!/bin/bash
# Shared checks for the PIPX_HOME ownership/permission handling in install.sh.
# Newer pipx (>= 1.19.3) refuses to use a PIPX_HOME it doesn't trust, so the feature
# installs with the home owned by root:pipx and hands it to the remote user afterwards.
# Source this after dev-container-features-test-lib.

PIPX_HOME_DIR="${PIPX_HOME:-/usr/local/py-utils}"
EXPECTED_USER="${EXPECTED_USER:-vscode}"

echo "pipx version: $(pipx --version)"
echo "python3 version: $(python3 --version)"
ls -ld "${PIPX_HOME_DIR}" "${PIPX_HOME_DIR}/bin" "${PIPX_HOME_DIR}/venvs" || true

check "running as non-root ${EXPECTED_USER}" bash -c "[ \"\$(id -un)\" = \"${EXPECTED_USER}\" ]"
check "PIPX_HOME owned by ${EXPECTED_USER}" bash -c "[ \"\$(stat -c %U '${PIPX_HOME_DIR}')\" = '${EXPECTED_USER}' ]"
check "PIPX_HOME group is pipx" bash -c "[ \"\$(stat -c %G '${PIPX_HOME_DIR}')\" = 'pipx' ]"
check "nothing in PIPX_HOME owned by another user" bash -c "[ -z \"\$(find '${PIPX_HOME_DIR}' ! -user '${EXPECTED_USER}' -print -quit)\" ]"
check "${EXPECTED_USER} is in the pipx group" bash -c "id -nG '${EXPECTED_USER}' | grep -qw pipx"
check "nothing in PIPX_HOME is world-writable" bash -c "[ -z \"\$(find '${PIPX_HOME_DIR}' ! -type l -perm -o+w -print -quit)\" ]"

# The real regression: pipx must still accept PIPX_HOME when the (non-root) user uses it later.
check "non-root user can pipx install" pipx install --pip-args=--no-cache-dir cowsay
check "newly installed app runs" cowsay --help
check "non-root user can pipx uninstall" pipx uninstall cowsay
