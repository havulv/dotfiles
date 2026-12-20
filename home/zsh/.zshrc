# ~/.zshrc: interactive shells.

# --- mise: tools, env (~/.env secrets, PATH) and per-project config
eval "$("$HOME/.local/bin/mise" activate zsh)"

# --- fnox: secrets from the macOS Keychain (~/.config/fnox/config.toml, plus any project fnox.toml)
eval "$(fnox activate zsh)"

# --- state dirs (less won't create its own)
mkdir -p "$XDG_STATE_HOME/zsh" "$XDG_STATE_HOME/less"

# --- history
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space extended_history

# --- completion
autoload -Uz compinit && compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# --- prompt: user@host dir (git branch) %
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats ' (%b)'
setopt prompt_subst
PROMPT='%n@%m %1~${vcs_info_msg_0_} %# '

# --- keys: emacs-style line editing, fzf history/file search
bindkey -e
command -v fzf >/dev/null && source <(fzf --zsh)

# --- linux: talk to the systemd user ssh-agent (linux/systemd/.../ssh-agent.service).
# macOS provides SSH_AUTH_SOCK through launchd, so leave it alone there.
[[ "$(uname -s)" == "Linux" ]] && export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"

# --- aliases
alias k=kubectl
alias ls='ls --color=auto'

# --- local, machine-specific overrides (not in the repo)
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
