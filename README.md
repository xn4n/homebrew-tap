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

## Paket

| Nama | Jenis | Sistem |
|---|---|---|
| [`pi-roam`](Formula/pi-roam.rb) | formula | macOS (Apple Silicon, Intel), Linux (arm64, x86_64) |

```bash
brew install xn4n/tap/pi-roam
brew services start xn4n/tap/pi-roam   # jalankan server di background
```

## Struktur

- `Casks/` untuk aplikasi GUI
- `Formula/` untuk tool CLI
