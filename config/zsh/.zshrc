# Set runtime file location
export HISTFILE="$HOME/.zsh_history"
export ZSH_COMPDUMP="$HOME/.zcompdump"
export ZSH_SESSION_DIR="$HOME/.zsh_sessions"

# History
SAVEHIST=1000
HISTSIZE=999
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

# Reload Kitty
alias kitty-reload='[[ -n "$KITTY_PID" ]] && sudo kill -SIGUSR1 "$KITTY_PID"'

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

# --- Azure CLI completion (Homebrew completion via zsh) ---
if command -v az >/dev/null 2>&1; then
  autoload -U +X bashcompinit && bashcompinit
  AZ_COMPLETION="$(brew --prefix)/etc/bash_completion.d/az"
  [[ -r "$AZ_COMPLETION" ]] && source "$AZ_COMPLETION"
fi

# --- Docker CLI completions ---
if [[ -d "$HOME/.docker/completions" ]]; then
  fpath=($HOME/.docker/completions $fpath)
fi

# --- NVM ---
export NVM_DIR="$HOME/.nvm"
[ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ] && \. "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
[ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ] && \. "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"

# --- Google Cloud SDK ---
if [ -f "$HOME/Downloads/google-cloud-sdk/path.zsh.inc" ]; then
  . "$HOME/Downloads/google-cloud-sdk/path.zsh.inc"
fi
if [ -f "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc" ]; then
  . "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc"
fi

# PATH
export PATH="/opt/homebrew/sbin:$PATH"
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
alias mrdp="open /Applications/Microsoft\ Remote\ Desktop.app"
alias notion="open /Applications/Notion.app"
alias burp="open /Applications/Burp\ Suite\ Community\ Edition.app"
alias postman="open /Applications/Postman.app"
alias fusion="open /Applications/VMware\ Fusion.app"
alias vnc="open /Applications/VNC\ Viewer.app"
alias zoom="open /Applications/zoom.us.app"
alias py="python3"
alias cu="cursor ."

# Claude Code
alias cc="claude"
alias ccc="claude --continue"

# Claude in specific project directories
ccr()  { (cd ~/Documents/Roasberry && claude "$@") }
ccrf() { (cd ~/Documents/Roasberry/frontend && claude --allowedTools "Bash Edit Read Write Grep Glob" "$@") }
ccrb() { (cd ~/Documents/Roasberry/Roasberry-Services && claude --allowedTools "Bash Edit Read Write Grep Glob" "$@") }
cch()  { (cd ~/Documents/Roasberry/halo && claude "$@") }
ccqc() { (cd ~/Documents/projects/quickchina && claude "$@") }
ccd()  { (cd ~/dotfiles-public && claude --allowedTools "Bash Edit Read Write Grep Glob" "$@") }

# Claude with specific modes
alias ccplan="claude --permission-mode plan"
alias ccauto="claude --permission-mode auto"
alias ccfast="claude --model sonnet"
alias ccup="brew upgrade claude-code"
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
alias rm='rm -I'
alias nvim-kickstart='NVIM_APPNAME="nvim-kickstart" nvim'
alias lazy='NVIM_APPNAME="nvim-lazy" nvim'

# Information
alias ll='ls -laG'
alias la='ls -AG'
alias ls='ls -GFh'
alias lu='du -sh * | sort -h'
alias lt='ls -ltG'
alias lc='find . -type f | wc -l'
alias ld='ls -d -G -- */(N)'

# Folders
alias 1d='cd ..'
alias 2d='cd ..;cd ..'
alias 3d='cd ..;cd ..;cd ..'
alias 4d='cd ..;cd ..;cd ..;cd ..'
alias 5d='cd ..;cd ..;cd ..;cd ..;cd ..'
untar() { tar -zxvf "$1"; }
mktar() { tar -czvf "$1.tar.gz" "$@"; }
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
alias onedrive="cd $HOME/Library/CloudStorage/OneDrive-Personal"
alias dotfiles="cd $HOME/dotfiles"
alias github="cd $HOME/Library/CloudStorage/OneDrive-Personal/GitHub/"

# Projects
alias rb="cd ~/Documents/Roasberry/"
alias rfe="cd ~/Documents/Roasberry/frontend"
alias rbe="cd ~/Documents/Roasberry/Roasberry-Services"
alias halo="cd ~/Documents/Roasberry/halo"
alias projects="cd ~/Documents/projects/"
alias qc="cd ~/Documents/projects/quickchina"

# Clipboard
alias copy='pbcopy'
alias paste='pbpaste'
alias copypath='pwd | pbcopy'
alias copyfile='pbcopy <'

# tmux sessionizer (also works outside tmux)
ts() { ~/.config/tmux/sessionizer.sh; }

# Vi mode
bindkey -v
export KEYTIMEOUT=1

# Fzf (use fd for speed + respect .gitignore, bat for preview)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'ls -la {}'"
command -v fzf >/dev/null 2>&1 && source <(fzf --zsh)

# Zoxide (smarter cd)
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# Starship
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# ZSH plugins
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
