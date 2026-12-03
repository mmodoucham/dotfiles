# Set runtime file location
export HISTFILE="$HOME/.zsh_history"
export ZSH_COMPDUMP="$HOME/.zcompdump"
export ZSH_SESSION_DIR="$HOME/.zsh_sessions"

# History
SAVEHIST=50000
HISTSIZE=50000
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify

# Editor
export EDITOR="nvim"
export SUDO_EDITOR="$EDITOR"

# Disable zsh session saving
DISABLE_AUTO_TITLE="true"
ZSH_DISABLE_SESSIONS="true"

# --- Homebrew env (Apple Silicon) ---
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# --- zsh completion (init once) ---
autoload -Uz compinit
if [[ -z "${__COMPINIT_DONE:-}" ]]; then
    compinit -d "${ZSH_COMPDUMP:-$HOME/.zcompdump}"
    __COMPINIT_DONE=1
fi

# --- Azure CLI completion (lazy-loaded) ---
az() {
    unset -f az
    autoload -U +X bashcompinit && bashcompinit
    AZ_COMPLETION="$(brew --prefix 2>/dev/null)/etc/bash_completion.d/az"
    [[ -r "$AZ_COMPLETION" ]] && source "$AZ_COMPLETION"
    az "$@"
}

# --- Docker CLI completions ---
if [[ -d "$HOME/.docker/completions" ]]; then
    fpath=($HOME/.docker/completions $fpath)
fi

# --- NVM (lazy-loaded for fast shell startup) ---
export NVM_DIR="$HOME/.nvm"
_load_nvm() {
    unset -f nvm node npm npx 2>/dev/null
    [ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ] && \. "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
    [ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ] && \. "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"
}
# Wrappers are self-contained: they unset themselves first (no recursion if the
# real binary never loads), only call _load_nvm if it exists (the wrappers can be
# inherited into subshells that lack the helper), and fall back to `command` so a
# missing/failed nvm load still runs the real binary on PATH.
nvm() {
    unset -f nvm node npm npx 2>/dev/null
    (( $+functions[_load_nvm] )) && _load_nvm
    # nvm.sh defines `nvm` as a function, not a PATH binary, so call it directly.
    nvm "$@"
}
node() {
    unset -f nvm node npm npx 2>/dev/null
    (( $+functions[_load_nvm] )) && _load_nvm
    command node "$@"
}
npm() {
    unset -f nvm node npm npx 2>/dev/null
    (( $+functions[_load_nvm] )) && _load_nvm
    command npm "$@"
}
npx() {
    unset -f nvm node npm npx 2>/dev/null
    (( $+functions[_load_nvm] )) && _load_nvm
    command npx "$@"
}

# Auto-switch node version when entering a directory with .nvmrc
_nvmrc_hook() {
    if [ -f ".nvmrc" ]; then
        _load_nvm
        nvm use 2>/dev/null
    fi
}
autoload -U add-zsh-hook
add-zsh-hook chpwd _nvmrc_hook

# --- Google Cloud SDK (lazy-loaded) ---
gcloud() {
    unset -f gcloud gsutil bq
    [ -f "$HOME/google-cloud-sdk/path.zsh.inc" ] && . "$HOME/google-cloud-sdk/path.zsh.inc"
    [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ] && . "$HOME/google-cloud-sdk/completion.zsh.inc"
    gcloud "$@"
}
gsutil() {
    unset -f gcloud gsutil bq
    gcloud --help >/dev/null 2>&1
    gsutil "$@"
}
bq() {
    unset -f gcloud gsutil bq
    gcloud --help >/dev/null 2>&1
    bq "$@"
}

# --- gcloud fast switchers (fzf) ---
# gcsa: switch active account   gcsp: switch project   gcs: both
gcsa() {
    local acct
    acct=$(gcloud auth list --format="value(account)" 2>/dev/null \
        | fzf --prompt='gcloud account  ' --height=40% --reverse \
              --header="Current: $(gcloud config get-value account 2>/dev/null)") || return
    [[ -n "$acct" ]] && gcloud config set account "$acct"
}
gcsp() {
    local proj
    proj=$(gcloud projects list --format="value(projectId,name)" 2>/dev/null \
        | column -t \
        | fzf --prompt='gcloud project  ' --height=60% --reverse \
              --header="Account: $(gcloud config get-value account 2>/dev/null) | Current: $(gcloud config get-value project 2>/dev/null)" \
        | awk '{print $1}') || return
    [[ -n "$proj" ]] && gcloud config set project "$proj"
}
gcs() { gcsa && gcsp; }

# PATH
[[ -d /opt/homebrew/sbin ]] && export PATH="/opt/homebrew/sbin:$PATH"
export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.console-ninja/.bin:$PATH"

# Enable colored ls output
if [[ -x "$(command -v dircolors)" ]]; then
    eval "$(dircolors ~/.config/dircolors/.dircolors)"
else
    export CLICOLOR=1
    export LSCOLORS="Exfxcxdxbxegedabagacad"
fi

# App Aliases
alias py="python3"
alias cu="cursor ."
alias ze="zed ."  # not z: that is zoxide
if [[ "$OSTYPE" == darwin* ]]; then
    alias mrdp="open /Applications/Microsoft\ Remote\ Desktop.app"
    alias notion="open /Applications/Notion.app"
    alias burp="open /Applications/Burp\ Suite\ Community\ Edition.app"
    alias postman="open /Applications/Postman.app"
    alias zoom="open /Applications/zoom.us.app"
    alias rider="open ~/Applications/Rider.app"
    alias webstorm="open ~/Applications/WebStorm.app"
    alias datagrip="open ~/Applications/DataGrip.app"
    alias mongosh="open /Applications/MongoDB\ Compass.app"
    alias redis="open /Applications/Redis\ Insight.app"
    alias photoshop="open /Applications/Adobe\ Photoshop\ 2026/Adobe\ Photoshop\ 2026.app"
    alias premiere="open /Applications/Adobe\ Premiere\ Pro\ 2026/Adobe\ Premiere\ Pro\ 2026.app"
    alias figma="open /Applications/Figma.app"
    alias obsidian="open /Applications/Obsidian.app"
fi

# Claude Code
alias cc="claude"
alias ccc="claude --continue"

# Claude in specific project directories
# Per-project launchers (ccr, cch, ...) live in ~/.zshrc.local
ccd() { (cd ~/dotfiles-public && claude --allowedTools "Bash Edit Read Write Grep Glob" "$@"); }

# Claude with specific modes
alias ccplan="claude --permission-mode plan"
alias ccauto="claude --permission-mode auto"
alias ccfast="claude --model sonnet"
# Update Claude Code the way it was installed: Homebrew (Mac) or its own updater.
ccup() {
    if command -v brew >/dev/null 2>&1 && brew list claude-code >/dev/null 2>&1; then
        brew upgrade claude-code
    else
        claude update
    fi
}
alias cheat="open ~/dotfiles-public/docs/site/index.html"

# Aliases
alias c='clear'
alias h='history'
hg() { history | grep -i -- "$*"; }
alias brewup='brew upgrade'
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'
command -v colordiff >/dev/null 2>&1 && alias diff='colordiff'
alias path='tr ":" "\n" <<< "$PATH"'
alias wget='wget -c'
if command -v trash >/dev/null 2>&1; then
    alias rm='trash'
else
    alias rm='rm -I'
fi
alias nvim-kickstart='NVIM_APPNAME="nvim-kickstart" nvim'
alias lazy='NVIM_APPNAME="nvim-lazy" nvim'

# Information (use eza if available, fallback to ls)
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -la --icons --group-directories-first --git'
    alias la='eza -a --icons --group-directories-first'
    alias lt='eza -la --icons --sort=modified'
    alias ld='eza -D --icons'
    alias tree='eza --tree --icons --level=3'
else
    alias ll='ls -laG'
    alias la='ls -AG'
    alias ls='ls -GFh'
    alias lt='ls -ltG'
    alias ld='ls -d -G -- */(N)'
fi
alias lu='du -sh * | sort -h'
alias lc='find . -type f | wc -l'

# Folders
alias 1d='cd ..'
alias 2d='cd ..;cd ..'
alias 3d='cd ..;cd ..;cd ..'
alias 4d='cd ..;cd ..;cd ..;cd ..'
alias 5d='cd ..;cd ..;cd ..;cd ..;cd ..'
untar() { tar -zxvf "$1"; }
mktar() { tar -czvf "$1.tar.gz" "$@"; }
extract() { ~/dotfiles-public/scripts/extract.sh "$@"; }
mkproject() { ~/dotfiles-public/scripts/mkproject.sh "$@"; }
alias mkdir='mkdir -pv'
take() { mkdir -p "$1" && cd "$1"; }

# Git
alias gs='git status'
alias gb='git branch'
alias gl='git log --oneline'
alias gd='git diff'
alias gds='git diff --staged'
alias gca='git add -A && git commit'
alias gcm='git commit -m'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gp='git push'
alias gpl='git pull'
alias gpom='git push origin main'
alias gst='git stash'
alias gstp='git stash pop'
alias lg='lazygit'

# Navigation
alias dotfiles="cd $HOME/dotfiles-public"
alias projects="cd ~/Documents/projects/"
# Project-specific shortcuts (client repos, cloud drives) live in ~/.zshrc.local

# Clipboard
if [[ "$OSTYPE" == darwin* ]]; then
    alias copy='pbcopy'
    alias paste='pbpaste'
    alias copypath='pwd | pbcopy'
    alias copyfile='pbcopy <'
else
    alias copy='wl-copy'
    alias paste='wl-paste'
    alias copypath='pwd | wl-copy'
    alias copyfile='wl-copy <'
    alias open='xdg-open'
fi

# tmux sessionizer (also works outside tmux)
ts() { ~/.config/tmux/sessionizer.sh; }

# Custom scripts
alias dotfiles-sync='~/dotfiles-public/scripts/dotfiles-sync.sh'
[[ "$OSTYPE" == darwin* ]] && alias macos-defaults='~/dotfiles-public/scripts/macos-defaults.sh'
port() { lsof -i :"$1"; }
weather() { curl -s "wttr.in/${1:-}?format=3"; }

# Yazi: cd into the directory when you quit
y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# Vi mode
bindkey -v
export KEYTIMEOUT=1

# Up/Down arrow searches history matching current input
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
# Also bind for vi mode
bindkey -a 'k' history-beginning-search-backward
bindkey -a 'j' history-beginning-search-forward

# Fzf (use fd for speed + respect .gitignore, bat for preview)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza -la --icons --color=always {}'"

# Catppuccin Macchiato colors for fzf
export FZF_DEFAULT_OPTS=" \
  --color=bg+:#363a4f,bg:#24273a,spinner:#f4dbd6,hl:#ed8796 \
  --color=fg:#cad3f5,header:#ed8796,info:#c6a0f6,pointer:#f4dbd6 \
  --color=marker:#f4dbd6,fg+:#cad3f5,prompt:#c6a0f6,hl+:#ed8796 \
  --color=border:#6e738d \
  --border=rounded \
  --prompt='  ' \
  --pointer='▎' \
  --marker='✓ '"

command -v fzf >/dev/null 2>&1 && source <(fzf --zsh)

# Zoxide (smarter cd)
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# Starship
[[ -f "$HOME/.config/starship/starship.toml" ]] && export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# pnpm completions
if command -v pnpm >/dev/null 2>&1; then
    _pnpm_completion() {
        local IFS=$'\n'
        local cur="${COMP_WORDS[COMP_CWORD]}"
        local completions=$(pnpm completion zsh 2>/dev/null)
        COMPREPLY=($(compgen -W "$completions" -- "$cur"))
    }
    eval "$(pnpm completion zsh 2>/dev/null)" 2>/dev/null
fi

# ZSH plugins
for _zsh_plugin in zsh-autosuggestions/zsh-autosuggestions.zsh zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
    for _zsh_plugin_dir in /opt/homebrew/share /usr/share/zsh/plugins /usr/share; do
        if [[ -r "$_zsh_plugin_dir/$_zsh_plugin" ]]; then
            source "$_zsh_plugin_dir/$_zsh_plugin"
            break
        fi
    done
done
unset _zsh_plugin _zsh_plugin_dir

if [[ "$OSTYPE" == darwin* ]]; then
    export ANDROID_HOME="$HOME/Library/Android/sdk"
    [[ -x /usr/libexec/java_home ]] && export JAVA_HOME=$(/usr/libexec/java_home -v 17 2>/dev/null)
else
    export ANDROID_HOME="$HOME/Android/Sdk"
    # Omarchy manages runtimes (node, java, ...) with mise
    command -v mise >/dev/null 2>&1 && eval "$(mise activate zsh)"
fi
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

# Terminal greeting (only on first shell, not tmux panes)
if [[ -z "$TMUX" ]] && command -v fastfetch >/dev/null 2>&1; then
    # A random mascot each time (config/fastfetch/logos).
    _ff_logos=("$HOME"/.config/fastfetch/logos/*.txt(N))
    if ((${#_ff_logos})); then
        fastfetch --logo-type file --logo "${_ff_logos[RANDOM % ${#_ff_logos} + 1]}"
    else
        fastfetch
    fi
    unset _ff_logos
fi

# Machine-local overrides (gitignored). Use for tokens, host-specific paths.
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
