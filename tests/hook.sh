#!/usr/bin/env bash
# Tests for home/claude/.claude/hooks/require-worktree.sh, using throwaway
# repos. HOOK=<path> tests another copy of the hook.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
hook="${HOOK:-$repo/home/claude/.claude/hooks/require-worktree.sh}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Ignore the caller's git setup (signing, global ignores, hook environment).
unset CLAUDE_ALLOW_MAIN_CHECKOUT GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
export GIT_CONFIG_GLOBAL="$tmp/gitconfig" GIT_CONFIG_NOSYSTEM=1
cat > "$GIT_CONFIG_GLOBAL" <<'CONFIG'
[user]
    name = test
    email = test@example.invalid
[init]
    defaultBranch = main
[protocol "file"]
    allow = always
CONFIG

failures=0

# check <allow|deny|error> <description> <file> [tool input key]
check() {
    local want="$1" desc="$2" file="$3" key="${4:-file_path}" input out rc=0
    input="$(jq -n --arg k "$key" --arg f "$file" --arg cwd "$tmp/main repo" \
        '{cwd: $cwd, tool_input: {($k): $f}}')"
    # Not a pipe: with the bypass set, the hook exits without reading stdin.
    out="$("$hook" <<< "$input")" || rc=$?
    report "$want" "$desc" "$rc" "$out"
}

report() {
    local want="$1" desc="$2" rc="$3" out="$4" got
    if [[ "$rc" -eq 2 ]]; then
        got=error
    elif [[ "$rc" -ne 0 ]]; then
        got="unexpected exit $rc"
    elif [[ -z "$out" ]]; then
        got=allow
    else
        got="$(jq -r '.hookSpecificOutput.permissionDecision' <<< "$out")" || got="invalid JSON"
    fi
    if [[ "$got" == "$want" ]]; then
        echo "ok    $want: $desc"
    else
        echo "FAIL  want $want, got $got: $desc"
        failures=$((failures + 1))
    fi
}

# A submodule source, then a repo (with a space in its path) that has a linked
# worktree; both checkouts have the submodule.
git init -q "$tmp/sub"
echo s > "$tmp/sub/s"
git -C "$tmp/sub" add . && git -C "$tmp/sub" commit -qm init

main="$tmp/main repo"
git init -q "$main"
echo '*.local' > "$main/.gitignore"
echo a > "$main/a"
git -C "$main" submodule --quiet add "$tmp/sub" sub
git -C "$main" add . && git -C "$main" commit -qm init
wt="$main/.claude/worktrees/wt"
git -C "$main" worktree add -q -b wt "$wt"
git -C "$wt" submodule --quiet update --init

git init -q "$tmp/empty"
mkdir "$tmp/plain"
ln -s "$main/a" "$tmp/plain/link"

check deny "tracked file in the main checkout" "$main/a"
check deny "new file in a new directory in the main checkout" "$main/new/deep/x"
check deny "symlink into a main checkout" "$tmp/plain/link"
check deny "relative path, resolved against cwd" "a"
check deny "notebook in the main checkout" "$main/n.ipynb" notebook_path
check deny "submodule of the main checkout" "$main/sub/s"

check allow "existing file in a linked worktree" "$wt/a"
check allow "new file in a linked worktree" "$wt/new/x"
check allow "submodule of a linked worktree" "$wt/sub/s"
check allow "git-ignored file" "$main/x.local"
check allow "file outside any repo" "$tmp/plain/x"
check allow "repo with no commits" "$tmp/empty/x"
CLAUDE_ALLOW_MAIN_CHECKOUT=1 check allow "bypass variable" "$main/a"

rc=0
out="$("$hook" <<< 'not json' 2> /dev/null)" || rc=$?
report error "unparseable input blocks" "$rc" "$out"

[[ "$failures" -eq 0 ]] || { echo "$failures hook test(s) failed" >&2; exit 1; }
