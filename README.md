# Liquify for GNOME

Liquify is a reversible WhiteSur-inspired desktop customization package for Kali Linux and compatible Debian-based GNOME desktops.

## Install

Run this as your normal desktop user in Terminal:

~~~bash
curl -fsSL https://raw.githubusercontent.com/aneesulrehman165/liquify-downloads/main/install.sh | sh
~~~

The installer fetches the latest stable release, downloads the architecture-independent Debian package, verifies its SHA-256 checksum, and installs it through APT. It then applies Liquify to the current GNOME user.

The custom v.gd alias must point to this installer script. Until that alias is created, use the direct URL:

~~~bash
curl -fsSL https://raw.githubusercontent.com/aneesulrehman165/liquify-downloads/main/install.sh | sh
~~~

GNOME Shell 46 or newer is required. The package targets GNOME desktops on Kali Linux, Debian and Ubuntu. It does not install GNOME or replace your desktop environment.

## What it installs

- WhiteSur Light/Dark GTK themes.
- WhiteSur icon and cursor themes.
- The bundled GNOME Shell extensions, including Liquid Glass.
- Preset extension settings and automatic Light/Dark theme synchronization.

The package installs shared assets system-wide but applies GNOME preferences only to the desktop user detected during installation.

## Reversibility

Liquify saves the exact settings it changes before applying its preset. To remove the package and restore those settings:

~~~bash
sudo apt remove liquify
~~~

Restoration runs immediately when a GNOME session is available. If removal happens from a text-only or remote session, a one-time restore helper runs at the user's next desktop login.

To restore the saved settings while keeping the package installed:

~~~bash
liquify restore
~~~

To reapply the preset:

~~~bash
liquify apply
~~~

Upgrading Liquify preserves the original pre-install backup; it does not replace it with the already-customized settings.

## Releases and verification

- [Official Liquify releases](https://github.com/aneesulrehman165/liquify-downloads/releases)
- [Private source/build repository](https://github.com/aneesulrehman165/liquify)
- [SHA256SUMS.txt](https://github.com/aneesulrehman165/liquify-downloads/releases)

Each release includes the DEB and SHA256SUMS.txt. The installer refuses to install a package when its checksum does not match.

## Notes

Some GNOME Shell extensions may require a logout/login after installation. Extension compatibility is controlled by the GNOME Shell version and the upstream extension releases.

The package preserves the user's original GTK 4 stylesheet and the GNOME settings it manages. It does not attempt to restore unrelated preferences or delete personal files.
