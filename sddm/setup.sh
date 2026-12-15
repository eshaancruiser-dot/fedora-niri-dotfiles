#!/usr/bin/env bash
set -euo pipefail

THEME_REPO="https://github.com/uiriansan/SilentSDDM"
THEME_COMMIT="8ba4a08"
THEME_DIR="/usr/share/sddm/themes/silent"
DROPIN="/etc/sddm.conf.d/10-silent.conf"

command -v git >/dev/null 2>&1 || {
    echo "ERROR: git is required." >&2
    exit 1
}

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Cloning SilentSDDM..."
git clone --quiet "$THEME_REPO" "$TMP_DIR/theme"
git -C "$TMP_DIR/theme" checkout --quiet --detach "$THEME_COMMIT"

# Reapply the two customizations from the existing installation.
sed -i \
    's|^ConfigFile=.*|ConfigFile=configs/rei.conf|' \
    "$TMP_DIR/theme/metadata.desktop"

sed -i \
    's|^background-fill-mode = "fill"|background-fill-mode = "fit"|' \
    "$TMP_DIR/theme/configs/rei.conf"

grep -q '^ConfigFile=configs/rei.conf$' \
    "$TMP_DIR/theme/metadata.desktop" || {
    echo "ERROR: Could not apply the metadata customization." >&2
    exit 1
}

grep -q '^background-fill-mode = "fit"$' \
    "$TMP_DIR/theme/configs/rei.conf" || {
    echo "ERROR: Could not apply the background-fit customization." >&2
    exit 1
}

# Preserve an existing theme before replacing it.
if sudo test -d "$THEME_DIR"; then
    BACKUP="${THEME_DIR}.backup.$(date +%Y%m%d-%H%M%S)"
    echo "Backing up existing theme to $BACKUP"
    sudo cp -a "$THEME_DIR" "$BACKUP"
fi

sudo install -d "$THEME_DIR"
tar --exclude=.git -C "$TMP_DIR/theme" -cf - . |
    sudo tar -C "$THEME_DIR" -xf -

# Use a drop-in rather than replacing the system's complete SDDM config.
sudo install -d /etc/sddm.conf.d

if sudo test -f "$DROPIN"; then
    sudo cp -a "$DROPIN" "${DROPIN}.backup.$(date +%Y%m%d-%H%M%S)"
fi

sudo tee "$DROPIN" >/dev/null <<'CONFIG'
[General]
InputMethod=qtvirtualkeyboard
GreeterEnvironment=QML2_IMPORT_PATH=/usr/share/sddm/themes/silent/components/,QT_IM_MODULE=qtvirtualkeyboard

[Theme]
Current=silent
CONFIG

echo "Silent SDDM theme installed."
