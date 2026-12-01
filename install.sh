#!/bin/bash
#
# Install php-switch-scripts and allow every user to run php-switch
# without a sudo password.
# Usage: bash install.sh   (asks for your sudo password once)

set -euo pipefail

REPO_URL="https://github.com/sunnysideup/php-switch-scripts.git"
BIN_DIR="/usr/local/bin"
SUDOERS_FILE="/etc/sudoers.d/php-switch"

# Re-run as root if needed
if [ "$EUID" -ne 0 ]; then
	exec sudo bash "$0" "$@"
fi

# git is needed for the clone
if ! command -v git >/dev/null; then
	apt-get update && apt-get install -y git
fi

# Clean up leftovers from older installs
rm -rf "$BIN_DIR/php-switch-scripts"

# Work in a temporary folder that is always removed afterwards
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

echo "* Cloning php-switch-scripts..."
git clone --depth 1 "$REPO_URL" "$WORK_DIR/repo"

echo "* Running setup.sh..."
(cd "$WORK_DIR/repo" && bash setup.sh)

echo "* Installing commands to $BIN_DIR..."
install -o root -g root -m 0755 "$WORK_DIR/repo/php-switch" "$BIN_DIR/php-switch"
if [ -f "$WORK_DIR/repo/php-switch-system-update" ]; then
	install -o root -g root -m 0755 "$WORK_DIR/repo/php-switch-system-update" "$BIN_DIR/php-switch-system-update"
fi

echo "* Allowing php-switch without a sudo password..."
echo "ALL ALL=(root) NOPASSWD: $BIN_DIR/php-switch" > "$WORK_DIR/sudoers"
visudo -cf "$WORK_DIR/sudoers" >/dev/null
install -o root -g root -m 0440 "$WORK_DIR/sudoers" "$SUDOERS_FILE"

echo "* Done. Try: php-switch 8.3"
