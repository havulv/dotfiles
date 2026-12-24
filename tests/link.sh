#!/usr/bin/env bash
# Tests the dotfiles:link task against a throwaway home directory.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

export DOTFILES_DIR="$repo" DOTFILES_TARGET="$tmp/home" XDG_STATE_HOME="$tmp/state"
unset usage_dry_run usage_unlink usage_package
link() { "$repo/home/mise/.config/mise/tasks/dotfiles/link"; }
die() { echo "FAIL  $*" >&2; exit 1; }

# Two packages providing one path would silently replace each other's link.
duplicates="$(git -C "$repo" ls-files home linux | grep / | cut -d/ -f3- | sort | uniq -d)"
[[ -z "$duplicates" ]] || die "provided by more than one package: $duplicates"
echo "ok    no path is provided twice"

# Start with a real file in the way of a link.
mkdir -p "$DOTFILES_TARGET"
echo original > "$DOTFILES_TARGET/.zshrc"

link > "$tmp/first" || { cat "$tmp/first"; die "linking failed"; }
count="$(find "$DOTFILES_TARGET" -type l | wc -l | tr -d ' ')"
[[ "$count" -gt 0 ]] || die "nothing was linked"
broken="$(find "$DOTFILES_TARGET" -type l ! -exec test -e {} \; -print)"
[[ -z "$broken" ]] || die "broken links: $broken"
echo "ok    linked $count files, none broken"

backup="$(find "$XDG_STATE_HOME/dotfiles/backup" -name .zshrc)"
[[ -n "$backup" && "$(cat "$backup")" == original ]] || die "the existing .zshrc was not backed up"
[[ -L "$DOTFILES_TARGET/.zshrc" ]] || die "the existing .zshrc was not replaced by a link"
echo "ok    existing file backed up"

second="$(link)"
[[ "$second" == "Done: 0 change(s)." ]] || die "second run was not a no-op: $second"
echo "ok    second run changes nothing"

usage_unlink=true link > /dev/null
left="$(find "$DOTFILES_TARGET" -type l)"
[[ -z "$left" ]] || die "links left after unlink: $left"
echo "ok    unlink removes every link"
