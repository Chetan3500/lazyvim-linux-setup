# Neovim + LazyVim — Linux Development Environment

A ready-to-use terminal-based development environment powered by Neovim and LazyVim.

This setup is intended for Linux Mint, Ubuntu and Debian users who want a modern code editor without manually configuring Neovim and its plugins.

---

## 1. Overview

### What are Neovim and LazyVim?

| Component | Purpose |
|---|---|
| Neovim | Modern terminal-based text editor |
| LazyVim | Preconfigured Neovim distribution |
| lazy.nvim | Plugin manager |
| Treesitter | Syntax highlighting and code parsing |
| Telescope | File and text searching |
| Mason | Language tooling installation |
| LSP | Code intelligence and diagnostics |

### Why this setup?

- Minimal manual configuration.
- Ready-to-use development environment.
- Terminal-based workflow.
- Supports multiple programming languages.
- Suitable for Linux administration and DevOps.
- Open-source and customizable.

## 2. System Requirements

Recommended environment:

- Linux Mint / Ubuntu / Debian
- Neovim 0.11.2 or newer
- Git
- Curl
- Ripgrep
- fd
- Build tools

Check your environment:

```bash
uname -a
nvim --version
git --version
```

## 3. Installation

### Step 1: Download the installer

Save the installation script as:

```text
install-lazyvim.sh
```

### Step 2: Make it executable

```bash
chmod +x install-lazyvim.sh
```

### Step 3: Execute

```bash
./install-lazyvim.sh
```

The script handles:

1. Operating system verification.
2. Architecture detection.
3. Dependency installation.
4. Neovim version checking.
5. Neovim installation when required.
6. Existing configuration backup.
7. LazyVim Starter installation.
8. Installation verification.

### Step 4: Launch Neovim

Open a new terminal or reload your profile:

```bash
source ~/.profile
```

Launch:

```bash
nvim
```

The first launch automatically downloads the required plugins.

Wait for the installation to complete and restart Neovim.

---

## 4. Directory Structure

The main directories used by this installation:

```text
~/
├── .config/
│   └── nvim/
│       ├── init.lua
│       ├── lazy-lock.json
│       ├── lua/
│       │   ├── config/
│       │   │   ├── autocmds.lua
│       │   │   ├── keymaps.lua
│       │   │   ├── lazy.lua
│       │   │   └── options.lua
│       │   └── plugins/
│       └── stylua.toml
│
├── .local/
│   ├── bin/
│   │   └── nvim
│   └── opt/
│       └── nvim/
│
└── .local/share/nvim/
    └── lazy/
        └── Installed plugins
```

Important locations:

| Directory | Purpose |
|---|---|
| ~/.config/nvim | Neovim configuration |
| ~/.local/share/nvim | Plugins and application data |
| ~/.local/state/nvim | State and logs |
| ~/.local/opt/nvim | Neovim installation |
| ~/.local/bin | Neovim executable link |

---

## 5. Basic Neovim Usage

Neovim has different operating modes.

### Normal mode

Default mode used for navigation and commands.

Press:

```text
Esc
```

to return to Normal mode.

### Insert mode

Used to write and edit text.

```text
i  - Insert before cursor
a  - Insert after cursor
o  - Create a new line below
O  - Create a new line above
```

### Visual mode

Used to select text.

```text
v       - Character selection
V       - Line selection
Ctrl+v  - Block selection
```

### Command mode

Press:

```text
:
```

Then enter a command.

Examples:

```vim
:w       " Save
:q       " Quit
:wq      " Save and quit
:q!      " Quit without saving
:qa      " Quit all windows
```

---

## 6. Essential Keyboard Shortcuts

LazyVim uses the Space key as its default leader key.

### File operations

| Shortcut | Action |
|---|---|
| Space + e | Open file explorer |
| Space + ff | Find files |
| Space + fg | Search text in project |
| Space + fr | Recent files |
| Space + fp | Open projects (if configured) |
| Space + / | Search within current file |

### Editing

| Shortcut | Action |
|---|---|
| i | Insert text |
| Esc | Normal mode |
| u | Undo |
| Ctrl + r | Redo |
| dd | Delete line |
| yy | Copy line |
| p | Paste |
| x | Delete character |
| ciw | Change current word |
| gg | Go to beginning |
| G | Go to end |

### Windows and tabs

| Shortcut | Action |
|---|---|
| Space + w | Window commands |
| Ctrl + h | Move to left window |
| Ctrl + j | Move to lower window |
| Ctrl + k | Move to upper window |
| Ctrl + l | Move to right window |
| Tab | Next buffer |
| Shift + Tab | Previous buffer |

### Help

```vim
:help
```

Open LazyVim keymap information:

```vim
:Lazy
```

Use the built-in which-key interface to discover available shortcuts.

---

## 7. Working with Projects

You can open an existing project directly.

Example:

```bash
cd ~/projects/android-automation
nvim .
```

You can also open an individual file:

```bash
nvim main.py
```

Open multiple files:

```bash
nvim main.py config.yaml README.md
```

Recommended project organization:

```text
projects/
├── python-projects/
├── bash-scripts/
├── aws-labs/
├── terraform-labs/
├── docker-projects/
└── linux-administration/
```

Use Neovim as the editor for these projects.

---

## 8. Plugin Management

LazyVim uses lazy.nvim to manage plugins.

Open the plugin manager:

```vim
:Lazy
```

Common commands:

| Command | Purpose |
|---|---|
| :Lazy | Open plugin manager |
| :Lazy sync | Install and update plugins |
| :Lazy update | Update plugins |
| :Lazy clean | Remove unused plugins |
| :Lazy profile | Inspect startup performance |

Plugins are generally managed through your configuration.

Configuration location:

```text
~/.config/nvim/lua/plugins/
```

Avoid manually editing plugin source files.

---

## 9. Language Support

LazyVim can be extended to support different languages.

Examples:

| Language | Typical tooling |
|---|---|
| Python | Pyright, Ruff |
| Bash | Bash Language Server |
| Lua | Lua Language Server |
| YAML | YAML Language Server |
| JSON | JSON Language Server |
| Terraform | Terraform Language Server |
| Docker | Docker Language Server |

Open Mason:

```vim
:Mason
```

This provides an interface to install supported language servers, formatters and other tools.

Note: Installing a language server does not automatically install the corresponding programming language or runtime.

For example, Python itself should be installed separately.

---

## 10. Useful Commands

### Check Neovim version

```bash
nvim --version
```

### Check executable location

```bash
which nvim
```

### Check configuration directory

```bash
ls -la ~/.config/nvim
```

### Check installed plugins

```bash
ls ~/.local/share/nvim/lazy/
```

### Check Neovim health

Inside Neovim:

```vim
:checkhealth
```

### Open configuration directly

```bash
cd ~/.config/nvim
nvim .
```

---

## 11. Updating Neovim and LazyVim

### Update Neovim

The installer checks the installed version and installs the latest official release when necessary.

Run the installation script again after reviewing its backup behavior.

### Update plugins

Inside Neovim:

```vim
:Lazy sync
```

Restart Neovim after updates if necessary.

### Update Mason tools

Inside Neovim:

```vim
:Mason
```

Review available updates and manage the installed language tools.

---

## 12. Backup and Restore

### Backup configuration

```bash
cp -a ~/.config/nvim \
  ~/.config/nvim.backup
```

### Backup plugins and data

```bash
cp -a ~/.local/share/nvim \
  ~/.local/share/nvim.backup
```

### Restore configuration

```bash
mv ~/.config/nvim \
  ~/.config/nvim.failed

mv ~/.config/nvim.backup \
  ~/.config/nvim
```

Restart:

```bash
nvim
```

Keep your backups until you have verified that the restored setup works.

---

## 13. Troubleshooting

### Problem: nvim command not found

Reload the profile:

```bash
source ~/.profile
```

Check:

```bash
echo "$PATH"
which nvim
```

### Problem: Plugins are not installing

Check internet connectivity and Git:

```bash
git --version
curl -I https://github.com
```

Then run:

```vim
:Lazy sync
```

### Problem: Neovim starts with errors

Run:

```vim
:checkhealth
```

Inspect logs:

```bash
ls ~/.local/state/nvim/
```

### Problem: Missing language server

Open:

```vim
:Mason
```

Install the appropriate language server and check its dependencies.

### Problem: Configuration is broken

Move the current configuration aside:

```bash
mv ~/.config/nvim ~/.config/nvim.failed
```

Then reinstall the LazyVim Starter configuration.

Do not delete your old configuration until you have checked whether you need anything from it.

---

## 14. Native Installation vs Docker

This installation uses native Neovim.

| Feature | Native | Docker |
|---|---|---|
| Installation | Direct | Container image |
| Project access | Direct filesystem | Volume mounting |
| Startup | Simple | Container startup |
| Persistence | Local directories | Requires persistent volumes |
| Isolation | Uses host environment | Container isolation |
| Best suited for | Daily development | Reproducible isolated environments |

For this workstation, native installation is the preferred approach.

---

## 15. Uninstallation

To remove Neovim installed by this script:

```bash
rm -f ~/.local/bin/nvim
rm -rf ~/.local/opt/nvim
```

Remove LazyVim configuration:

```bash
rm -rf ~/.config/nvim
```

Remove plugins and application data:

```bash
rm -rf ~/.local/share/nvim
rm -rf ~/.local/state/nvim
rm -rf ~/.local/cache/nvim
```

Note: If Neovim was previously installed through APT, removing the local installation does not remove the APT package.

---

## 16. Recommended Learning Approach

Don't spend time customizing Neovim initially.

Follow this sequence:

| Stage | Learn |
|---|---|
| 1 | Open and close Neovim |
| 2 | Normal and Insert modes |
| 3 | Save, edit and delete |
| 4 | Navigate files |
| 5 | Search files and text |
| 6 | Work with project directories |
| 7 | Understand plugins |
| 8 | Learn LSP and formatting |

Use Neovim regularly for your existing Linux and Python work.

---

## 17. Official Resources

- Neovim: https://neovim.io/
- Neovim GitHub: https://github.com/neovim/neovim
- LazyVim: https://www.lazyvim.org/
- LazyVim Starter: https://github.com/LazyVim/starter
- LazyVim Keymaps: https://www.lazyvim.org/keymaps
- LazyVim Plugins: https://www.lazyvim.org/plugins
- lazy.nvim: https://github.com/folke/lazy.nvim

---

## Project Status

| Component | Status |
|---|---|
| Neovim | Installed through setup script |
| LazyVim Starter | Installed through setup script |
| Plugin manager | lazy.nvim |
| Configuration | Default LazyVim configuration |
| Custom plugins | Not added |
| Custom keymaps | Not added |
| Language tooling | Install as needed |

**Philosophy:** Keep the editor simple. Use the defaults. Customize only when a real requirement appears.

This keeps the development environment maintainable and avoids spending more time configuring the editor than actually developing.
