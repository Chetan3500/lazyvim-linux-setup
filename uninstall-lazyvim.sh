#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Neovim + LazyVim Uninstaller
# Target: Linux Mint / Ubuntu / Debian
#
# Removes:
# - Neovim installed under /opt/nvim
# - /usr/local/bin/nvim symlink
# - LazyVim configuration (optional)
# - Neovim plugins and data (optional)
# - LazyGit installed by the installer (optional)
#
# Preserves:
# - Existing configuration backups
# - Git, Python, Node.js, npm
# - Shared system dependencies
# - Other user files
# ==========================================================

NVIM_INSTALL_DIR="/opt/nvim"
NVIM_BIN="/usr/local/bin/nvim"
LAZYGIT_BIN="/usr/local/bin/lazygit"

CONFIG_DIR="$HOME/.config/nvim"
DATA_DIR="$HOME/.local/share/nvim"
STATE_DIR="$HOME/.local/state/nvim"
CACHE_DIR="$HOME/.cache/nvim"

LAZYROCKS_DIR="$HOME/.local/share/nvim/lazy-rocks"

log()  { echo -e "\n[INFO] $*"; }
warn() { echo -e "\n[WARN] $*"; }
die()  { echo -e "\n[ERROR] $*" >&2; exit 1; }

ask() {
    local answer
    read -r -p "$1 [y/N]: " answer
    [[ "$answer" =~ ^[Yy]$ ]]
}

# ----------------------------------------------------------
# 1. Confirmation
# ----------------------------------------------------------

echo
echo "=========================================="
echo " NEOVIM + LAZYVIM UNINSTALLER"
echo "=========================================="
echo
echo "This script can remove:"
echo " - Neovim installation"
echo " - LazyVim configuration"
echo " - Neovim plugins and application data"
echo " - Neovim state and cache"
echo " - LazyGit executable"
echo
echo "It will NOT remove:"
echo " - Git"
echo " - Python"
echo " - Node.js / npm"
echo " - Shared system dependencies"
echo " - Configuration backups"
echo

ask "Continue with uninstallation?" || {
    log "Uninstallation cancelled."
    exit 0
}

# ----------------------------------------------------------
# 2. Remove Neovim binary and installation
# ----------------------------------------------------------

if [[ -L "$NVIM_BIN" ]]; then

    TARGET="$(readlink -f "$NVIM_BIN" || true)"

    if [[ "$TARGET" == "$NVIM_INSTALL_DIR/bin/nvim" ]]; then
        log "Removing Neovim executable link..."
        sudo rm -f "$NVIM_BIN"
    else
        warn "Neovim link points somewhere else. Preserving it."
    fi

elif [[ -f "$NVIM_BIN" ]]; then
    warn "$NVIM_BIN is not a symlink. Preserving it."
fi

if [[ -d "$NVIM_INSTALL_DIR" ]]; then
    log "Removing Neovim installation..."
    sudo rm -rf -- "$NVIM_INSTALL_DIR"
fi

# Remove timestamped Neovim installation backups
if ask "Remove old /opt/nvim.backup.* directories?"; then
    find /opt -maxdepth 1 -type d \
        -name 'nvim.backup.*' -print

    if ask "Confirm removal of the listed installation backups?"; then
        while IFS= read -r -d '' path; do
            sudo rm -rf -- "$path"
        done < <(
            find /opt -maxdepth 1 -type d \
                -name 'nvim.backup.*' -print0
        )
    fi
fi

# ----------------------------------------------------------
# 3. Remove LazyVim configuration
# ----------------------------------------------------------

if [[ -d "$CONFIG_DIR" ]]; then

    if ask "Remove LazyVim configuration at $CONFIG_DIR?"; then
        rm -rf -- "$CONFIG_DIR"
        log "Configuration removed."
    else
        log "Configuration preserved."
    fi
fi

# ----------------------------------------------------------
# 4. Remove Neovim application data
# ----------------------------------------------------------

if [[ -d "$DATA_DIR" ]]; then

    if ask "Remove Neovim plugins and application data?"; then
        rm -rf -- "$DATA_DIR"
        log "Neovim data removed."
    else
        log "Neovim data preserved."
    fi
fi

# ----------------------------------------------------------
# 5. Remove Neovim state and cache
# ----------------------------------------------------------

if [[ -d "$STATE_DIR" ]]; then

    if ask "Remove Neovim state and logs?"; then
        rm -rf -- "$STATE_DIR"
        log "Neovim state removed."
    fi
fi

if [[ -d "$CACHE_DIR" ]]; then

    if ask "Remove Neovim cache?"; then
        rm -rf -- "$CACHE_DIR"
        log "Neovim cache removed."
    fi
fi

# ----------------------------------------------------------
# 6. Remove LazyRocks data
# ----------------------------------------------------------

if [[ -d "$LAZYROCKS_DIR" ]]; then

    if ask "Remove LazyRocks data?"; then
        rm -rf -- "$LAZYROCKS_DIR"
        log "LazyRocks data removed."
    fi
fi

# ----------------------------------------------------------
# 7. Remove LazyGit executable
# ----------------------------------------------------------

if [[ -L "$LAZYGIT_BIN" ]]; then
    TARGET="$(readlink -f "$LAZYGIT_BIN" || true)"

    if [[ "$TARGET" == "$LAZYGIT_BIN" ]]; then
        warn "Unexpected LazyGit symlink. Preserving it."
    else
        if ask "Remove LazyGit executable at $LAZYGIT_BIN?"; then
            sudo rm -f "$LAZYGIT_BIN"
        fi
    fi

elif [[ -f "$LAZYGIT_BIN" ]]; then
    if ask "Remove LazyGit executable at $LAZYGIT_BIN?"; then
        sudo rm -f "$LAZYGIT_BIN"
    fi
fi

# ----------------------------------------------------------
# 8. Clean up old local Neovim symlink
# ----------------------------------------------------------

OLD_LOCAL_NVIM="$HOME/.local/bin/nvim"

if [[ -L "$OLD_LOCAL_NVIM" ]]; then
    OLD_TARGET="$(readlink -f "$OLD_LOCAL_NVIM" || true)"

    if [[ "$OLD_TARGET" == "$HOME/.local/opt/nvim/bin/nvim" ]]; then
        log "Removing old local Neovim symlink..."
        rm -f "$OLD_LOCAL_NVIM"
    fi
fi

# ----------------------------------------------------------
# 9. Final verification
# ----------------------------------------------------------

hash -r

echo
echo "=========================================="
echo " UNINSTALLATION SUMMARY"
echo "=========================================="

if command -v nvim >/dev/null 2>&1; then
    echo "Neovim: Still available at $(command -v nvim)"
    echo "Another Neovim installation may exist."
else
    echo "Neovim: Removed"
fi

if [[ -d "$CONFIG_DIR" ]]; then
    echo "Configuration: Preserved"
else
    echo "Configuration: Removed"
fi

if command -v lazygit >/dev/null 2>&1; then
    echo "LazyGit: Still available"
else
    echo "LazyGit: Removed"
fi

echo
echo "Configuration backups were preserved."
echo "Shared dependencies were preserved."
echo
log "Uninstallation process completed."
