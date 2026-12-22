#!/usr/bin/env bash
# Commit each outdated package's bump on a local branch update/<name>, made
# from main, and list the branches in $1. Publishes nothing and needs no write
# token. A package is rewritten by .github/updaters/<name>.py when there is
# one, and by `brew bump-formula-pr` or `brew bump-cask-pr` otherwise.
# Exits non-zero when a package could not be checked or bumped.
set -uo pipefail

list="${1:?}"
: >"$list"
tap="xn4n/tap"
cd "$(brew --repository "$tap")" || exit 1
base="$(git rev-parse HEAD)"

# livecheck exits non-zero when any one package cannot be checked; the others
# are still updated.
result="$(brew livecheck --tap "$tap" --json)" || true
jq -e 'type == "array"' <<<"$result" >/dev/null || exit 1
echo "$result"

status=0
while IFS=$'\t' read -r name reason; do
  [ -n "$name" ] || continue
  echo "::error::$name could not be checked: $reason"
  status=1
done < <(jq -r '.[] | select(.status == "error")
  | [(.cask // .formula), ((.messages // []) | join("; ") | gsub("[\n\t]"; " "))]
  | @tsv' <<<"$result")

while IFS=$'\t' read -r kind name latest; do
  [ -n "$name" ] || continue
  echo "== $name $latest"
  git checkout -q -B "update/$name" "$base"
  if [ -f ".github/updaters/$name.py" ]; then
    python3 ".github/updaters/$name.py"
  else
    brew "bump-$kind-pr" --write-only --version="$latest" "$tap/$name"
  fi
  if [ $? = 0 ] && ! git diff --quiet; then
    git commit -qam "Update $name to v$latest" && echo "update/$name" >>"$list"
  else
    echo "::error::$name was not bumped to $latest"
    git checkout -q -- .
    status=1
  fi
done < <(jq -r '.[] | select(.version.outdated == true)
  | [(if .cask then "cask" else "formula" end), (.cask // .formula), .version.latest]
  | @tsv' <<<"$result")

git checkout -q --detach "$base"
exit "$status"
