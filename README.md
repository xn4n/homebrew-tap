# homebrew-tap

Homebrew tap pribadi.

## Cara pakai

```bash
brew tap xn4n/tap
brew install xn4n/tap/<nama-formula>          # tool CLI
brew install --cask xn4n/tap/<nama-cask>      # aplikasi GUI
```

Jika Homebrew meminta tap ini dipercaya dulu:

```bash
brew trust xn4n/tap
```

## Struktur

- `Casks/` untuk aplikasi GUI
- `Formula/` untuk tool CLI
