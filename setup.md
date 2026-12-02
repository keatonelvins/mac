set up this mac for me. install what's missing, skip what's already here, and stop for me at anything that needs my password, a login or a permission prompt. when you're done, tell me what you did and what's left.

~/os is everything: each folder in it is its own repo on github (keatonelvins/<folder>), except notes, which is plain files, and ~/os itself. if it isn't all here yet, copy it over the tailnet from the machine that has it, leaving node_modules behind: notes, the projects' secrets (.dev.vars) and their gitignored media only exist on disk. bring along the few things that live outside it too: ~/.claude/settings.json, ~/.config/exa/key, and git's user.name and user.email.

## homebrew

install homebrew, then:
- vp, from the voidzero-dev/vite-plus tap (formula voidzero-dev/vite-plus/vp): the only node and pnpm. run `vp env setup` after, since zshenv sources the env file it writes
- uv: the only python
- gh, shellcheck (lints the harness scripts), bash (macOS ships 3.2)
- ripgrep, jq, fzf (fuzzy picker), zoxide (`z`: jump to a folder by name)
- photos and video:
  - imagemagick (`magick`: convert, resize, composite, contact sheets)
  - vips (like magick but fast and light on memory, for big batches)
  - exiftool (photo metadata)
  - oxipng (shrinks a png without changing a pixel)
  - pngquant (shrinks a png a lot by cutting it to a palette)
  - ffmpeg (cut, convert and inspect video and audio)
- zsh-autosuggestions, zsh-syntax-highlighting
- casks: tailscale-app, zed, hammerspoon (hotkeys and window scripts, in lua), karabiner-elements (keyboard remapping)

no node, pnpm or js tools from brew: their formulas pull in brew's own node.

## js tools

all on vp's node, installed from ~ so they don't pick up a project's node pin: `vp install -g @playwright/cli portless agent-browser cf` (they update with `vp update -g`). then:
- `playwright-cli install --skills --global` for its claude skill (a copy, so run it again after updating), and `playwright-cli install-browser` for webkit and chromium
- `agent-browser install` for its chrome

## python tools

`uv tool install 'yt-dlp[curl-cffi,default]'` (video and audio from the web) and `uv tool install parakeet-mlx` (transcribes audio on the mac's gpu). they update with `uv tool upgrade --all`.

## config

- `~/os/mac/install.sh` links the zsh, hammerspoon, karabiner, rex, uv and yt-dlp configs to where their apps read them, sets git's defaults, and makes uv's python the default `python`
- `~/os/mac/macos.sh` sets system defaults and restarts finder, so check with me first
- then in a new shell, `vp env doctor` should show node and pnpm as vp's, and `which -a node` should find nothing else

## claude

- ~/.claude/CLAUDE.md is the one line `@~/os/harness/CLAUDE.md`
- link each script in ~/os/harness (exa, pwa) into ~/.local/bin, and each folder in ~/os/harness/skills into ~/.claude/skills
- link the same cloudflare skills the other machine has, from the cloudflare marketplace clone (os.md's dev section says why they're links, and why only some)
- `rex skill setup` for rex's skill and session hook

## with me

- tailscale: sign in to the gorgon-bonito tailnet
- `gh auth login`, then `gh auth setup-git`
- hammerspoon and karabiner: accessibility and input monitoring in system settings
- rex: install the app and sign in
- the portless proxy: `portless proxy start --port 1355 --https` (it trusts its own CA in the keychain)
- the apps my hotkeys open (`apps` in ~/os/mac/hammerspoon/init.lua): ask me which ones this mac gets
- anything ~/os/os.md has listed for this machine
