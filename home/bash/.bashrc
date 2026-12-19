#!/usr/bin/env bash
# ~/.bashrc: kept minimal; zsh is the main shell. Used by scripts and remote shells.

[[ $- != *i* ]] && return

if [[ -x "$HOME/.local/bin/mise" ]]; then
    eval "$("$HOME/.local/bin/mise" activate bash)"
fi

if [[ "$(uname -s)" == "Linux" ]]; then
    # systemd user unit linux/systemd/.config/systemd/user/ssh-agent.service
    export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
fi

alias ls='ls --color=auto'
alias k=kubectl
PS1='[\u@\h \W]\$ '
