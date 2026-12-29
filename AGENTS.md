# AGENTS.md

Guidance for coding agents working in this repo. Keep `README.md` in sync
with behavior. Remote: `xn4n/homebrew-tap`.

This tap packages macOS software only. Native installation and audit checks
run on macOS; portable update discovery and hashing run on Linux.

## Layout

- `Casks/<token>.rb`: GUI apps and other prebuilt macOS bundles or installers.
- `Formula/<name>.rb`: command-line tools and services.
- `README.md`: general information for people who install from the tap, and a
  table of its packages (name, kind, systems), in alphabetical order.
- `AGENTS.md`, `CLAUDE.md`: agent guidance; `CLAUDE.md` only imports
  `AGENTS.md`.

- `.github/workflows/update.yml`: daily; opens a pull request
  `update/<name>` per outdated package and starts `check.yml` on it. Every
  package must have a portable updater.
- `.github/workflows/check.yml`: checks changed packages on macOS; merges
  an update's pull request once it passes.
- `codemagic.yaml`: backup for the same check on a Codemagic Mac, started by
  the `codemagic` label that `check.yml` adds when no GitHub runner took it.
  Its monthly minutes are limited. It can also be
  started by hand: add the label to a pull request, or Start new build in
  Codemagic.
- `.github/workflows/codemagic-merge.yml`: merges an update's pull request
  once the Codemagic check passes.
- `.github/scripts/`: `update.sh` bumps, `propose.sh` opens the pull
  requests, `verify.sh` checks, `merge.sh` merges.
- `.github/updaters/<name>.py`: reads official release metadata and updates
  only the package file, printing the new version or nothing when unchanged.
  Verify upstream checksums where published.
- `.github/tests/`: tests for portable updaters, run on Linux.

A new kind of file or folder is added to this list.

## Adding a package

1. Check that homebrew-core and homebrew-cask do not already provide it
   (`brew search <name>`). A duplicate needs a stated reason.
2. Download only from upstream's official release pages. Never re-host an
   application file, and never package cracked or pirated software.
3. Pin the version (from the URL or `version`) and `sha256`; no `:latest` or `:no_check`. Where upstream
   publishes checksums, check the download against them.
4. Use upstream's native macOS binaries for each declared CPU
   architecture. Where there is no native release, declare that architecture
   unsupported instead of substituting an emulated one.
5. Prefer upstream's prebuilt release. Build from source only where upstream
   publishes no usable binary.
6. Add a `livecheck` block and a portable updater so new releases can be found
   without a macOS runner; add tests for the updater.
7. Casks: give `desc`, `homepage`, a `zap` stanza for leftover files, and
   `auto_updates true` where the app updates itself. Formulae: give `desc`,
   `homepage`, `license` and a `test` block that runs the program.
8. Add the row to the package table in `README.md`.

## Updates

The Linux Update workflow bumps versions through pull requests; native macOS
checks must pass before package updates merge. By hand: change the URLs and `sha256`, then run
the checks below.

An app's own updater and telemetry stay as upstream ships them. A cask for a
self-updating app declares `auto_updates true`.

Actions in workflows are pinned by commit SHA, with the tag in a comment.

## Writing docs

Write docs and comments in English, in a neutral documentation style: say what a package
does, without "you" or "your". Steps may be imperatives. Quoted program
output stays as the program prints it.

## Checking changes

Run with the tap added (`brew tap xn4n/tap`):

```sh
brew style xn4n/tap
brew audit --strict --online --cask xn4n/tap/<token>   # or --formula
brew livecheck xn4n/tap/<name>
brew install --cask xn4n/tap/<token>                   # or without --cask
brew test xn4n/tap/<name>                              # formulae only
brew uninstall --cask xn4n/tap/<token>
```

Do not report a check as passed if it was not run.

## Commits

Short imperative subject lines with no prefix. A version bump reads
`Update <name> to vX.Y.Z`. Commits with an agent's contribution carry its
`Co-Authored-By` trailer.

This repo is public. Commits and files must not carry private data:

- No links to private sessions or chats (such as an agent's session trailer),
  including in pull request descriptions, comments and reviews.
- Author and committer emails are noreply addresses only.
- No hostnames, usernames, IPs, local paths or other details of anyone's
  machines; use `alice`, `example.com` and the like in examples.
