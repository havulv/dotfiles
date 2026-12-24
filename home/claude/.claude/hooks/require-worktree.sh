#!/bin/bash
# PreToolUse hook (Edit|Write|NotebookEdit): deny edits to files in a git
# repository's main checkout, so work happens in a linked worktree instead.
# Allowed: files outside any repo, linked worktrees, git-ignored files, and
# repos with no commits yet (git can't branch a worktree from nothing).
# Bypass for one session: CLAUDE_ALLOW_MAIN_CHECKOUT=1 claude
[ "${CLAUDE_ALLOW_MAIN_CHECKOUT:-}" = 1 ] && exit 0

PATH="$PATH:$HOME/.local/share/mise/shims:/usr/bin:/bin:/opt/homebrew/bin"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE

input=$(cat)
file=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$input") || {
  echo "require-worktree: could not parse hook input" >&2; exit 2; }
[ -n "$file" ] || exit 0
case $file in
  /*) ;;
  *) file="$(jq -r '.cwd // "."' <<<"$input")/$file" ;;
esac

# Follow symlinks: ~/.zshrc and friends really live in the dotfiles repo.
[ -e "$file" ] && file=$(realpath "$file")

# A new file's parent directories may not exist yet.
dir=$(dirname "$file")
while [ ! -d "$dir" ]; do dir=$(dirname "$dir"); done

top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || exit 0
[ -n "$top" ] || exit 0
git -C "$dir" check-ignore -q -- "$file" 2>/dev/null && exit 0

# A submodule is as isolated as the repository that contains it.
while super=$(git -C "$top" rev-parse --show-superproject-working-tree 2>/dev/null) && [ -n "$super" ]; do
  top=$super
done

git -C "$top" rev-parse -q --verify HEAD >/dev/null 2>&1 || exit 0
gitdir=$(git -C "$top" rev-parse --absolute-git-dir)
common=$(cd "$top" && cd "$(git rev-parse --git-common-dir)" && pwd -P)
[ "$gitdir" = "$common" ] || exit 0

jq -n --arg top "$top" --arg file "$file" '{hookSpecificOutput: {
  hookEventName: "PreToolUse",
  permissionDecision: "deny",
  permissionDecisionReason: "\($file) is in the main checkout of \($top). The user requires repository work to happen in a git worktree. Call EnterWorktree (or, for a repo other than the current one, run `git -C \($top) worktree add -b <branch> \($top)/.claude/worktrees/<name>` with a suitable base ref), then edit the file there. Do not work around this through Bash. If the main checkout itself must change, ask the user."
}}'
