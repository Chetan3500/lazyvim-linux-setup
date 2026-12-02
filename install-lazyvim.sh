#!/usr/bin/env bash
set -Eeuo pipefail

# Neovim + LazyVim installer for Linux Mint / Ubuntu / Debian.
# Supports x86_64 and ARM64. Safe to rerun.

MIN_NVIM_VERSION="0.11.2"
NVIM_INSTALL_DIR="/opt/nvim"
NVIM_BIN="/usr/local/bin/nvim"
LAZYGIT_BIN="/usr/local/bin/lazygit"
CONFIG_DIR="${HOME}/.config/nvim"
STATE_DIR="${HOME}/.local/state/lazyvim-linux-setup"
NVIM_OWNED_MARKER="${STATE_DIR}/owns-nvim"
LAZYGIT_OWNED_MARKER="${STATE_DIR}/owns-lazygit"

TEMP_DIRS=()
log()  { printf '\n[INFO] %s\n' "$*"; }
warn() { printf '\n[WARN] %s\n' "$*" >&2; }
die()  { printf '\n[ERROR] %s\n' "$*" >&2; exit 1; }

cleanup() {
    local dir
    for dir in "${TEMP_DIRS[@]}"; do
        [[ -n "$dir" && -d "$dir" ]] && rm -rf -- "$dir"
    done
}
trap cleanup EXIT

[[ -n "${HOME:-}" && -d "$HOME" ]] || die "HOME is not set to a valid directory."
[[ -f /etc/os-release ]] || die "Cannot identify operating system."
# shellcheck disable=SC1091
source /etc/os-release

case "${ID:-}" in
    linuxmint|ubuntu|debian) ;;
    *) die "Supported systems: Linux Mint, Ubuntu and Debian." ;;
esac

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

log "Installing system dependencies..."
sudo apt-get update
sudo apt-get install -y \
    git curl wget ca-certificates ripgrep fd-find fzf unzip tar xclip \
    build-essential make python3 python3-pynvim python3-venv nodejs npm \
    imagemagick sqlite3 libsqlite3-0

# Debian and Ubuntu-family packages commonly expose fd as fdfind.
if command -v fdfind >/dev/null 2>&1; then
    sudo ln -sfn "$(command -v fdfind)" /usr/local/bin/fd
fi

version_ok() {
    local current="${1#v}"
    [[ "$(printf '%s\n' "$MIN_NVIM_VERSION" "$current" | sort -V | head -n1)" == "$MIN_NVIM_VERSION" ]]
}

mkdir -p "$STATE_DIR"

CURRENT_VERSION=""
if [[ -x "${NVIM_INSTALL_DIR}/bin/nvim" ]]; then
    CURRENT_VERSION="$("${NVIM_INSTALL_DIR}/bin/nvim" --version | head -n1 | awk '{print $2}')"
fi

if [[ -n "$CURRENT_VERSION" ]] && version_ok "$CURRENT_VERSION"; then
    log "Neovim ${CURRENT_VERSION} already meets the minimum version; leaving it unchanged."
else
    log "Installing the latest official Neovim release..."
    TEMP_DIR="$(mktemp -d)"
    TEMP_DIRS+=("$TEMP_DIR")
    DOWNLOAD_URL="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz"
    curl -fL --retry 3 --retry-delay 2 "$DOWNLOAD_URL" -o "${TEMP_DIR}/nvim.tar.gz"
    mkdir -p "${TEMP_DIR}/extracted"
    tar -xzf "${TEMP_DIR}/nvim.tar.gz" -C "${TEMP_DIR}/extracted"
    EXTRACTED_DIR="$(find "${TEMP_DIR}/extracted" -mindepth 1 -maxdepth 1 -type d | head -n1)"
    [[ -n "$EXTRACTED_DIR" && -x "${EXTRACTED_DIR}/bin/nvim" ]] || die "Neovim extraction failed."

    sudo mkdir -p /opt
    if [[ -e "$NVIM_INSTALL_DIR" ]]; then
        BACKUP_DIR="${NVIM_INSTALL_DIR}.backup.$(date +%Y%m%d%H%M%S)"
        warn "Existing ${NVIM_INSTALL_DIR} does not meet the minimum version."
        log "Moving it to ${BACKUP_DIR}"
        sudo mv "$NVIM_INSTALL_DIR" "$BACKUP_DIR"
    fi
    sudo mv "$EXTRACTED_DIR" "$NVIM_INSTALL_DIR"
    touch "$NVIM_OWNED_MARKER"
    log "Neovim installed and recorded as managed by this setup."
fi

log "Configuring the Neovim command..."
sudo mkdir -p /usr/local/bin
if [[ -e "$NVIM_BIN" || -L "$NVIM_BIN" ]]; then
    if [[ -L "$NVIM_BIN" ]] && [[ "$(readlink -f "$NVIM_BIN" || true)" == "${NVIM_INSTALL_DIR}/bin/nvim" ]]; then
        :
    elif [[ -x "$NVIM_BIN" ]]; then
        warn "${NVIM_BIN} already exists and is not this project's Neovim link; preserving it."
    else
        warn "${NVIM_BIN} exists but is not the expected symlink; preserving it."
    fi
else
    sudo ln -s "${NVIM_INSTALL_DIR}/bin/nvim" "$NVIM_BIN"
fi

# Remove only the legacy link created by an older version of this setup.
OLD_LOCAL_NVIM="${HOME}/.local/bin/nvim"
if [[ -L "$OLD_LOCAL_NVIM" ]] &&
   [[ "$(readlink -f "$OLD_LOCAL_NVIM" || true)" == "${HOME}/.local/opt/nvim/bin/nvim" ]]; then
    rm -f "$OLD_LOCAL_NVIM"
fi

if command -v lazygit >/dev/null 2>&1; then
    log "LazyGit already available at $(command -v lazygit); leaving it unchanged."
else
    log "Installing LazyGit..."
    TEMP_DIR="$(mktemp -d)"
    TEMP_DIRS+=("$TEMP_DIR")
    API_URL="https://api.github.com/repos/jesseduffield/lazygit/releases/latest"
    RELEASE_JSON="$(curl -fsSL --retry 3 -H 'Accept: application/vnd.github+json' "$API_URL")" \
        || die "Could not retrieve the latest LazyGit release metadata."
    LAZYGIT_URL="$(python3 -c '
import json, re, sys
arch = sys.argv[1]
data = json.load(sys.stdin)
pattern = re.compile(r"^lazygit_[0-9][^/]*_(?:Linux|linux)_" + re.escape(arch) + r"\.tar\.gz$")
matches = [a.get("browser_download_url", "") for a in data.get("assets", []) if pattern.match(a.get("name", ""))]
if not matches:
    print("No LazyGit release archive found for " + arch, file=sys.stderr)
    sys.exit(1)
print(matches[0])
' "$LAZYGIT_ARCH" <<< "$RELEASE_JSON")" || die "Could not find a compatible LazyGit release archive."

    curl -fL --retry 3 --retry-delay 2 "$LAZYGIT_URL" -o "${TEMP_DIR}/lazygit.tar.gz"
    tar -xzf "${TEMP_DIR}/lazygit.tar.gz" -C "$TEMP_DIR" lazygit
    [[ -x "${TEMP_DIR}/lazygit" ]] || die "LazyGit extraction failed."
    # Do not overwrite a file that appeared at this path after the initial lookup.
    [[ ! -e "$LAZYGIT_BIN" && ! -L "$LAZYGIT_BIN" ]] || die "${LAZYGIT_BIN} appeared during installation; refusing to overwrite it."
    sudo install -m 0755 "${TEMP_DIR}/lazygit" "$LAZYGIT_BIN"
    touch "$LAZYGIT_OWNED_MARKER"
fi

log "Checking LazyVim configuration..."
if [[ -d "$CONFIG_DIR" ]] && grep -q "LazyVim/LazyVim" "$CONFIG_DIR/lua/config/lazy.lua" 2>/dev/null; then
    log "Existing LazyVim configuration detected; preserving it."
else
    if [[ -e "$CONFIG_DIR" ]]; then
        BACKUP_DIR="${CONFIG_DIR}.backup.$(date +%Y%m%d%H%M%S)"
        warn "Existing Neovim configuration found."
        log "Backing it up to ${BACKUP_DIR}"
        mv "$CONFIG_DIR" "$BACKUP_DIR"
    fi
    git clone https://github.com/LazyVim/starter "$CONFIG_DIR"
    rm -rf "${CONFIG_DIR}/.git"
    log "LazyVim Starter installed."
fi

OPTIONS_FILE="${CONFIG_DIR}/lua/config/options.lua"
mkdir -p "$(dirname "$OPTIONS_FILE")"
touch "$OPTIONS_FILE"
TREESITTER_PATH='vim.opt.rtp:append(vim.fn.stdpath("data") .. "/site")'
if ! grep -Fq "$TREESITTER_PATH" "$OPTIONS_FILE"; then
    {
        printf '\n'
        printf '%s\n' '-- Make user-installed Treesitter parsers discoverable.'
        printf '%s\n' "$TREESITTER_PATH"
    } >> "$OPTIONS_FILE"
fi

log "Installation summary"
printf 'OS:             %s\n' "${PRETTY_NAME:-unknown}"
printf 'Architecture:   %s\n' "$(uname -m)"
printf 'Neovim:         %s\n' "$("${NVIM_INSTALL_DIR}/bin/nvim" --version | head -n1)"
printf 'Neovim command: %s\n' "$NVIM_BIN"
printf 'LazyGit:        %s\n' "$(command -v lazygit || printf 'not found')"
printf 'Config:         %s\n' "$CONFIG_DIR"
printf '\nInstallation finished. Open a new terminal or run "hash -r", then launch "nvim".\n'
