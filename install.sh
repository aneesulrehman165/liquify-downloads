#!/bin/sh
# Liquify Linux installer: download and verify the latest public DEB release.
set -eu

RELEASE_API="https://api.github.com/repos/aneesulrehman165/liquify-downloads/releases/latest"
RELEASES_PAGE="https://github.com/aneesulrehman165/liquify-downloads/releases"

say() { printf '%s\n' "$*"; }
fail() { say "Liquify installer: $*" >&2; exit 1; }

[ "$(id -u)" -ne 0 ] || fail "Run this as your normal desktop user, not as root."
command -v curl >/dev/null 2>&1 || fail "curl is required."
command -v python3 >/dev/null 2>&1 || fail "python3 is required."
command -v sudo >/dev/null 2>&1 || fail "sudo is required to install the Debian package."
command -v apt-get >/dev/null 2>&1 || fail "This installer requires Debian/Ubuntu/Kali with APT."
command -v dpkg >/dev/null 2>&1 || fail "dpkg is required."
command -v sha256sum >/dev/null 2>&1 || fail "sha256sum is required."

if ! command -v gnome-shell >/dev/null 2>&1; then
    fail "GNOME Shell is not installed. Liquify customizes GNOME desktops and will not install a desktop environment for you."
fi
GNOME_MAJOR="$(gnome-shell --version 2>/dev/null | python3 -c 'import re,sys; m=re.search(r"(\d+)",sys.stdin.read()); print(m.group(1) if m else "")')"
[ -n "$GNOME_MAJOR" ] || fail "Could not determine the GNOME Shell version."
[ "$GNOME_MAJOR" -ge 46 ] 2>/dev/null || fail "GNOME Shell 46 or newer is required (detected version $GNOME_MAJOR)."

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT HUP INT TERM

say ""
say "  LIQUIFY — Linux desktop installer"
say "  Looking up the latest official release..."
say ""

curl -fsSL --retry 2 "$RELEASE_API" -o "$TMP_DIR/release.json" ||
    fail "No public Liquify release is available yet, or GitHub could not be reached. Check: $RELEASES_PAGE"

ASSET_INFO="$(python3 - "$TMP_DIR/release.json" <<'PY'
import json
import re
import sys

with open(sys.argv[1], "r", encoding="utf-8") as stream:
    release = json.load(stream)

assets = release.get("assets", [])
pattern = re.compile(r"^liquify_[0-9]+\.[0-9]+\.[0-9]+_all\.deb$")
package = next((a for a in assets if pattern.match(a.get("name", ""))), None)
checksums = next((a for a in assets if a.get("name") == "SHA256SUMS.txt"), None)

if release.get("draft") or release.get("prerelease"):
    raise SystemExit("The latest Liquify release is not a stable public release.")
if not package or not checksums:
    raise SystemExit("The latest release is missing its architecture-independent DEB or SHA256SUMS.txt asset.")

print(package["name"])
print(package["browser_download_url"])
print(checksums["browser_download_url"])
PY
)" || fail "The latest release does not contain the expected Debian package and checksum."

PACKAGE_NAME="$(printf '%s\n' "$ASSET_INFO" | sed -n '1p')"
PACKAGE_URL="$(printf '%s\n' "$ASSET_INFO" | sed -n '2p')"
CHECKSUM_URL="$(printf '%s\n' "$ASSET_INFO" | sed -n '3p')"
[ -n "$PACKAGE_NAME" ] && [ -n "$PACKAGE_URL" ] && [ -n "$CHECKSUM_URL" ] ||
    fail "Could not read the release download links."

say "Downloading $PACKAGE_NAME..."
curl -fL --retry 3 "$PACKAGE_URL" -o "$TMP_DIR/$PACKAGE_NAME" ||
    fail "Could not download the Debian package."
curl -fL --retry 3 "$CHECKSUM_URL" -o "$TMP_DIR/SHA256SUMS.txt" ||
    fail "Could not download the checksum file."

say "Verifying package checksum..."
(
    cd "$TMP_DIR"
    sha256sum -c SHA256SUMS.txt
) || fail "Checksum verification failed. The package will not be installed."

say ""
say "Installing Liquify through APT..."
sudo apt-get update
sudo apt-get install -y "$TMP_DIR/$PACKAGE_NAME"

say ""
say "Applying Liquify to the current desktop user..."
if command -v liquify >/dev/null 2>&1; then
    if liquify apply; then
        rm -f "$HOME/.config/autostart/liquify-first-login.desktop"
        say "Liquify has been applied."
    else
        say "The package is installed. Log into your GNOME desktop and run: liquify apply"
    fi
else
    fail "APT completed but the liquify command was not installed."
fi

say ""
say "Installation finished. Some GNOME Shell extension changes may require logging out and back in."
say "Remove Liquify at any time with: sudo apt remove liquify"
say ""
printf '\033[1;36m'
printf '%s\n' '  ██╗     ██╗ ██████╗ ██╗   ██╗██╗███████╗██╗   ██╗'
printf '%s\n' '  ██║     ██║██╔═══██╗██║   ██║██║██╔════╝╚██╗ ██╔╝'
printf '%s\n' '  ██║     ██║██║   ██║██║   ██║██║█████╗   ╚████╔╝ '
printf '%s\n' '  ██║     ██║██║▄▄ ██║╚██╗ ██╔╝██║██╔══╝    ╚██╔╝  '
printf '%s\n' '  ███████╗██║╚██████╔╝ ╚████╔╝ ██║██║        ██║   '
printf '%s\n' '  ╚══════╝╚═╝ ╚══▀▀═╝   ╚═══╝  ╚═╝╚═╝        ╚═╝   '
printf '\033[0m'
printf '\033[1;33m========================================================================\033[0m\n'
printf '\033[1;92;1m'
printf '%s\n' '                    YOUR DESKTOP. REIMAGINED.'
printf '\033[0m'
printf '\033[1;33m------------------------------------------------------------------------\033[0m\n'
printf '\033[1;96;1m                    aneesulrehman165@gmail.com\033[0m\n'
printf '\033[1;33m========================================================================\033[0m\n'
printf '\n'
