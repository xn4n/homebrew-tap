# homebrew-tap

A personal Homebrew tap.

## Usage

```bash
brew tap xn4n/tap
brew install xn4n/tap/<formula>          # command-line tools
brew install --cask xn4n/tap/<cask>      # GUI apps
```

If Homebrew asks for the tap to be trusted first:

```bash
brew trust xn4n/tap
```

## Packages

| Name | Kind | Systems |
|---|---|---|
| [`pi-roam`](Formula/pi-roam.rb) | formula | macOS (Apple Silicon, Intel), Linux (arm64, x86_64) |

```bash
brew install xn4n/tap/pi-roam
brew services start xn4n/tap/pi-roam   # run the server in the background
```

## Updates

A daily workflow bumps packages with a new upstream release, verifies them on
macOS and pushes them to `main`. A package that fails stays at its version and
is listed in an issue.

```bash
brew update && brew upgrade
```

## Layout

- `Casks/`: GUI apps
- `Formula/`: command-line tools
