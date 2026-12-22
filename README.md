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

## Update checks

A daily workflow compares every package with its upstream release and lists
outdated ones in an issue. Versions are bumped by hand.

## Layout

- `Casks/`: GUI apps
- `Formula/`: command-line tools
