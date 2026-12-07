# Lazy Node runtime selection. This module can be sourced without other dotfiles.
[[ "${_DOTFILES_RUNTIME_INITIALIZED:-0}" = 1 ]] && return 0
_DOTFILES_RUNTIME_INITIALIZED=1
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

_dotfiles_nvm_load() {
    [[ "${_DOTFILES_NVM_LOADED:-0}" = 1 ]] && return 0
    local candidate
    for candidate in "$NVM_DIR/nvm.sh" "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/nvm/nvm.sh" /usr/share/nvm/nvm.sh; do
        [[ -s "$candidate" ]] || continue
        unfunction nvm node npm npx 2>/dev/null
        source "$candidate" --no-use || return 1
        if (( $+functions[nvm] )); then
            _DOTFILES_NVM_LOADED=1
            return 0
        fi
    done
    print -u2 -- 'NVM is not installed. Install NVM or set NVM_DIR to its data directory.'
    return 1
}

nvm() {
    _dotfiles_nvm_load || return 1
    nvm "$@"
}
_dotfiles_node_default() {
    if _dotfiles_nvm_load 2>/dev/null; then
        # No nvm-managed default (e.g. Arch's system nodejs): use PATH node.
        [[ "$(nvm version default 2>/dev/null)" == N/A ]] && return 0
        nvm use --silent default || {
            print -u2 -- "Could not select default Node. Configure it with 'nvm alias default <version>'."
            return 1
        }
    fi
}
node() {
    _dotfiles_node_default || return 1
    command node "$@"
}
npm() {
    _dotfiles_node_default || return 1
    command npm "$@"
}
npx() {
    _dotfiles_node_default || return 1
    command npx "$@"
}

_dotfiles_runtime_chpwd() {
    local directory="$PWD" runtime_file='' contents=''
    while true; do
        if [[ -f "$directory/.nvmrc" ]]; then
            runtime_file="$directory/.nvmrc"
            contents=$(<"$runtime_file")
            break
        fi
        [[ "$directory" = / ]] && break
        directory="${directory:h}"
    done

    if [[ -n "$runtime_file" ]]; then
        if [[ "$runtime_file" = "${_DOTFILES_ACTIVE_NVMRC:-}" && "$contents" = "${_DOTFILES_NVMRC_CONTENTS:-}" ]]; then
            return 0
        fi
        # No NVM (e.g. Omarchy, where mise reads .nvmrc itself): nothing to do.
        _dotfiles_nvm_load 2>/dev/null || return 0
        if nvm use --silent; then
            _DOTFILES_ACTIVE_NVMRC="$runtime_file"
            _DOTFILES_NVMRC_CONTENTS="$contents"
        else
            print -u2 -- "Node version unavailable for $runtime_file. Run 'nvm install' in that project."
            return 1
        fi
    elif [[ -n "${_DOTFILES_ACTIVE_NVMRC:-}" ]]; then
        if nvm use --silent default 2>/dev/null; then
            unset _DOTFILES_ACTIVE_NVMRC _DOTFILES_NVMRC_CONTENTS
        elif [[ "$(nvm version default 2>/dev/null)" == N/A ]]; then
            # No nvm-managed default (e.g. Arch's system nodejs): drop back to PATH node.
            nvm deactivate >/dev/null 2>&1
            unset _DOTFILES_ACTIVE_NVMRC _DOTFILES_NVMRC_CONTENTS
        else
            print -u2 -- "Could not restore the default Node version. Configure it with 'nvm alias default <version>'."
            return 1
        fi
    fi
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _dotfiles_runtime_chpwd
_dotfiles_runtime_chpwd || true
