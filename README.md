# Fedora Niri + Noctalia Desktop

A reproducible configuration for my Fedora Niri and Noctalia desktop.

## What this repository restores

- Niri window-manager configuration
- Noctalia configuration and wallpaper automation settings
- GTK appearance preferences
- Core desktop packages
- Silent SDDM theme, pinned to a known commit, with my two theme customizations

## What it does not back up

- Personal documents, downloads, or other personal files
- Browser profiles, cookies, or passwords
- Application data, caches, or temporary files
- Wallpaper image collection
- Complete installed-package inventory
- Optional applications

The wallpaper configuration expects the wallpaper collection at:

`~/Pictures/Wallpaper`

Copy your wallpaper collection separately if you want the wallpaper automation to work after reinstalling.

## Fresh Fedora installation

Install Git, then run:

```bash
sudo dnf install -y git
git clone https://github.com/eshaancruiser-dot/fedora-niri-dotfiles.git
cd fedora-niri-dotfiles
./install.sh
```

The installer uses Fedora repositories for the core packages. It backs up existing configuration files before restoring the repository versions.

## Important notes

- This configuration is based on Fedora 45.
- The Niri output configuration may need adjustment on different hardware.
- The installer does not restart your display manager or log you out.
- If another display manager is already configured, the installer leaves it unchanged.
- Review the package manifest and configuration files before running the installer.

## Optional applications

`packages/flatpak-apps.txt` is a reference list of optional Flatpak
applications. These are not installed by the core desktop installer.
