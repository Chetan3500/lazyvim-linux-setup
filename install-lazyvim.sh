#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Neovim + LazyVim complete installer
# Target: Linux Mint / Ubuntu / Debian
# Architecture: x86_64 / ARM64
#
# Features:
# - Installs latest official Neovim release
# - Installs LazyVim Starter
# - Installs common external dependencies
# - Installs LazyGit
# - Fixes Neovim PATH permanently using /usr/local/bin
# - Preserves existing configurations
# - Safe to execute repeatedly
# ==========================================================

MIN_NVIM_VERSION="0.11.2"
NVIM_INSTALL_DIR="/opt/nvim"
NVIM_BIN="/usr/local/bin/nvim"
LAZYGIT_BIN="/usr/local/bin/lazygit"
CONFIG_DIR="$HOME/.config/nvim"

TEMP_DIR=""
TEMP_DIRS=()

log()  { echo -e "\n[INFO] $*"; }
warn() { echo -e "\n[WARN] $*"; }
die()  { echo -e "\n[ERROR] $*" >&2; exit 1; }

cleanup() {
    local dir
    for dir in "${TEMP_DIRS[@]}"; do
        [[ -n "$dir" && -d "$dir" ]] && rm -rf "$dir"
    done
}
trap cleanup EXIT

# ----------------------------------------------------------
# 1. Verify operating system
# ----------------------------------------------------------

[[ -f /etc/os-release ]] || die "Cannot identify operating system."

source /etc/os-release

case "${ID:-}" in
    linuxmint|ubuntu|debian) ;;
    *) die "Supported systems: Linux Mint, Ubuntu, Debian." ;;
esac

# ----------------------------------------------------------
# 2. Detect architecture
# ----------------------------------------------------------

case "$(uname -m)" in
    x86_64)
        NVIM_ARCH="x86_64"
        LAZYGIT_ARCH="x86_64"
        ;;
    aarch64|arm64)
        NVIM_ARCH="arm64"
        LAZYGIT_ARCH="arm64"
        ;;
    *)
        die "Unsupported architecture: $(uname -m)"
        ;;
esac

# ----------------------------------------------------------
# 3. Install system dependencies
# ----------------------------------------------------------

log "Installing system dependencies..."

sudo apt-get update

sudo apt-get install -y \
    git \
    curl \
    wget \
    ca-certificates \
    ripgrep \
    fd-find \
    fzf \
    unzip \
    tar \
    xclip \
    build-essential \
    make \
    python3 \
    python3-pynvim \
    python3-venv \
    nodejs \
    npm \
    imagemagick \
    sqlite3 \
    libsqlite3-0

# fd command compatibility (Debian/Mint)
if command -v fdfind >/dev/null 2>&1; then
    sudo ln -sfn "$(command -v fdfind)" /usr/local/bin/fd
fi

# ----------------------------------------------------------
# 4. Install / update Neovim
# ----------------------------------------------------------

version_ok() {
    local current="${1#v}"

    [[ "$(printf '%s\n' "$MIN_NVIM_VERSION" "$current" \
        | sort -V | head -n1)" == "$MIN_NVIM_VERSION" ]]
}

CURRENT_VERSION=""

if [[ -x "$NVIM_INSTALL_DIR/bin/nvim" ]]; then
    CURRENT_VERSION="$("$NVIM_INSTALL_DIR/bin/nvim" --version \
        | head -n1 | awk '{print $2}')"
fi

if [[ -n "$CURRENT_VERSION" ]] && version_ok "$CURRENT_VERSION"; then
    log "Neovim $CURRENT_VERSION already installed. Skipping download."
else
    log "Downloading official Neovim release..."

    TEMP_DIR="$(mktemp -d)"
    TEMP_DIRS+=("$TEMP_DIR")

    DOWNLOAD_URL="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz"

    curl -fL --retry 3 "$DOWNLOAD_URL" \
        -o "$TEMP_DIR/nvim.tar.gz"

    mkdir -p "$TEMP_DIR/extracted"

    tar -xzf "$TEMP_DIR/nvim.tar.gz" \
        -C "$TEMP_DIR/extracted"

    EXTRACTED_DIR="$(find "$TEMP_DIR/extracted" \
        -mindepth 1 -maxdepth 1 -type d | head -n1)"

    [[ -x "$EXTRACTED_DIR/bin/nvim" ]] \
        || die "Neovim extraction failed."

    sudo mkdir -p /opt

    if [[ -d "$NVIM_INSTALL_DIR" ]]; then
        sudo mv "$NVIM_INSTALL_DIR" \
            "${NVIM_INSTALL_DIR}.backup.$(date +%Y%m%d%H%M%S)"
    fi

    sudo mv "$EXTRACTED_DIR" "$NVIM_INSTALL_DIR"

    log "Neovim installed."
fi

# ----------------------------------------------------------
# 5. Fix PATH permanently
# ----------------------------------------------------------

log "Configuring Neovim system command..."

sudo mkdir -p /usr/local/bin

sudo ln -sfn "$NVIM_INSTALL_DIR/bin/nvim" "$NVIM_BIN"

# Remove the symlink created by the previous user-local
# installer, if it points to that old installation.
OLD_LOCAL_NVIM="$HOME/.local/bin/nvim"

if [[ -L "$OLD_LOCAL_NVIM" ]]; then
    OLD_TARGET="$(readlink -f "$OLD_LOCAL_NVIM" || true)"

    if [[ "$OLD_TARGET" == "$HOME/.local/opt/nvim/bin/nvim" ]]; then
        rm -f "$OLD_LOCAL_NVIM"
    fi
fi

# ----------------------------------------------------------
# 6. Install LazyGit
# ----------------------------------------------------------

if command -v lazygit >/dev/null 2>&1; then
    log "LazyGit already installed: $(lazygit --version)"
else
    log "Installing LazyGit..."

    TEMP_DIR="$(mktemp -d)"
    TEMP_DIRS+=("$TEMP_DIR")

    API_URL="https://api.github.com/repos/jesseduffield/lazygit/releases/latest"
    RELEASE_JSON="$(curl -fsSL --retry 3 \
        -H 'Accept: application/vnd.github+json' \
        -H 'X-GitHub-Api-Version: 2022-11-28' \
        "$API_URL")" || die "Could not retrieve the latest LazyGit release from GitHub."

    LAZYGIT_URL="$(python3 -c '
import json, re, sys
arch = sys.argv[1]
data = json.load(sys.stdin)
assets = data.get("assets", [])
pattern = re.compile(r"^lazygit_[0-9][^/]*_(?:Linux|linux)_" + re.escape(arch) + r"\.tar\.gz$")
matches = [a.get("browser_download_url", "") for a in assets if pattern.match(a.get("name", ""))]
if not matches:
    names = [a.get("name", "") for a in assets if "lazygit" in a.get("name", "").lower() and a.get("name", "").endswith(".tar.gz")]
    print("No LazyGit release asset matched architecture " + arch + ". Available archives: " + ", ".join(names), file=sys.stderr)
    sys.exit(1)
print(matches[0])
' "$LAZYGIT_ARCH" <<< "$RELEASE_JSON")" || die "Could not find a compatible LazyGit release asset."

    curl -fL --retry 3 "$LAZYGIT_URL" \
        -o "$TEMP_DIR/lazygit.tar.gz"

    tar -xzf "$TEMP_DIR/lazygit.tar.gz" \
        -C "$TEMP_DIR" lazygit

    [[ -x "$TEMP_DIR/lazygit" ]] || die "LazyGit extraction failed."
    sudo install -m 0755 "$TEMP_DIR/lazygit" "$LAZYGIT_BIN"

    log "LazyGit installed: $("$LAZYGIT_BIN" --version)"
fi

# ----------------------------------------------------------
# 7. Install LazyVim Starter
# ----------------------------------------------------------

log "Checking LazyVim configuration..."

if [[ -d "$CONFIG_DIR" ]] && \
   grep -q "LazyVim/LazyVim" "$CONFIG_DIR/lua/config/lazy.lua" 2>/dev/null; then

    log "Existing LazyVim configuration detected. Preserving it."

else
    if [[ -e "$CONFIG_DIR" ]]; then
        BACKUP_DIR="${CONFIG_DIR}.backup.$(date +%Y%m%d%H%M%S)"

        warn "Existing Neovim configuration found."
        log "Backing up to $BACKUP_DIR"

        mv "$CONFIG_DIR" "$BACKUP_DIR"
    fi

    git clone https://github.com/LazyVim/starter "$CONFIG_DIR"

    rm -rf "$CONFIG_DIR/.git"

    log "LazyVim Starter installed."
fi

# ----------------------------------------------------------
# 8. Fix Treesitter runtime path
# ----------------------------------------------------------

OPTIONS_FILE="$CONFIG_DIR/lua/config/options.lua"

mkdir -p "$(dirname "$OPTIONS_FILE")"
touch "$OPTIONS_FILE"

TREESITTER_PATH='vim.opt.rtp:append(vim.fn.stdpath("data") .. "/site")'

if ! grep -Fq "$TREESITTER_PATH" "$OPTIONS_FILE"; then
    {
        echo
        echo "-- Ensure user-installed Treesitter parsers are discoverable."
        echo "$TREESITTER_PATH"
    } >> "$OPTIONS_FILE"

    log "Treesitter runtime path configured."
else
    log "Treesitter runtime path already configured."
fi

# ----------------------------------------------------------
# 9. Verify installations
# ----------------------------------------------------------

log "Running installation checks..."

NVIM_VERSION="$("$NVIM_BIN" --version | head -n1)"

echo
echo "=========================================="
echo " INSTALLATION SUMMARY"
echo "=========================================="
echo "OS:             $PRETTY_NAME"
echo "Architecture:   $(uname -m)"
echo "Neovim:         $NVIM_VERSION"
echo "Neovim binary:  $NVIM_BIN"
echo "LazyGit:        $(command -v lazygit || echo missing)"
echo "Git:            $(command -v git)"
echo "Ripgrep:        $(command -v rg)"
echo "FZF:            $(command -v fzf || echo missing)"
echo "Python:         $(python3 --version)"
echo "Node:           $(node --version 2>/dev/null || echo missing)"
echo "NPM:            $(npm --version 2>/dev/null || echo missing)"
echo "ImageMagick:    $(command -v magick || command -v convert || echo missing)"
echo "SQLite:         $(sqlite3 --version | awk '{print $1}')"
echo "Config:         $CONFIG_DIR"
echo "=========================================="

echo
log "Installation completed successfully."

echo "Next steps:"
echo "1. Open a new terminal, or run: hash -r"
echo "2. Verify: which nvim"
echo "3. Launch: nvim"
echo "4. Wait for LazyVim plugins to install."
echo "5. Install Treesitter parsers inside Neovim:"
echo "   :TSInstall bash python yaml terraform dockerfile json regex"
echo "6. Restart Neovim and run :checkhealth"
