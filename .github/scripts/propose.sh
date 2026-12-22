#!/usr/bin/env bash
# Push the branches listed in $1, open their pull requests and start
# check.yml on them, which merges what passes. A branch that already proposes
# the same files is only checked again (a failed or never started run).
# Needs gh and git, with GH_TOKEN.
set -euo pipefail

list="${1:?}"
git_auth() { git -c credential.helper= -c 'credential.helper=!gh auth git-credential' "$@"; }

status=0
while read -r branch; do
  [ -n "$branch" ] || continue
  title="$(git log -1 --format=%s "$branch")"
  if ! git_auth fetch -q origin "$branch" 2>/dev/null ||
    ! git diff --quiet FETCH_HEAD "$branch" -- Casks Formula; then
    git_auth push -q --force origin "$branch:refs/heads/$branch"
  fi
  if [ -z "$(gh pr list --head "$branch" --base main --state open --json number --jq '.[].number')" ]; then
    gh pr create --head "$branch" --base main --title "$title" \
      --body "Automated version bump. Merged once every check passes." || {
      echo "::error::$branch: no pull request. Allow GitHub Actions to create pull requests in the repository settings."
      status=1
      continue
    }
  else
    gh pr edit "$branch" --title "$title" || true
  fi
  gh workflow run check.yml --ref "$branch"
done <"$list"
exit "$status"
