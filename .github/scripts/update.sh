#!/usr/bin/env bash
# Commit each outdated package on update/<name>, and list the branches in $1.
# Portable updaters read release metadata and hash official downloads.
# Native installation and auditing remain in Check.
set -euo pipefail

list="$(realpath -m "${1:?}")"
: >"$list"
cd "$(git rev-parse --show-toplevel)"
base="$(git rev-parse HEAD)"
status=0
while IFS= read -r -d '' file; do
  [[ "$file" == *.rb ]] || continue
  name="$(basename "$file" .rb)"
  updater=".github/updaters/$name.py"
  if [[ ! -f "$updater" ]]; then
    echo "::error::$name: missing portable updater"
    status=1
    continue
  fi
  git checkout -q -B "update/$name" "$base"
  if ! latest="$(python3 "$updater")"; then
    echo "::error::$name: updater failed"
    git checkout -q -- "$file"
    status=1
    continue
  fi
  if [[ -z "$latest" ]] && git diff --quiet; then
    echo "== $name up to date"
    continue
  fi
  if [[ ! "$latest" =~ ^[[:alnum:].,_+-]+$ ]] ||
     git diff --quiet -- "$file" ||
     [[ "$(git diff --name-only)" != "$file" ]]; then
    echo "::error::$name: invalid updater result"
    git checkout -q -- .
    status=1
    continue
  fi
  git add -- "$file"
  git commit -qm "Update $name to v$latest"
  echo "update/$name" >>"$list"
done < <(git ls-files -z Casks Formula)
git checkout -q --detach "$base"
exit "$status"
