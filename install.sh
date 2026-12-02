#!/bin/sh
# Put this Mac's settings in place: each file here is linked to where its app reads it, and git gets
# its defaults. Safe to re-run: a real file in the way moves to <name>.bak. macos.sh is separate, run
# by hand, since it restarts Finder.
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

# the two git asks for itself: the first branch of a new repo, and how a pull meets diverged history
git config --global init.defaultBranch main
git config --global pull.rebase true
