#!/usr/bin/env bash
# Bump every outdated package of the tap, verify it, and commit it locally.
# A package is rewritten by .github/updaters/<name>.py when there is one, and
# by `brew bump-formula-pr` or `brew bump-cask-pr` otherwise. A package that
# fails to update or verify is restored and makes the script exit non-zero.
set -uo pipefail

tap="xn4n/tap"
cd "$(brew --repository "$tap")" || exit 1

# livecheck exits non-zero when any one package cannot be checked; the others
# are still updated, and the report step names the failures.
result="$(brew livecheck --tap "$tap" --json)" || true
jq -e 'type == "array"' <<<"$result" >/dev/null || exit 1
echo "$result"

bump() { # kind name version
  if [ -f ".github/updaters/$2.py" ]; then
    python3 ".github/updaters/$2.py"
  else
    brew "bump-$1-pr" --write-only --version="$3" "$tap/$2"
  fi
}

verify() { # kind name
  brew style "$tap" &&
    brew audit --strict --online "--$1" "$tap/$2" &&
    brew install "--$1" "$tap/$2" &&
    { [ "$1" = cask ] || brew test "$tap/$2"; }
}

status=0
while IFS=$'\t' read -r kind name latest; do
  [ -n "$name" ] || continue
  echo "== $name $latest"
  if bump "$kind" "$name" "$latest" && verify "$kind" "$name"; then
    git commit -qam "Update $name to v$latest" || status=1
  else
    echo "::error::$name was not updated to $latest"
    git checkout -q -- Casks Formula
    status=1
  fi
done < <(jq -r '.[] | select(.version.outdated == true)
  | [(if .cask then "cask" else "formula" end), (.cask // .formula), .version.latest]
  | @tsv' <<<"$result")

exit "$status"
