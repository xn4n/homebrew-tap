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

A daily workflow opens a pull request for each package with a new upstream
release. It is merged once the check passes on macOS (GitHub Actions, with Codemagic as
backup when no runner is available within 10 minutes); otherwise it
stays open.

```bash
brew update && brew upgrade
```

## Layout

- `Casks/`: GUI apps
- `Formula/`: command-line tools
