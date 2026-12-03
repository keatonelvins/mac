# again after .zshenv, since macOS path_helper reorders PATH in login shells
path=("$HOME/.local/bin" /opt/homebrew/bin /opt/homebrew/sbin $path)
[[ -f "$HOME/.config/vite-plus/env" ]] && . "$HOME/.config/vite-plus/env"
