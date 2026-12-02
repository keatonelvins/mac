#!/bin/sh
# Set up config files (safe to re-run)
set -eu
mac=$(cd "$(dirname "$0")" && pwd)

link() { # link <path here> <where its app reads it>
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    mv "$2" "$2.bak"
    echo "moved aside: $2.bak"
  fi
  mkdir -p "$(dirname "$2")"
  ln -sfn "$mac/$1" "$2"
}

link zsh/zshenv ~/.zshenv
link zsh/zprofile ~/.zprofile
link zsh/zshrc ~/.zshrc
link hammerspoon ~/.hammerspoon
link karabiner ~/.config/karabiner
link rex.lua ~/.config/rex/init.lua
link uv/uv.toml ~/.config/uv/uv.toml
link yt-dlp/config ~/.config/yt-dlp/config

git config --global init.defaultBranch main
git config --global pull.rebase true

# python: uv's 3.15 is `python`/`python3` (links in ~/.local/bin). uv calls --default experimental.
if command -v uv >/dev/null; then
  uv python install 3.15 --default --preview-features python-install-default
fi
