#!/usr/bin/env bash
# Run from a dedicated checkout. Never run the entire installer with sudo.
set -eu
cd "$(dirname "${BASH_SOURCE[0]}")"
repo=$(pwd -P)
bin="$HOME/.local/bin"
config="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$bin" "$config"
export PATH="$bin:$PATH"

link_if_free() {
    if [[ ! -e $2 && ! -L $2 ]]; then
        ln -s "$1" "$2"
    elif [[ ! $1 -ef $2 ]]; then
        printf 'Keeping existing %s\n' "$2" >&2
    fi
}

packages=()
need() {
    command -v "$1" >/dev/null || packages+=("$2")
}
if command -v apt-get >/dev/null; then
    manager=apt
elif command -v dnf >/dev/null; then
    manager=dnf
else
    manager=none
fi
command -v batcat >/dev/null || need bat bat
command -v fdfind >/dev/null || need fd fd-find
need rg ripgrep
for tool in fzf zoxide jq tmux tree less; do need "$tool" "$tool"; done

if (( ${#packages[@]} )) && [[ ${DOTFILES_SKIP_PACKAGES:-0} != 1 ]]; then
    elevate=()
    if (( EUID != 0 )); then
        elevate=(sudo)
        if [[ ${CODESPACES:-} == true ]]; then elevate+=(-n); fi
    fi
    install_tools() {
        case "$manager" in
            apt) "${elevate[@]}" apt-get update &&
                 "${elevate[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${packages[@]}" ;;
            dnf) "${elevate[@]}" dnf install -y "${packages[@]}" ;;
            *) return 1 ;;
        esac
    }
    install_tools || printf 'Check missing packages and retry: %s\n' "${packages[*]}" >&2
fi
for pair in bat:batcat fd:fdfind; do
    if ! command -v "${pair%:*}" >/dev/null && path=$(type -P "${pair#*:}"); then
        link_if_free "$path" "$bin/${pair%:*}"
    fi
done

link_if_free "$repo/.config/bat" "$config/bat"
link_if_free "$repo/.shellrc.d" "$HOME/.shellrc.d"
bashrc="$HOME/.bashrc"
touch "$bashrc"
if ! grep -Fq '.shellrc.d/*.sh' "$bashrc"; then
    cat >> "$bashrc" <<'BASHRC'

# Personal dotfiles
case ":${PATH}:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
if [[ $- == *i* ]]; then
    for rc in "$HOME"/.shellrc.d/*.sh; do
        if [[ -f "$rc" ]]; then . "$rc"; fi
    done
    unset rc
fi
BASHRC
fi
