# LazyVim Linux Setup

A small collection of Bash scripts for installing and removing a Neovim + LazyVim environment on Linux Mint, Ubuntu and Debian.

**Suggested repository name:** `lazyvim-linux-setup`

The project separates editor installation, terminal font installation and uninstallation into individual scripts.

## Features

- Installs the official Neovim release when the installed version is below the configured minimum.
- Sets up the LazyVim Starter configuration.
- Installs common command-line dependencies.
- Installs LazyGit only when it is not already available.
- Installs JetBrainsMono Nerd Font for the current user.
- Records whether this project installed Neovim and LazyGit, so the uninstaller can avoid removing pre-existing installations.
- Preserves existing Neovim configuration by backing it up before installing LazyVim Starter.

## Repository structure

```text
lazyvim-linux-setup/
├── install-lazyvim.sh
├── install-nerd-font.sh
├── uninstall-lazyvim.sh
└── README.md
```

| File | Purpose |
|---|---|
| `install-lazyvim.sh` | Installs dependencies, Neovim, LazyGit when needed, and LazyVim Starter. |
| `install-nerd-font.sh` | Installs JetBrainsMono Nerd Font for the current user. |
| `uninstall-lazyvim.sh` | Removes project-managed binaries and optionally removes Neovim configuration and data. |
| `README.md` | Project documentation. |

## Requirements

- Linux Mint, Ubuntu or Debian.
- `x86_64` or `ARM64` architecture.
- Internet connection.
- `sudo` access for system package installation and system-wide binaries.

The scripts target a native Linux environment, not Docker.

## Installation

### 1. Clone the repository

Create a GitHub repository named `lazyvim-linux-setup`, then clone it:

```bash
git clone https://github.com/Chetan3500/lazyvim-linux-setup.git
cd lazyvim-linux-setup
```


### 2. Make the scripts executable

```bash
chmod +x install-lazyvim.sh install-nerd-font.sh uninstall-lazyvim.sh
```

### 3. Install Neovim and LazyVim

```bash
./install-lazyvim.sh
```

The installer uses `/opt/nvim` for Neovim and `/usr/local/bin/nvim` for the command.

It installs the latest Neovim release if no suitable installation exists at `/opt/nvim`. If an existing version is at least `0.11.2`, it leaves that installation unchanged. If an older `/opt/nvim` installation is replaced, the previous directory is retained as a timestamped backup.

The installer preserves a detected LazyVim configuration. If another Neovim configuration exists, it backs it up before cloning LazyVim Starter.

Open a new terminal or refresh the shell command cache, then launch Neovim:

```bash
hash -r
nvim
```

On first launch, LazyVim may download its plugins. Allow that process to finish.

### 4. Install the Nerd Font

Run this separately:

```bash
./install-nerd-font.sh
```

The font is installed for the current user under:

```text
~/.local/share/fonts/NerdFonts/JetBrainsMono
```

The script does not change the terminal's selected font.

#### Select the font in Linux Mint Terminal

1. Close and reopen the terminal.
2. Open **Terminal → Preferences**.
3. Select the active profile.
4. Open the **Text** section.
5. Enable **Custom font**.
6. Select a JetBrainsMono Nerd Font variant.
7. Apply the setting and restart Neovim.

To check that Fontconfig can find it:

```bash
fc-list | grep -i "JetBrainsMono Nerd Font"
```

A Nerd Font is needed for many dashboard, status-line and file-explorer icons. Installing it does not automatically select it in your terminal.

## Installation paths

| Path | Purpose |
|---|---|
| `/opt/nvim` | Neovim application files |
| `/usr/local/bin/nvim` | Neovim command symlink created when the path is free |
| `/usr/local/bin/lazygit` | LazyGit binary installed by this script when LazyGit is not already available |
| `~/.config/nvim` | Neovim / LazyVim configuration |
| `~/.local/share/nvim` | Plugins and application data |
| `~/.local/state/nvim` | Neovim state and logs |
| `~/.cache/nvim` | Neovim cache |
| `~/.local/share/fonts/NerdFonts/JetBrainsMono` | User-installed font files |
| `~/.local/state/lazyvim-linux-setup` | Ownership markers used by the uninstaller |

## Uninstallation

Run:

```bash
./uninstall-lazyvim.sh
```

The uninstaller asks before removing managed Neovim and LazyGit binaries. It only removes those binaries when ownership markers indicate that this project installed them. Pre-existing installations without those markers are preserved.

It separately asks whether to remove the Neovim configuration, plugins/application data, state, cache and LazyRocks data. Configuration backup directories are preserved. Shared packages such as Git, Python, Node.js, npm and ripgrep are not removed.

The Nerd Font is installed separately and is not removed by the uninstaller. To remove this project's user font directory:

```bash
rm -rf ~/.local/share/fonts/NerdFonts/JetBrainsMono
fc-cache -f
```

Only run that command if you no longer need the font in other applications.

## Basic usage

Start Neovim:

```bash
nvim
```

Open a project:

```bash
cd ~/projects/my-project
nvim .
```

Open a file:

```bash
nvim main.py
```

### Useful commands

Run these inside Neovim:

| Command | Purpose |
|---|---|
| `:Lazy` | Open the plugin manager |
| `:Lazy sync` | Synchronize plugins with the configuration |
| `:Lazy update` | Update plugins |
| `:Mason` | Manage language servers, formatters and other tools |
| `:LspInfo` | View language-server status for the current buffer |
| `:help` | Open Neovim help |

LazyVim uses `Space` as its default leader key. Use the which-key menu to discover available mappings.

## Language tooling

LazyVim can be extended with language servers, formatters, linters and debuggers. Manage supported tools through:

```vim
:Mason
```

Install tools for the languages and projects you use. Installing a language server or Treesitter parser does not necessarily install the language runtime itself.

## Updating

### Neovim

The installer is not a forced updater: it skips Neovim when `/opt/nvim` already has version `0.11.2` or newer. To update an existing installation to a newer release, follow the official Neovim release instructions:

<https://github.com/neovim/neovim/releases>

### Plugins

Inside Neovim:

```vim
:Lazy sync
```

### Language tools

Open Mason:

```vim
:Mason
```

### Nerd Font

Run the font installer again:

```bash
./install-nerd-font.sh
```

## Troubleshooting

### `nvim: command not found`

Check the binary and command path:

```bash
ls -l /opt/nvim/bin/nvim
ls -l /usr/local/bin/nvim
echo "$PATH"
```

Then refresh the shell command cache:

```bash
hash -r
```

### Dashboard icons appear as boxes or incorrect symbols

1. Confirm the font is installed:

   ```bash
   fc-list | grep -i "JetBrainsMono Nerd Font"
   ```

2. Open terminal profile preferences.
3. Enable the custom font and select a Nerd Font variant.
4. Restart the terminal and Neovim.

### Plugins do not install

Check network connectivity and Git:

```bash
git --version
curl -I https://github.com
```

Then open the plugin manager:

```vim
:Lazy
```

Review any reported download or plugin errors.

### A language server is unavailable

Open Mason:

```vim
:Mason
```

Confirm that the appropriate language server is installed and that its required language runtime is available.

## Project maintenance

Keep each script focused on one responsibility:

- Neovim and LazyVim installation.
- Nerd Font installation.
- Neovim and LazyVim uninstallation.

When changing a script, update this README if supported operating systems, architecture, installation paths, prompts or cleanup behavior change.

Test installation and uninstallation on a system where you can safely recover before recommending the scripts to others.

## Official references

- [Neovim](https://neovim.io/)
- [Neovim releases](https://github.com/neovim/neovim/releases)
- [LazyVim documentation](https://www.lazyvim.org/)
- [LazyVim Starter](https://github.com/LazyVim/starter)
- [lazy.nvim](https://github.com/folke/lazy.nvim)
- [Mason.nvim](https://github.com/mason-org/mason.nvim)
- [Nerd Fonts](https://www.nerdfonts.com/)
- [Nerd Fonts releases](https://github.com/ryanoasis/nerd-fonts/releases)

## License

This project is licensed under the MIT License.
See the [LICENSE](LICENSE) file for details.
