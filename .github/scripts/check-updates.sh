#!/usr/bin/env bash
# Report every package of the tap that has a newer upstream release, in one
# GitHub issue: opened or edited while something is outdated, closed once
# nothing is. Exits non-zero when a package could not be checked.
set -euo pipefail

tap="xn4n/tap"
title="Outdated packages"

# livecheck exits non-zero when any one package cannot be checked.
result="$(brew livecheck --tap "$tap" --json)" || true
jq -e 'type == "array"' <<<"$result" >/dev/null
echo "$result"

rows="$(jq -r '.[] | select(.version.outdated == true)
  | "| `\(.formula // .cask)` | \(.version.current) | \(.version.latest) |"' <<<"$result")"
errors="$(jq -r '.[] | select(.status == "error")
  | "\(.formula // .cask): \((.messages // []) | join("; "))"' <<<"$result")"

issue="$(gh issue list --state open --search "in:title \"$title\"" \
  --json number,title --jq "map(select(.title == \"$title\"))[0].number // empty")"

if [ -n "$rows" ]; then
  body="$(printf '| Package | Tap | Upstream |\n|---|---|---|\n%s\n' "$rows")"
  if [ -n "$issue" ]; then
    gh issue edit "$issue" --body "$body"
  else
    gh issue create --title "$title" --body "$body"
  fi
elif [ -n "$issue" ] && [ -z "$errors" ]; then
  gh issue close "$issue" --comment "All packages are up to date."
fi

if [ -n "$errors" ]; then
  printf 'Could not check:\n%s\n' "$errors" >&2
  exit 1
fi
