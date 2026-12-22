#!/usr/bin/env bash
# Check the tap's style, then audit, install and test every package that
# differs from main. Casks are checked on macOS only.
set -euo pipefail

tap="xn4n/tap"
cd "$(brew --repository "$tap")"
brew style "$tap"

changed="$(git diff --name-only --diff-filter=d origin/main...HEAD -- Casks Formula)"
for file in $changed; do
  [[ "$file" == *.rb ]] || continue
  name="$(basename "$file" .rb)"
  case "$file" in
    Casks/*)
      [ "$(uname)" = Darwin ] || continue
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
