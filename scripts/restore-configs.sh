#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_SUFFIX=".pre-restore.$(date +%Y%m%d-%H%M%S)"

backup_file() {
    local file="$1"
    if [[ -f "$file" ]]; then
        cp -a "$file" "${file}${BACKUP_SUFFIX}"
        echo "Backed up: $file"
    fi
}

restore_config() {
    local source="$1"
    local destination="$2"

    if [[ ! -f "$source" ]]; then
        echo "ERROR: Missing repository file: $source" >&2
        exit 1
    fi

    mkdir -p "$(dirname "$destination")"
    backup_file "$destination"

    # Adapt the old machine's home path to the current user's home.
    sed "s|/home/sena|$HOME|g" "$source" > "$destination"
    echo "Restored: $destination"
}

restore_config "$ROOT/niri/config.kdl" \
    "$HOME/.config/niri/config.kdl"

restore_config "$ROOT/noctalia/config.toml" \
    "$HOME/.config/noctalia/config.toml"

restore_config "$ROOT/noctalia/settings.toml" \
    "$HOME/.config/noctalia/settings.toml"

# Restore GTK appearance settings when their schemas are available.
if command -v gsettings >/dev/null 2>&1; then
    if [[ -f "$ROOT/appearance/color-scheme.txt" ]] &&
       gsettings list-schemas | grep -qx 'org.gnome.desktop.interface'; then
        value="$(tr -d "'" < "$ROOT/appearance/color-scheme.txt")"
        gsettings set org.gnome.desktop.interface color-scheme "$value"
    fi

    if [[ -f "$ROOT/appearance/gtk-theme.txt" ]] &&
       gsettings list-keys org.gnome.desktop.interface | grep -qx 'gtk-theme'; then
        value="$(tr -d "'" < "$ROOT/appearance/gtk-theme.txt")"
        gsettings set org.gnome.desktop.interface gtk-theme "$value"
    fi

    if [[ -f "$ROOT/appearance/icon-theme.txt" ]] &&
       gsettings list-keys org.gnome.desktop.interface | grep -qx 'icon-theme'; then
        value="$(tr -d "'" < "$ROOT/appearance/icon-theme.txt")"
        gsettings set org.gnome.desktop.interface icon-theme "$value"
    fi
fi

echo
echo "Configuration restore completed."
echo "Existing configurations, if any, were backed up beside the originals."
