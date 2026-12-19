# ~/.zshrc: interactive shells.

# --- mise: tools, env (~/.env secrets, PATH) and per-project config
eval "$("$HOME/.local/bin/mise" activate zsh)"

# --- history
HISTFILE="$XDG_STATE_HOME/zsh/history"
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"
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

# --- aliases
alias k=kubectl
alias ls='ls --color=auto'

# --- local, machine-specific overrides (not in the repo)
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
