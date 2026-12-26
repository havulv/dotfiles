# Git repositories: always work in a worktree

- Before changing anything in a git repository, move into a worktree: EnterWorktree for the current repo, or `git worktree add` under `<repo>/.claude/worktrees/` for another one. This is a standing instruction to use worktrees; don't wait to be asked.
- Never modify the main checkout, whatever branch it is on. That includes Bash: no `sed -i`, redirects, formatters, code generators, or `git commit`, `switch`, `checkout`, `reset`, `stash`, `clean` there. Reading is fine.
- Worktrees start from the remote default branch by default. If the task builds on an unmerged or unpushed branch, base the worktree on that branch. If it depends on uncommitted changes in the main checkout, ask first.
- `~/.claude/hooks/require-worktree.sh` denies Edit/Write in main checkouts. Don't work around it. If the main checkout itself must change, ask.
- Dotfiles such as `~/.zshrc` are symlinks into `~/havulv/dotfiles`, so this applies to them too. Changes go live only once the main checkout has them; say so when reporting.

# Pull requests: small and stacked

- Split work into pull requests that are as small as functionally and reasonably possible. Each is a slice of functionality that works, has its tests and is easy to review, and that CI gets through quickly. Plan the slices before writing code.
- If one depends on another, stack them: branch from the one below and use that branch as the base. Independent work targets the default branch. Say in each description where it is in the stack and what has to be merged first.
- Stacks merge from the bottom up. That's only safe if the repository deletes merged branches, because GitHub then points the next pull request at the default branch. Otherwise it's merged into a dead branch and the work is lost. Check `gh repo view --json deleteBranchOnMerge` before stacking. If it's off, ask before changing it.
- After each merge, check that the next pull request has the right base and that the merged work is in the default branch. If the diff shows merged lines, merge the default branch in. Never force-push.
- Give these rules to every subagent that writes code or opens pull requests.
