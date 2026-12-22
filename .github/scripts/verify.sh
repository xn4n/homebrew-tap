#!/usr/bin/env bash
# Check the tap's style, then audit, install and test every package that
# differs from main; all of them when the CI configuration differs.
set -euo pipefail

tap="xn4n/tap"
cd "$(brew --repository "$tap")"
brew style "$tap"

changed="$(git diff --name-only --diff-filter=d origin/main...HEAD -- Casks Formula)"
if ! git diff --quiet origin/main...HEAD -- codemagic.yaml .github/scripts/verify.sh; then
  changed="$(git ls-files Casks Formula)"
fi
for file in $changed; do
  [[ "$file" == *.rb ]] || continue
  name="$(basename "$file" .rb)"
  case "$file" in
    Casks/*)
      brew audit --strict --online --cask "$tap/$name"
      brew install --cask "$tap/$name"
      ;;
    Formula/*)
      brew audit --strict --online --formula "$tap/$name"
      brew install --formula "$tap/$name"
      brew test "$tap/$name"
      ;;
  esac
done
