# homebrew-tap

A personal Homebrew tap for macOS.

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
| [`pi-roam`](Casks/pi-roam.rb) | cask | macOS 26.2 or later, Apple Silicon |

```bash
brew install --cask xn4n/tap/pi-roam
```

## Updates

A daily Linux workflow checks upstream releases and hashes official downloads
without waiting for a macOS runner. It opens a pull request for each update.
Native macOS checks run on GitHub Actions (Codemagic backup when no runner is
available); an update merges only after validation succeeds.

```bash
brew update && brew upgrade
```

## Layout

- `Casks/`: GUI apps
- `Formula/`: command-line tools
