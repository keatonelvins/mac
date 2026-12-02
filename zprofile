# again after .zshenv, since macOS path_helper reorders PATH in login shells
eval "$(/opt/homebrew/bin/brew shellenv)"
path=("$HOME/.local/bin" $path)
