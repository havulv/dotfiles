#!/usr/bin/env bash
# Parses the zsh startup files and every tracked TOML and JSON file.
set -euo pipefail
cd "$(dirname "$0")/.."

failures=0
check() {
    local file="$1"; shift
    if "$@" "$file"; then echo "ok    $file"; else echo "FAIL  $file"; failures=$((failures + 1)); fi
}

for file in home/zsh/.z*; do check "$file" zsh -n; done
while IFS= read -r file; do check "$file" jq empty; done < <(git ls-files '*.json')
while IFS= read -r file; do
    check "$file" python3 -c 'import sys, tomllib; tomllib.load(open(sys.argv[1], "rb"))'
done < <(git ls-files '*.toml')

[[ "$failures" -eq 0 ]] || { echo "$failures file(s) failed to parse" >&2; exit 1; }
