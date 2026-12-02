# Chess Trainer

Native macOS chess trainer app (SwiftUI, no Xcode needed — builds with Command Line Tools only). Play against an embedded Stockfish 19 engine at a selectable Elo (700–3190) and practice 84 openings/defences with a searchable picker.

Features: Elo selector, opening/defence search, move list (SAN), captured-pieces panel with material score, move preview dots, read-only review (back/forward), last-move highlight, check highlight on the king square, piece-move animations (incl. captures), board flips when playing Black, end-game banner, 9 UI languages with flag picker (🇬🇧🇮🇹🇪🇸🇫🇷🇵🇹🇷🇺🇨🇳🇸🇦🇮🇳), app icon.

## Build (macOS, CLT only)

```bash
./scripts/build_app.sh          # compiles, ad-hoc signs, verifies → build/ChessTrainer.app
./scripts/build_app.sh install  # also copies to /Applications
```

Requires: macOS with Command Line Tools (`xcode-select --install`). Stockfish 19 universal binary is downloaded automatically from the official release if missing.

## Run tests

```bash
SDK=$(xcrun --show-sdk-path)
swiftc -O -parse-as-library -sdk "$SDK" -framework Foundation src/Board.swift tests/check_test.swift -o /tmp/t && /tmp/t
```

## Prebuilt binary

A ready-to-run `ChessTrainer.app` (with embedded Stockfish) is available in Releases.

## License

MIT
