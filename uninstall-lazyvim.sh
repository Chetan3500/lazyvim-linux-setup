#!/usr/bin/env bash
set -Eeuo pipefail

# Remove only Neovim/LazyGit resources recorded as installed by this project.
# User configuration, data and backups are individually optional.

NVIM_INSTALL_DIR="/opt/nvim"
NVIM_BIN="/usr/local/bin/nvim"
LAZYGIT_BIN="/usr/local/bin/lazygit"

CONFIG_DIR="${HOME}/.config/nvim"
DATA_DIR="${HOME}/.local/share/nvim"
STATE_DIR="${HOME}/.local/state/nvim"
CACHE_DIR="${HOME}/.cache/nvim"
LAZYROCKS_DIR="${HOME}/.local/share/nvim/lazy-rocks"

PROJECT_STATE_DIR="${HOME}/.local/state/lazyvim-linux-setup"
NVIM_OWNED_MARKER="${PROJECT_STATE_DIR}/owns-nvim"
LAZYGIT_OWNED_MARKER="${PROJECT_STATE_DIR}/owns-lazygit"

log()  { printf '\n[INFO] %s\n' "$*"; }
warn() { printf '\n[WARN] %s\n' "$*" >&2; }

ask() {
    local answer
    read -r -p "$1 [y/N]: " answer
    [[ "$answer" =~ ^[Yy]$ ]]
}

printf '\n==========================================\n'
printf ' NEOVIM + LAZYVIM UNINSTALLER\n'
printf '==========================================\n'
cat <<EOF
This script can remove project-managed Neovim and LazyGit installations,
and optionally remove your Neovim configuration, plugins, state and cache.

It does not remove shared system packages such as Git, Python, Node.js,
npm, ripgrep, fd-find, FZF or ImageMagick. Configuration backup folders
are preserved.
EOF

ask "Continue with uninstallation?" || {
    log "Uninstallation cancelled."
    exit 0
}

# Remove Neovim only if this project recorded that it installed /opt/nvim.
if [[ -f "$NVIM_OWNED_MARKER" ]]; then
    if [[ -d "$NVIM_INSTALL_DIR" ]]; then
        if ask "Remove project-managed Neovim at ${NVIM_INSTALL_DIR}?"; then
            if [[ -L "$NVIM_BIN" ]] &&
               [[ "$(readlink -f "$NVIM_BIN" || true)" == "${NVIM_INSTALL_DIR}/bin/nvim" ]]; then
                sudo rm -f "$NVIM_BIN"
            fi
            sudo rm -rf -- "$NVIM_INSTALL_DIR"
            rm -f "$NVIM_OWNED_MARKER"
            log "Project-managed Neovim removed."
        else
            log "Neovim installation preserved."
        fi
    else
        rm -f "$NVIM_OWNED_MARKER"
    fi
else
    log "No Neovim ownership marker found; preserving ${NVIM_INSTALL_DIR} and ${NVIM_BIN}."
fi

# LazyGit is removed only if the installer created it.
if [[ -f "$LAZYGIT_OWNED_MARKER" ]]; then
    if [[ -f "$LAZYGIT_BIN" && ! -L "$LAZYGIT_BIN" ]]; then
        if ask "Remove project-managed LazyGit at ${LAZYGIT_BIN}?"; then
            sudo rm -f "$LAZYGIT_BIN"
            rm -f "$LAZYGIT_OWNED_MARKER"
            log "Project-managed LazyGit removed."
        else
            log "LazyGit preserved."
        fi
    else
        warn "The recorded LazyGit path is missing or is not a regular file; preserving it."
    fi
else
    log "No LazyGit ownership marker found; preserving any existing LazyGit installation."
fi

if [[ -d "$CONFIG_DIR" ]]; then
    if ask "Remove Neovim configuration at ${CONFIG_DIR}?"; then
        rm -rf -- "$CONFIG_DIR"
        log "Neovim configuration removed."
    else
        log "Neovim configuration preserved."
    fi
fi

if [[ -d "$DATA_DIR" ]]; then
    if ask "Remove Neovim plugins and application data at ${DATA_DIR}?"; then
        rm -rf -- "$DATA_DIR"
        log "Neovim application data removed."
    else
        log "Neovim application data preserved."
    fi
fi

if [[ -d "$STATE_DIR" ]] && ask "Remove Neovim state and logs at ${STATE_DIR}?"; then
    rm -rf -- "$STATE_DIR"
    log "Neovim state removed."
fi

if [[ -d "$CACHE_DIR" ]] && ask "Remove Neovim cache at ${CACHE_DIR}?"; then
    rm -rf -- "$CACHE_DIR"
    log "Neovim cache removed."
fi

if [[ -d "$LAZYROCKS_DIR" ]] && ask "Remove LazyRocks data at ${LAZYROCKS_DIR}?"; then
    rm -rf -- "$LAZYROCKS_DIR"
    log "LazyRocks data removed."
fi

# Remove only the legacy local link created by an older version of this setup.
OLD_LOCAL_NVIM="${HOME}/.local/bin/nvim"
if [[ -L "$OLD_LOCAL_NVIM" ]] &&
   [[ "$(readlink -f "$OLD_LOCAL_NVIM" || true)" == "${HOME}/.local/opt/nvim/bin/nvim" ]]; then
    if ask "Remove legacy Neovim symlink at ${OLD_LOCAL_NVIM}?"; then
        rm -f "$OLD_LOCAL_NVIM"
    fi
fi

# Keep ownership metadata if a managed installation was deliberately retained.
if [[ ! -f "$NVIM_OWNED_MARKER" && ! -f "$LAZYGIT_OWNED_MARKER" ]]; then
    rmdir "$PROJECT_STATE_DIR" 2>/dev/null || true
fi

hash -r
printf '\n==========================================\n'
printf ' UNINSTALLATION SUMMARY\n'
printf '==========================================\n'
if command -v nvim >/dev/null 2>&1; then
    printf 'Neovim command still available: %s\n' "$(command -v nvim)"
else
    printf 'Neovim command: not found\n'
fi
if command -v lazygit >/dev/null 2>&1; then
    printf 'LazyGit still available: %s\n' "$(command -v lazygit)"
else
    printf 'LazyGit command: not found\n'
fi
printf 'Configuration backups were not removed.\n'
printf 'Shared system dependencies were not removed.\n'
log "Uninstallation process completed."
