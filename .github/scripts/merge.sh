#!/usr/bin/env bash
# Merge the pull request of update/<name> ($BRANCH) that a check has just
# passed at $SHA, by a non-forced fast-forward of main to that exact commit.
# When main has moved on, rebase the branch and check it again instead.
# Only a pull request that the update workflow opened from this repository is
# merged. Needs gh and git, with GH_TOKEN and GITHUB_REPOSITORY.
set -euo pipefail
: "${BRANCH:?}" "${SHA:?}"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git_auth() { git -c credential.helper= -c 'credential.helper=!gh auth git-credential' "$@"; }

case "$BRANCH" in update/*) ;; *) echo "$BRANCH is not an update branch"; exit 0 ;; esac
head="$(gh api "repos/$GITHUB_REPOSITORY/pulls?head=${GITHUB_REPOSITORY%/*}:$BRANCH&base=main&state=open" --jq \
  'map(select(.head.repo.full_name == env.GITHUB_REPOSITORY and .user.login == "github-actions[bot]"))[0].head.sha // empty')"
if [ "$head" != "$SHA" ]; then
  echo "No open pull request of $BRANCH at $SHA"
  exit 0
fi

git_auth fetch -q origin +refs/heads/main:refs/remotes/origin/main
if [ "$(git rev-list --count "$SHA..origin/main")" = 0 ]; then
  # GitHub marks a pull request whose head is reachable from main as merged.
  git_auth push -q origin "$SHA:refs/heads/main"
  sleep 10
  git_auth push -q --force-with-lease="refs/heads/$BRANCH:$SHA" origin ":refs/heads/$BRANCH" ||
    echo "::warning::$BRANCH moved or was already deleted"
  exit 0
fi

git checkout -q --detach "$SHA"
git rebase -q origin/main
git_auth push -q --force-with-lease="refs/heads/$BRANCH:$SHA" origin "HEAD:refs/heads/$BRANCH"
gh workflow run check.yml --ref "$BRANCH"
