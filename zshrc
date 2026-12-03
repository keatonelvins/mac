setopt interactive_comments
bindkey -e

HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt extended_history share_history hist_ignore_dups hist_ignore_space hist_verify

autoload -Uz compinit
if () { (( $# )) } ~/.zcompdump(N.mh-24); then
  compinit -C
else
  compinit
fi
zmodload zsh/complist
setopt complete_in_word always_to_end
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ''
bindkey -M menuselect '^[[Z' reverse-menu-complete

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search; zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search
bindkey '^[[3~' delete-char '^[[H' beginning-of-line '^[[F' end-of-line

autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats ' on %B%F{magenta}%b%f%%b'
add-zsh-hook precmd vcs_info
setopt prompt_subst
PROMPT='%B%F{cyan}%1~%f%b${vcs_info_msg_0_} %(?.%F{green}.%F{red})❯%f '

export CLICOLOR=1
if (( $+commands[eza] )); then
  alias l='eza --group-directories-first --no-user --time-style=relative'
  alias ll='eza -l --group-directories-first --no-user --time-style=relative'
  alias lt='eza --tree --level=2 --group-directories-first --no-user --time-style=relative'
fi

[[ -t 0 ]] && (( $+commands[fzf] )) && source <(fzf --zsh)
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# -c:a alac is spelled out because yt-dlp drops the codec on its own
yt() {
  yt-dlp --no-playlist -f bestaudio -x --audio-format alac \
    --ppa 'ExtractAudio+ffmpeg_o:-c:a alac -sample_fmt s16p' \
    --parse-metadata 'uploader:(?P<uploader>.+?)(?: - Topic)?$' \
    --parse-metadata 'title:(?P<artist>.+?) - (?P<track>.+)' \
    --replace-in-metadata 'track,title' '(?i)\s*[(\[][^)\]]*(official|video|audio|lyrics?|visuali[sz]er|4k|hd)[^)\]]*[)\]]' '' \
    --embed-metadata --embed-thumbnail --convert-thumbnails jpg --ppa 'ThumbnailsConvertor+ffmpeg_o:-vf crop=min(iw\,ih):min(iw\,ih)' \
    --sponsorblock-remove music_offtopic \
    -P ~/Downloads -P "temp:${TMPDIR:-/tmp}" -o '%(artist&{} - |)s%(track,title)s.%(ext)s' \
    --progress --print after_move:filepath --exec 'after_move:open -R' "$@"
}

# again after compinit: vp's completion only loads here, and login shells need Vite+ put back first on PATH
[[ -f "$HOME/.config/vite-plus/env" ]] && . "$HOME/.config/vite-plus/env"

[[ -f /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh   # keep last
