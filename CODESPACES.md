# Personal terminal setup

In [Codespaces settings](https://github.com/settings/codespaces), enable automatic dotfiles installation and select syaghoubi00/dotfiles after merging. Create a new codespace for each project. Choose Bash in VS Code’s terminal profile menu. A fresh Bash terminal loads the existing shell modules and bat theme.

The installer checks for bat, fd, ripgrep, fzf, zoxide, jq, tmux, tree and less. It uses apt or dnf and makes batcat and fdfind available as bat and fd when necessary. Package installation needs root or sudo access. In restricted images check the creation log for missing packages. Project runtimes belong in the project’s dev container.

## Try it manually

From a persistent checkout of this repository, run `bash install.sh` as your normal user on Fedora or Debian/Ubuntu. For shell configuration only run `DOTFILES_SKIP_PACKAGES=1 bash install.sh`. Keep the checkout in place because the configuration uses symlinks. The desktop installer is separate. This script leaves Git signing, SSH, fonts and desktop settings alone.

Open a fresh Bash terminal and run `type -a bat fd rg fzf zoxide jq tmux tree less` and `bat --version`. If a config path already exists it wins. Check that your existing Bash loader adds ~/.local/bin to PATH if it already loads .shellrc.d.

For existing environments, update the checkout and rerun the script. To undo, remove only the block added under “Personal dotfiles” in ~/.bashrc and the symlinks created by the script after checking their targets. Packages remain installed.
