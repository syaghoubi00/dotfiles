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
tools=(bat fd rg fzf zoxide jq tmux tree less)

declare -A tool_commands=(
    [bat]="bat batcat"
    [fd]="fd fdfind"
)

declare -A apt_packages=(
    [fd]="fd-find"
    [rg]="ripgrep"
)

declare -A dnf_packages=(
    [rg]="ripgrep"
)

declare -A apk_packages=(
    [rg]="ripgrep"
)

declare -A pacman_packages=(
    [rg]="ripgrep"
)

declare -A zypper_packages=(
    [rg]="ripgrep"
)

if command -v apt-get >/dev/null; then
    manager=apt
elif command -v dnf >/dev/null; then
    manager=dnf
elif command -v apk >/dev/null; then
    manager=apk
elif command -v pacman >/dev/null; then
    manager=pacman
elif command -v zypper >/dev/null; then
    manager=zypper
else
    manager=none
fi

declare -n package_overrides="${manager}_packages" 2>/dev/null || package_overrides=()

for tool in "${tools[@]}"; do
    found=false
    commands="${tool_commands[$tool]:-$tool}"
    for command_name in $commands; do
        if command -v "$command_name" >/dev/null 2>&1; then
            found=true
            break
        fi
    done

    if [[ $found == false ]]; then
        packages+=("${package_overrides[$tool]:-$tool}")
    fi
done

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
            apk) "${elevate[@]}" apk add --no-cache "${packages[@]}" ;;
            pacman) "${elevate[@]}" pacman -S --needed --noconfirm "${packages[@]}" ;;
            zypper) "${elevate[@]}" zypper --non-interactive install "${packages[@]}" ;;
            *) return 1 ;;
        esac
    }
    install_tools || printf 'Check missing packages and retry: %s\n' "${packages[*]}" >&2
fi

for tool in "${tools[@]}"; do
    commands="${tool_commands[$tool]:-}"
    [[ -n $commands ]] || continue

    read -r canonical alternatives <<< "$commands"
    if ! command -v "$canonical" >/dev/null 2>&1; then
        for alternative in $alternatives; do
            if path=$(type -P "$alternative"); then
                link_if_free "$path" "$bin/$canonical"
                break
            fi
        done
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
