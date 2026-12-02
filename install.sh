#!/bin/sh
set -eu
mac=$(cd "$(dirname "$0")" && pwd)

link() {
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    mv "$2" "$2.bak"
    echo "moved aside: $2.bak"
  fi
  mkdir -p "$(dirname "$2")"
  ln -sfn "$mac/$1" "$2"
}

link zshenv ~/.zshenv
link zprofile ~/.zprofile
link zshrc ~/.zshrc
link hammerspoon.lua ~/.hammerspoon/init.lua
link karabiner ~/.config/karabiner
link rex.lua ~/.config/rex/init.lua
link uv.toml ~/.config/uv/uv.toml
link yt-dlp.conf ~/.config/yt-dlp/config

git config --global init.defaultBranch main
git config --global pull.rebase true
touch ~/.hushlogin

if command -v uv >/dev/null; then
  uv python install 3.15 --default --preview-features python-install-default
fi
