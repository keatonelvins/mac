#!/bin/sh
set -eu
mac=$(cd "$(dirname "$0")" && pwd)

backup() {
  bak="$1.bak"
  if [ -e "$bak" ] || [ -L "$bak" ]; then
    bak="$1.bak.$(date +%Y%m%d%H%M%S)"
  fi
  mv "$1" "$bak"
  echo "moved aside: $bak"
}

link() {
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    backup "$2"
  fi
  mkdir -p "$(dirname "$2")"
  ln -sfn "$1" "$2"
}

stub() {
  line=$1
  dest=$2
  if [ -L "$dest" ]; then
    rm "$dest"
  elif [ -e "$dest" ]; then
    if grep -Fqx "$line" "$dest"; then
      return
    fi
    backup "$dest"
  fi
  mkdir -p "$(dirname "$dest")"
  printf '%s\n' "$line" >"$dest"
}

case "$mac" in
  "$HOME"/*) rel="\$HOME/${mac#"$HOME"/}" ;;
  *) rel="$mac" ;;
esac

# source stubs in ~ so third-party installers don't dirty tracked dotfiles
stub "source \"$rel/zshenv\"" ~/.zshenv
stub "source \"$rel/zprofile\"" ~/.zprofile
stub "source \"$rel/zshrc\"" ~/.zshrc

if [ -d /Applications/Hammerspoon.app ]; then
  link "$mac/hammerspoon.lua" ~/.hammerspoon/init.lua
fi
if [ -d /Applications/Karabiner-Elements.app ]; then
  link "$mac/karabiner" ~/.config/karabiner
fi
link "$mac/rex.lua" ~/.config/rex/init.lua
link "$mac/uv.toml" ~/.config/uv/uv.toml
link "$mac/yt-dlp.conf" ~/.config/yt-dlp/config

git config --global init.defaultBranch main
git config --global pull.rebase true
touch ~/.hushlogin
