# Slant (iOS + Android)

Native Capacitor shell for **Slant**, the diagonal-line logic puzzle at
<https://lukesteuber.com/games/slant/>. The game is the plain HTML/CSS/JS in
`../slant/` (synced from `slant/` in lukeslp/game-riffs); this folder wraps it
for iPhone, iPad and Android as a sealed offline payload. It is Notan's shell
(`app/` in lukeslp/notan, itself modeled on Hexsweeper's) folder for folder,
plus the iPhone Duo fold bridge and a share-sheet path for the Download button.

The app opens straight onto the board, exactly like the web game: the four
one-idea opening boards on a first launch, otherwise wherever the saved game
left off. Settings and How to play are the game's own sheets.

## App configuration

| Setting | Value | Notes |
|---|---|---|
| iOS bundle id and Android application id | **`com.oneimpossiblethingatatime.slant`** (one id for both). Confirmed 2026-11-14 | Slant has no domain of its own; this follows Minimal Primitives' `com.oneimpossiblethingatatime.minimalprimitives`. **Permanent after the first upload to either store.** To change it: `capacitor.config.js`, `android/app/build.gradle` (`namespace`, `applicationId`, plus the Java package folder), `res/values/strings.xml`, and `PRODUCT_BUNDLE_IDENTIFIER` in the Xcode project |
| App Store name | `Slant: Line Puzzle` (fallback `Slant Logic Puzzle`) | "Slant" alone is almost certainly taken (Simon Tatham's collection and several Gokigen Naname apps; "Aurora Slant: Diagonal Logic" uses "Diagonal Logic"). The home-screen name stays `Slant` (`CFBundleDisplayName`) |
| Google Play title | `Slant: Line Puzzle` | Play titles need not be unique; the suffix helps search |
| Android backup | Off | As Notan and Hexsweeper |
| Version | iOS 1.0.4 (7); Android 1.0.3 (5) | Values in the Xcode project and `android/app/build.gradle`; package.json is 1.0.2. These do not establish store availability |
| Game commit | game-riffs `7ee07d5` | Upstream base in `../SOURCE.json`, with local edits recorded separately. The exporter makes the seven changes below |

## The names

| Thing | Value |
|---|---|
| Product / display name | **Slant** |
| Repository | `lukeslp/slant`, this folder (`app/`) |
| Game source | `../slant/`, synced from game-riffs `slant/` by `../tools/sync-from-game-riffs.sh` |
| iOS bundle id / Android application id | `com.oneimpossiblethingatatime.slant` (confirmed 2026-11-14) |
| iOS signing | Automatic signing in Xcode |
| Android signing | `SLANT_ANDROID_*` environment variables; see [docs/RELEASE.md](docs/RELEASE.md) |
| Store records | Existing App Store and Google Play records; see the dated release history in [docs/RELEASE.md](docs/RELEASE.md). Check the consoles for current status |

## Layout

| Path | Role |
|---|---|
| `www/` | The game. Generated and ignored: **do not hand-edit** |
| `WWW_SOURCE.txt` | Generated and ignored: base commits, working-tree state and per-file payload checksums |
| `scripts/export-www.py` | The only writer of `www/`; lists its seven deliberate changes |
| `native/` | The two payload files this folder owns: `duo-layout.css`, `native.js` |
| `capacitor.config.js` | Capacitor config (`.js`, not `.ts`) |
| `ios/` | Xcode project, automatic signing, UIScene life cycle, `DuoBridge.swift` + `duo-fold.js`, `PrivacyInfo.xcprivacy` |
| `android/` | Capacitor Android project, API 24–36, no permissions |
| `scripts/smoke.sh` | Payload integrity, offline posture, both `cap sync`s |
| `scripts/android-build.sh` | JDK 21 Gradle wrapper for APK/AAB builds and unit tests |
| `scripts/generate-icons.sh` | App icons rendered from `icon.svg`, the Minimal family icon (black ink on white, drawn from the web game's favicon; approved 2026-12-09). Needs resvg and ImageMagick 7. Before and after: `docs/icons/contact-sheet-20261209.png` |
| `scripts/capture-shots.sh` | Store screenshots from the iPhone, iPad and Duo simulators, using the Debug scenes |
| `app-store/` | Store copy, screenshots, icons, privacy page and answers |
| `docs/` | Release steps and device checks |
| `licenses/`, `THIRD-PARTY-NOTICES.md` | Notices for bundled third-party material |

### What `export-www.py` changes

The payload is the files listed in the game's `runtime.json`, changed in seven
ways, each asserted so a moved target fails the export:

1. The home-screen files (`pwa.js`, `sw.js`, `manifest.webmanifest`, `icons/`)
   and the public score files (`scores.js`, `score-clock.js`) stay out. A
   service worker has no place in a web view, and without `scores.js` the
   game has no Scores instead of posting runs to an address the app lacks.
2. The GoatCounter, `pwa.js` and score `<script>`s and the manifest and
   touch-icon `<link>`s are removed. The app sends nothing.
3. A Content-Security-Policy `<meta>` limits fetches, sockets, scripts,
   styles, fonts and images to the bundled files. The Access frame reads it
   and hides its camera and eye-tracker rows, which could not work in the app.
4. The `<title>` is just "Slant".
5. Shared puzzle links point at `https://lukesteuber.com/games/slant/`
   instead of the web view's own origin, which nobody else could open.
6. A hidden `minimal-home` marker leaves out the web Home link.
7. `native/duo-layout.css` and `native/native.js` are added and linked.

### Native behavior

- **Safe areas.** The game pads itself with `env(safe-area-inset-*)` under
  `viewport-fit=cover`. iOS hides the status bar; Android runs immersive and
  wraps the WebView in Hexsweeper's `GameViewport`, painting the strip beside
  a camera cutout with the page's color.
- **Theme.** The game follows the system light or dark setting unless the
  player picks one in Settings. Launch screens use the page color.
- **System Back** (Android) closes the topmost open sheet, then leaves.
- **Saves** are the game's own `localStorage` keys (`slant.*.v1`).
- **Download** (the colored-puzzle picture, in Settings and after a Free
  draw) opens the system share sheet with the PNG: Save Image, Save to Files,
  Drive, Messages. Neither web view saves a blob download by itself, so
  `native.js` hands the picture to `PictureSaver` (iOS) or
  `MainActivity.savePicture` (Android, through a FileProvider on
  `cache/shared/`). iOS's Save Image needs `NSPhotoLibraryAddUsageDescription`
  (add-only, asked the first time only).
- **Share** copies the puzzle's lukesteuber.com link. Android's WebView has
  no Web Share, so the game's own fallback copies the link there.
- **iPhone Duo.** `DuoBridge.swift` and `duo-fold.js` (snippets `d787f31`,
  as in Minimal Primitives PR 27) give the page the fold, but the layout does
  not use it: the board keeps the game's own layout in every pose and runs
  across the hinge, because the puzzle should have the whole screen.
  `native/duo-layout.css` is kept with no rules.
- **Links** open in the system browser.

The iOS shell uses the UIScene life cycle (`SceneDelegate.swift` and
`UIApplicationSceneManifest` in `Info.plist`). Keep both: UIKit refuses to
launch an iOS 27 SDK build without them (Apple TN3187). Keep Capacitor at 8.5
or later (Notan's README explains the cold-start `resume` race in 8.3.1).

## Updating the game

```bash
tools/sync-from-game-riffs.sh <game-riffs commit>   # from the repository root
cd app
python3 scripts/export-www.py
scripts/smoke.sh --with-source ../slant
```

The sync fetches the game-riffs checkout, then uses `git archive`; it never
touches that checkout's branch. The exporter works from the current files and
records base commits and whether its inputs have local changes in
`WWW_SOURCE.txt`. Sync commands and `pnpm smoke` regenerate the payload before
Capacitor uses it. Release from a clean checkout to record clean inputs.

## Verify

```bash
pnpm install
pnpm smoke                                   # export, integrity, offline, cap sync
pnpm smoke:payload                           # export and compare, no native tools
scripts/smoke.sh --with-source ../slant
scripts/android-build.sh test                # JVM unit tests
scripts/android-build.sh assembleDebug
./android/gradlew --project-dir android lintRelease  # requires JDK 21
pnpm cap:open:ios                            # Xcode
```

The engine and region tests need only Node.js (run from the repository root):

```bash
node slant/test-engine.cjs
node slant/test-regions.cjs
```

Browser tests resolve `playwright-core` normally, or use `PLAYWRIGHT_MODULE`
for the path to an existing installation. Set `CHROMIUM_PATH` to a Chromium
executable; if omitted, Playwright uses its installed browser. `test-ui.cjs`
resolves `axe-core/axe.min.js`, or uses `AXE_PATH` for an existing script.
These browser tools are not app dependencies and are not installed by this
repository. For example, with those paths configured:

```bash
node slant/test-ui.cjs
node slant/test-regions-ui.cjs
node slant/test-download.cjs
```

`test-regions-ui.cjs` also runs the mode checks; `test-download.cjs` runs the share
checks. `test-scores.cjs` needs `bridges/leaderboard/server.py` in a sibling
`bridges/` directory and the `sqlite3` CLI. That service is in game-riffs and
is not included here. Native builds require installed Capacitor dependencies,
Xcode for iOS, or JDK 21 and the Android SDK for Android. Payload checks alone
can run with `scripts/smoke.sh --payload-only --with-source ../slant`, without
installing app dependencies. See [docs/DEVICE_VERIFY.md](docs/DEVICE_VERIFY.md)
for dated device results and remaining checks.

To check an iOS build, launch it on an iOS 27 simulator with
`xcrun simctl launch --console-pty <device> com.oneimpossiblethingatatime.slant`:
the console must print `⚡️  WebView loaded` (a busy Mac can take a minute),
the screen must show the board, and the log must have no "UIScene life cycle
is required" line. Release steps are in [docs/RELEASE.md](docs/RELEASE.md).

## License

MIT; see [LICENSE](LICENSE). The payload bundles IBM Plex Sans and IBM Plex
Mono under the SIL Open Font License 1.1; see
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
