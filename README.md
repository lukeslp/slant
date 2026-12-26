# Slant

Draw one diagonal in every square, match the numbers, and close no loops.
This repository holds the Slant game source and its iPhone, iPad and
Android app.

| Path | What it is |
|---|---|
| `slant/` | The game: plain HTML, CSS and JavaScript, included here. [Play Slant online](https://lukesteuber.com/games/slant/) |
| `SOURCE.json` | The upstream game-riffs revision and file checksums, plus checksums for local edits |
| `tools/sync-from-game-riffs.sh` | Optional maintainer import tool. You can build and play without upstream access. |
| `app/` | The native app: a Capacitor shell around the game, for iOS and Android. Start with [app/README.md](app/README.md) |

The game is based on game-riffs `7ee07d5` (November 30, 2026), as recorded
in `SOURCE.json`. Its `files` map preserves upstream checksums; `localChanges`
records checksums for local title, comment and test-configuration edits. A new
sync replaces those edits with the upstream source.

Open `slant/index.html` through any local static server to play the web
version. The engine and region checks need only Node.js:

```bash
node slant/test-engine.cjs
node slant/test-regions.cjs
```

Browser tests are the other `test-*.cjs` files in `slant/`; their configuration
and the native app's build checks are in [app/README.md](app/README.md).
Browser tests require a separate Playwright installation, and the score test
also needs the game-riffs leaderboard service, which is not included here.

## Rights

The code is MIT licensed ([LICENSE](LICENSE)). IBM Plex Sans and IBM Plex Mono
are under the SIL Open Font License 1.1 (`slant/fonts/OFL.txt`,
`app/THIRD-PARTY-NOTICES.md`).
