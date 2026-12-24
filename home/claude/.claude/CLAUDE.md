# Git repositories: always work in a worktree

- Before changing anything in a git repository, move into a worktree: EnterWorktree for the current repo, or `git worktree add` under `<repo>/.claude/worktrees/` for another one. This is a standing instruction to use worktrees; don't wait to be asked.
- Never modify the main checkout, whatever branch it is on. That includes Bash: no `sed -i`, redirects, formatters, code generators, or `git commit`, `switch`, `checkout`, `reset`, `stash`, `clean` there. Reading is fine.
- Worktrees start from the remote default branch by default. If the task builds on an unmerged or unpushed branch, base the worktree on that branch. If it depends on uncommitted changes in the main checkout, ask first.
- `~/.claude/hooks/require-worktree.sh` denies Edit/Write in main checkouts. Don't work around it. If the main checkout itself must change, ask.
- Dotfiles such as `~/.zshrc` are symlinks into `~/havulv/dotfiles`, so this applies to them too. Changes go live only once the main checkout has them; say so when reporting.
