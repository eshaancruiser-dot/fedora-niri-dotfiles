#!/usr/bin/env bash
set -u

echo "===== CONFIGURATION FILES ====="
for file in \
    "$HOME/.config/niri/config.kdl" \
    "$HOME/.config/noctalia/config.toml" \
    "$HOME/.config/noctalia/settings.toml"; do
    if [[ -f "$file" ]]; then
        echo "OK: $file"
    else
        echo "MISSING: $file"
    fi
done

echo
echo "===== NIRI CONFIGURATION ====="
if command -v niri >/dev/null 2>&1; then
    niri validate
else
    echo "Niri is not installed."
fi

echo
echo "===== SDDM THEME ====="
if [[ -f /usr/share/sddm/themes/silent/metadata.desktop ]]; then
    echo "Silent theme files found."
    grep '^ConfigFile=' /usr/share/sddm/themes/silent/metadata.desktop
    grep '^background-fill-mode' \
        /usr/share/sddm/themes/silent/configs/rei.conf
else
    echo "Silent theme is missing."
fi

echo
echo "===== DISPLAY MANAGER ====="
systemctl is-enabled sddm 2>/dev/null || true
readlink -f /etc/systemd/system/display-manager.service 2>/dev/null || true

echo
echo "===== CORE PACKAGES ====="
for package in niri noctalia sddm foot swaybg; do
    rpm -q "$package" 2>/dev/null || echo "MISSING: $package"
done
