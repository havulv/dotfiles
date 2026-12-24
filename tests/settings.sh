#!/usr/bin/env bash
# Checks home/claude/.claude/settings.json. Claude Code rewrites that file
# itself, and it is public and shared by every host.
# usage: settings.sh [settings.json]
set -euo pipefail

package="$(cd "$(dirname "$0")/.." && pwd)/home/claude"
settings="${1:-$package/.claude/settings.json}"
failures=0
fail() { echo "FAIL  $*"; failures=$((failures + 1)); }

jq -e 'type == "object"' "$settings" > /dev/null || { echo "FAIL  not a JSON object: $settings" >&2; exit 1; }

# The worktree hook must be registered for every file-editing tool.
for tool in Edit Write NotebookEdit; do
    jq -e --arg tool "$tool" '
        any(.hooks.PreToolUse[]?;
            (.matcher // "" | . == "" or . == "*" or (split("|") | index($tool) != null))
            and any(.hooks[]?; .type == "command" and (.command | contains("/.claude/hooks/require-worktree.sh"))))
    ' "$settings" > /dev/null || fail "require-worktree.sh is not a PreToolUse hook for $tool"
done
jq -e '.disableAllHooks != true' "$settings" > /dev/null || fail "disableAllHooks is on"

# Every hook script it names must be in this package and executable.
while IFS= read -r script; do
    [[ -x "$package/$script" ]] || fail "hook script missing or not executable: $script"
done < <(jq -r '.hooks // {} | .. | .command? // empty | strings | scan("\\.claude/hooks/[A-Za-z0-9._-]+")' "$settings" | sort -u)

# Secrets and machine-specific credentials don't belong in a public file.
while IFS= read -r key; do
    fail "key not allowed in the shared settings: $key"
done < <(jq -r 'keys[] | select(test("^env$|Helper$|^awsCredentialExport$|^(aws|gcp)AuthRefresh$"))' "$settings")

# Blanket permissions would apply on every host.
while IFS= read -r rule; do
    fail "permission rule too broad to share: $rule"
done < <(jq -r '.permissions.allow[]? | select(test("^(\\*|(Bash|Edit|Write|NotebookEdit|WebFetch)(\\((\\*+|:\\*)\\))?)$"))' "$settings")

[[ "$failures" -eq 0 ]] || { echo "$failures settings check(s) failed" >&2; exit 1; }
echo "ok    settings.json"
