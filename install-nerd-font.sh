#!/usr/bin/env bash
set -Eeuo pipefail

# Install JetBrainsMono Nerd Font for the current Linux user.
# Designed for Linux Mint / Ubuntu / Debian. Safe to run repeatedly.

FONT_FAMILY="JetBrainsMono"
FONT_DIR="${HOME}/.local/share/fonts/NerdFonts/${FONT_FAMILY}"
API_URL="https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest"
TEMP_DIR=""

log()  { printf '\n[INFO] %s\n' "$*"; }
warn() { printf '\n[WARN] %s\n' "$*" >&2; }
die()  { printf '\n[ERROR] %s\n' "$*" >&2; exit 1; }

cleanup() {
    if [[ -n "${TEMP_DIR}" && -d "${TEMP_DIR}" ]]; then
        rm -rf -- "${TEMP_DIR}"
    fi
}
trap cleanup EXIT

for cmd in curl python3 unzip fc-cache fc-list; do
    command -v "$cmd" >/dev/null 2>&1 || die "Required command '$cmd' is missing. Install it with: sudo apt install curl python3 unzip fontconfig"
done

[[ -n "${HOME:-}" && -d "$HOME" ]] || die "HOME is not set to a valid directory."

log "Checking for an existing ${FONT_FAMILY} Nerd Font installation..."

if fc-list 2>/dev/null | grep -qi 'JetBrainsMono Nerd Font'; then
    log "A JetBrainsMono Nerd Font is already registered with fontconfig."
else
    log "Fetching the latest official Nerd Fonts release metadata..."
    TEMP_DIR="$(mktemp -d)"

    RELEASE_JSON="${TEMP_DIR}/release.json"
    curl -fsSL --retry 3 --retry-delay 2 "$API_URL" -o "$RELEASE_JSON"

    ASSET_URL="$(
        python3 - "$RELEASE_JSON" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as f:
    release = json.load(f)

assets = release.get("assets", [])
matches = [
    asset for asset in assets
    if asset.get("name", "").lower() == "jetbrainsmono.zip"
]
if not matches:
    available = [a.get("name", "") for a in assets if "jetbrainsmono" in a.get("name", "").lower()]
    print("Could not find JetBrainsMono.zip in the latest release. Matching assets: "
          + ", ".join(available), file=sys.stderr)
    sys.exit(1)

print(matches[0]["browser_download_url"])
PY
    )" || die "Could not locate the official JetBrainsMono font archive."

    ARCHIVE="${TEMP_DIR}/JetBrainsMono.zip"
    log "Downloading JetBrainsMono Nerd Font..."
    curl -fL --retry 3 --retry-delay 2 "$ASSET_URL" -o "$ARCHIVE"

    unzip -tq "$ARCHIVE" >/dev/null || die "Downloaded archive failed its integrity test."

    mkdir -p "$FONT_DIR"
    log "Extracting font files into: $FONT_DIR"
    unzip -oq "$ARCHIVE" -d "$FONT_DIR"
fi

log "Refreshing the current user's font cache..."
fc-cache -f "$FONT_DIR"

if fc-list 2>/dev/null | grep -qi 'JetBrainsMono Nerd Font'; then
    log "Font installation verified."
else
    warn "Font files were installed, but fontconfig did not report the expected family name yet."
    warn "Try: fc-cache -f -v"
fi

printf '\n'
printf '%s\n' "=================================================="
printf '%s\n' " JetBrainsMono Nerd Font installation"
printf '%s\n' "=================================================="
printf 'Font directory: %s\n' "$FONT_DIR"
printf '\nAvailable matching font families:\n'
fc-list : family 2>/dev/null | grep -i 'JetBrainsMono Nerd Font' | sort -u || true

cat <<'EOF'

NEXT STEPS
1. Close and reopen your terminal (or restart its profile/session).
2. Open Terminal Preferences -> your active profile -> Text.
3. Enable "Custom font" and select one of:
   - JetBrainsMono Nerd Font
   - JetBrainsMono Nerd Font Mono
4. Apply the setting and restart Neovim.

No Neovim plugins or configuration files were changed.
EOF
