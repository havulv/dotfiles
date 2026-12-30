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
- After each merge, check that the next pull request has the right base and that the merged work is in the default branch. If the diff shows merged lines, merge the default branch in.
- Merge stacks with merge commits, not squashed: a squash makes the next pull request conflict with its own lines.
- Force-push only to rebase a pull request's own branch, with `--force-with-lease`. Never force-push the default branch.
- As soon as a pull request can be merged, mark it with `gh pr ready <number>`: checks passed, no conflicts, and everything it waits for is done. Until then, keep it a draft and say in the description what it waits for.
- Give these rules to every subagent that writes code or opens pull requests.

# Checks: prove it locally before pushing

- Before starting, find the command that proves the work: `mise tasks` lists a repository's checks. Run the narrowest one while iterating.
- Before pushing, run the full local checks: `mise run check:full` where it exists, otherwise `mise run check`. Never push with `--no-verify`.
- A green pull request may have had only the quick checks, so look at the default branch's run after a merge. If it's red, fix it forward.
- Never add sleeps to code or tests. Wait on an event, a channel, a joined task or a ready line, and use a paused clock for time-based logic. Timers are only for when time itself is the point, such as a timeout or a rate limit.

# Tools

- Install tools with `mise use -g <tool>@latest`. Use brew only if mise has no backend for the tool, and say so.
- Secrets come from fnox: `fnox exec -- <command>`. The user enters the values; never ask for them in the conversation or print them.
- If a result depends on Linux, test it in a local Lima VM (`vz`, never QEMU) instead of pushing to CI to find out. No need to ask first.
- Prefer pure Rust dependencies, native builds over containers, and containerd with nerdctl over Docker.

# Context: keep it small

- Send long output from builds, tests and logs to a file, then read only the failures or the lines needed.
- If the same fix has failed twice, stop patching. Say what was ruled out, then find the cause or try a different approach.
- When compacting, keep the goal, decisions and their reasons, worktree paths, branches, pull request numbers, and which checks passed or failed.

# Knowledge: grow it as a tree

This applies to documentation and to instruction files, in every repository.

- Split a file when it has outgrown itself, not before: a document near 500 lines, an instruction file near 200. These are signals, not limits. A long file about one thing, such as a procedure followed from top to bottom, can stay whole.
- Find the concepts in it and give each its own file, in a directory named after the parent: `README.md` becomes `docs/SECURITY.md`, which becomes `docs/security/API.md`. Split by what a reader looks for, never into `PART2` or `MISC`.
- The parent stays at its path as the index: a short introduction, what applies to all children, and a table that says when to read each. Every file can be reached from the README or `AGENTS.md`.
- Each fact has one place: move text and link to it, don't copy it. Before adding a file, look for the one that covers the subject. Merge children that stay tiny or are always read together.
- Split in a pull request of its own that only moves text. Search the whole repository for the old path and headings, also in scripts and configuration, and fix the links and `#anchors`.
- `AGENTS.md` grows into `.claude/rules/<topic>.md`, then `.claude/rules/<topic>/<concept>.md`. Link to each from `AGENTS.md`, because only Claude Code finds them by itself. Give each a `paths:` list in its frontmatter, so that it's only loaded with the files it's about. Splitting with `@` imports saves nothing: they're all loaded at the start.
- Skills can't be nested: a long `SKILL.md` gets files next to it, which it links to.

# Instruction files: keep them short

- Auto memory loads only in sessions started from the same project. A preference that applies everywhere belongs in this file, and a rule for one repository in that repository.
- In a repository, put shared rules in `AGENTS.md` and import it from `CLAUDE.md` with `@AGENTS.md`. Write down only what the code, README and `mise tasks` don't show, and no generated overviews.
- Keep each file well under 200 lines. Make a rule that must always hold a hook, and a multi-step procedure a skill.
