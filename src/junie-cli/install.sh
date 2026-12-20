#!/usr/bin/env bash

set -e

VERSION="${VERSION:-"latest"}"

# Clean up
rm -rf /var/lib/apt/lists/*

if [ "$(id -u)" -ne 0 ]; then
    echo -e 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

# Checks if packages are installed and installs them if not
check_packages() {
    if type apt-get >/dev/null 2>&1; then
        if ! dpkg -s "$@" >/dev/null 2>&1; then
            if [ "$(find /var/lib/apt/lists/* 2>/dev/null | wc -l)" = "0" ]; then
                echo "Running apt-get update..."
                apt-get update -y
            fi
            apt-get -y install --no-install-recommends "$@"
        fi
    elif type apk >/dev/null 2>&1; then
        apk add --no-cache "$@"
    elif type dnf >/dev/null 2>&1; then
        dnf install -y "$@"
    elif type yum >/dev/null 2>&1; then
        yum install -y "$@"
    fi
}

check_packages ca-certificates curl unzip

# Clean up apt lists to keep image size small
if type apt-get >/dev/null 2>&1; then
    rm -rf /var/lib/apt/lists/*
fi

# Determine the devcontainer user and home
if [ -z "$_REMOTE_USER" ]; then
    _REMOTE_USER="root"
fi

if [ -z "$_REMOTE_USER_HOME" ]; then
    if [ "$_REMOTE_USER" = "root" ]; then
        _REMOTE_USER_HOME="/root"
    else
        # shellcheck disable=2016
        _REMOTE_USER_HOME="$(su - "$_REMOTE_USER" -c 'echo "$HOME"')"
    fi
    export _REMOTE_USER_HOME
fi

INSTALL_CMD=""
if [ "$VERSION" = "latest" ] || [ "$VERSION" = "stable" ] || [ -z "$VERSION" ]; then
    INSTALL_CMD="curl -fsSL https://junie.jetbrains.com/install.sh | bash"
elif [ "$VERSION" = "eap" ]; then
    INSTALL_CMD="curl -fsSL https://junie.jetbrains.com/install-eap.sh | bash"
else
    TARGET_VERSION="${VERSION#v}"
    INSTALL_CMD="curl -fsSL https://junie.jetbrains.com/install.sh | JUNIE_VERSION=\"$TARGET_VERSION\" bash"
fi

echo "Installing Junie CLI for user '$_REMOTE_USER'..."

if [ "$_REMOTE_USER" = "root" ]; then
    bash -c "$INSTALL_CMD"
else
    su - "$_REMOTE_USER" -c "$INSTALL_CMD"
fi

# Copy the binary shim to /usr/local/bin for global access
mkdir -p /usr/local/bin
cp "$_REMOTE_USER_HOME/.local/bin/junie" /usr/local/bin/junie
chmod a+x /usr/local/bin/junie

echo 'Done!'
