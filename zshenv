# set path as the array, path=(dir $path): typeset -U then moves a repeat to the front, where PATH=dir:$PATH adds a second copy
typeset -U path
eval "$(/opt/homebrew/bin/brew shellenv)"
path=("$HOME/.local/bin" $path)

. "$HOME/.config/vite-plus/env"
