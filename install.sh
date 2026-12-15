#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_FILE="$ROOT/packages/desktop-packages.txt"

if [[ ! -f "$PACKAGE_FILE" ]]; then
    echo "ERROR: Missing $PACKAGE_FILE" >&2
    exit 1
fi

if ! grep -q '^ID=fedora$' /etc/os-release; then
    echo "ERROR: This installer is intended for Fedora." >&2
    exit 1
fi

mapfile -t PACKAGES < <(
    grep -Ev '^[[:space:]]*(#|$)' "$PACKAGE_FILE"
)

if [[ ${#PACKAGES[@]} -eq 0 ]]; then
    echo "ERROR: The package list is empty." >&2
    exit 1
fi

echo "Installing core desktop packages..."
sudo dnf install -y "${PACKAGES[@]}"

echo
echo "Enabling essential system services..."
sudo systemctl enable NetworkManager bluetooth

echo
echo "Restoring Niri and Noctalia configurations..."
bash "$ROOT/scripts/restore-configs.sh"

echo
echo "Installing Silent SDDM theme..."
bash "$ROOT/sddm/setup.sh"

echo
echo "Enabling SDDM when no other display manager owns the login service..."
CURRENT_DM="$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null || true)"

if [[ -z "$CURRENT_DM" || "$CURRENT_DM" == *"/sddm.service" ]]; then
    sudo systemctl enable sddm
else
    echo "A different display manager is already configured:"
    echo "  $CURRENT_DM"
    echo "Leaving it unchanged. Switch to SDDM manually if desired."
fi

echo
echo "Running verification..."
bash "$ROOT/scripts/verify.sh"

echo
echo "Installation steps completed."
echo "No services were restarted and your current session was not logged out."
echo "Reboot when you are ready to test the restored desktop."
