# ~/.zprofile: login shells. Put mise shims on PATH so GUI apps, IDEs and
# non-interactive shells see the same tools; .zshrc upgrades to full activation.
eval "$("$HOME/.local/bin/mise" activate zsh --shims)"
