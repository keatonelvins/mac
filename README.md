# mac

Personal macOS dotfiles and reference tool list. Kept loose on purpose—each machine only installs what it actually uses.

## Apply config

```sh
./install.sh    # stubs ~/.zsh*, links configs (GUI apps only if installed)
./macos.sh      # optional: Finder defaults
```

## Tools I reach for

**Homebrew** (no `node`/`pnpm` from brew—`vp` manages Node):
- Runtimes: `voidzero-dev/vite-plus/vp` (then `vp env setup`), `uv`
- Shell & CLI: `gh`, `ripgrep`, `jq`, `fzf`, `zoxide`, `eza`, `shellcheck`, `bash`, `zsh-autosuggestions`, `zsh-syntax-highlighting`
- Media (as needed): `ffmpeg`, `imagemagick`, `vips`, `exiftool`, `oxipng`, `pngquant`
- Networking: `tailscale-app` (cask)
- Desktop casks (laptop / GUI Macs): `zed`, `hammerspoon`, `karabiner-elements` (+ Rex)

**Global JS CLIs** (run from `~` so they don't pick up a project's Node pin):
```sh
vp install -g portless cf agent-browser @playwright/cli
```

**Global Python CLIs**:
```sh
uv tool install 'yt-dlp[curl-cffi,default]'
uv tool install parakeet-mlx
```
