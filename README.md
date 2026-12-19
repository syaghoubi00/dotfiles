# dotfiles

Personal Linux dotfiles for Fedora KDE, GitHub Codespaces, and future Linux development containers.

## What it configures

- Bash shell environment, aliases, functions, completions, and key bindings
- Neovim with LazyVim
- Bat, fzf, ripgrep, tmux, and Zoxide
- Optional KDE/Sway desktop tools and configuration
- Git-backed symlinks for portable configuration

The desktop configuration is separate from the shell and CLI installer.

## Quick start

Clone the repository into a persistent checkout and run:

```bash
bash install.sh
```

Do not run the installer with `sudo`. It adds package-manager elevation only when needed.

To configure the shell without installing packages:

```bash
DOTFILES_SKIP_PACKAGES=1 bash install.sh
```

Keep the checkout available because the installer uses symlinks to repository files.

## Supported package managers

The installer detects and supports:

| Package manager | Typical environments |
| --- | --- |
| apt | Ubuntu, Debian, and GitHub Codespaces |
| dnf | Fedora |
| apk | Alpine-based containers |
| pacman | Arch-based distributions |
| zypper | openSUSE |

Package names default to the tool name. Overrides are used where distribution names differ:

| Tool | apt | dnf | apk | pacman | zypper |
| --- | --- | --- | --- | --- | --- |
| bat | bat | bat | bat | bat | bat |
| fd | fd-find | fd | fd | fd | fd |
| rg | ripgrep | ripgrep | ripgrep | ripgrep | ripgrep |

The remaining managed tools use the same package name across supported managers:
`fzf`, `zoxide`, `jq`, `tmux`, `tree`, and `less`.

On Debian/Ubuntu, the installer creates `bat` and `fd` wrappers for the distro-provided `batcat` and `fdfind` commands.

## Shell modules

The installer symlinks `.shellrc.d` into `$HOME/.shellrc.d` and adds an interactive Bash loader to `~/.bashrc`.

Modules load in numbered groups:

- `10-shell` - Bash history and prompt
- `20-environment` - XDG directories, editor, fzf, and application settings
- `30-aliases` - Command aliases
- `40-wrappers` - Interactive tool wrappers
- `50-functions` - Shell functions
- `70-completions` - Tool completions
- `80-bindings` - Interactive key bindings
- `99-last` - Late-loaded integrations

See [.shellrc.d/README.md](.shellrc.d/README.md) for the loader format.

## GitHub Codespaces

In GitHub Codespaces settings, enable automatic dotfiles installation and select this repository.

The installer:

- Uses the existing Codespace user and privileges
- Adds CLI tools through apt when package installation is permitted
- Adds `~/.local/bin` to Bash `PATH`
- Loads `.shellrc.d` only in interactive Bash sessions

See [CODESPACES.md](CODESPACES.md) for verification and troubleshooting steps.

## Fedora KDE

Run the installer from a persistent checkout:

```bash
bash install.sh
```

Shell and CLI configuration is safe to use independently. Desktop configuration under `.config/sway`, `.config/waybar`, `.config/rofi`, and `.config/foot` requires the corresponding desktop packages and is not installed by this script.

## Future containers

The shell installer is designed to work in Linux development containers. Container-specific runtime dependencies should remain in the project's devcontainer configuration rather than in project code or shell startup.

If package installation is restricted, use `DOTFILES_SKIP_PACKAGES=1` and install required tools in the container image.

## Verify installation

Open a fresh Bash terminal and run:

```bash
type -a bat fd rg fzf zoxide jq tmux tree less
bat --version
```

Existing configuration files and symlinks are preserved. If a target already exists and points somewhere else, the installer prints a warning and leaves it unchanged.

## Update

```bash
git pull --ff-only
bash install.sh
```

## Uninstall

Remove only the `# Personal dotfiles` block from `~/.bashrc`, then remove the symlinks created by the installer after confirming their targets:

- `~/.shellrc.d`
- `$XDG_CONFIG_HOME/bat`
- `~/.local/bin/bat`
- `~/.local/bin/fd`

The installer does not uninstall packages.
