# Release

## Shared menus · 2026-12-25

iOS 1.0.6 (11), Android 1.0.8 (10). The menus use bundled Atkinson
Hyperlegible. More games opens the native picker on iOS and the games
index in the browser on Android. Check both Settings and Help in each
available theme. Check the website and Bluesky links separately.

## Menu correction · 2026-12-25

iOS 1.0.6 (10), Android 1.0.7 (9). More games opens the existing picker on iOS and Android.
The picker replaces the web index in the leading slot. The website and
Bluesky keep separate touch targets at the other end of the menu.

## Settings links · 2026-12-25

iOS 1.0.6 (9), Android 1.0.6 (8). Open the games index,
lukesteuber.com or Bluesky from the game menu. Apps keeps the native game
picker available on iOS and Android.

Slant has existing App Store and Google Play records. The dated results below
are historical; check the store consoles for current availability and review
status. Signing keys, backup locations and machine-specific release scripts
belong in private release documentation.

## Identity

| Setting | Value |
|---|---|
| App Store name / Google Play title | `Slant: Line Puzzle` |
| Home-screen name | `Slant` |
| iOS bundle id / Android application id | `com.oneimpossiblethingatatime.slant` |
| iOS version | 1.0.4 (7), from `ios/App/App.xcodeproj/project.pbxproj` |
| Android version | 1.0.3 (5), from `android/app/build.gradle` |
| Game source | game-riffs `7ee07d5`, with local edits recorded in `../../SOURCE.json` |

The bundle and application id were confirmed on 2026-11-14 and have been
used for store uploads. Raise the build number / versionCode for each upload.

## Build and check

From `app/`, with dependencies and platform tools installed:

```bash
pnpm smoke
scripts/smoke.sh --with-source ../slant
scripts/android-build.sh test
scripts/android-build.sh assembleDebug
./android/gradlew --project-dir android lintRelease  # requires JDK 21
pnpm cap:open:ios
```

The sync commands generate `www/` and `WWW_SOURCE.txt`. Neither file set is
tracked. Check `inputs_state` in the manifest: a release should use clean
inputs. Follow [DEVICE_VERIFY.md](DEVICE_VERIFY.md) on the candidate build.

For Android release builds, `android/app/build.gradle` reads
`SLANT_ANDROID_STORE_FILE`, `SLANT_ANDROID_STORE_PASSWORD`,
`SLANT_ANDROID_KEY_ALIAS` and `SLANT_ANDROID_KEY_PASSWORD`. Supply these
outside the repository using the existing signing key. Without all four,
the release build is unsigned.

```bash
scripts/android-build.sh assembleRelease
scripts/android-build.sh bundleRelease
```

The APK and AAB are under `android/app/build/outputs/`. Check their signatures
and hashes before distribution. For iOS, open the generated Xcode project,
select the signing team, archive and validate the build. Keep signing files
and credentials outside Git.

## Store and download checklist

Use [PUBLISH-AFTER-SIGNING.md](PUBLISH-AFTER-SIGNING.md) after signing. Listing
copy and screenshots are in `app-store/`. Privacy answers are in
`app-store/PRIVACY.md`; the public policy is
<https://lukesteuber.com/games/slant/privacy.html>.

## 1.0.1 (2), prepared 2026-11-18, signed 2026-11-19

This release used game-riffs `4a9c688`; 1.0.0 used `ff6f321`. These revisions
describe those releases, not the current source.

What players get, from game-riffs `ff6f321..4a9c688` (`slant/`):
Settings grouped under headings (Mode is now Rules, its Hard is Classic; the
shared Minimal Settings standard); a second Hint press fixes a wrong
diagonal; after the solve, Next is the round continue disc Weaves uses,
shown at once and placed by the painted board; Next past the last board
goes to the first unfinished one; the end of each campaign shows on screen.
On the iPhone Duo the board spans the hinge in every pose.

Checked 2026-11-18, side by side with the web copy and Minimal
0.5.11's `build/html` (Playwright at 390×844, light and dark, Chromium and
WebKit): the Settings sheet lists the same headings, rows and footer in all
three except Minimal's own (Collection scores, no Share, All games to its
library); the continue disc is the same 64 px disc at the same spot; Help is
the same; no page errors. `pnpm smoke` green.

Simulator, 2026-11-18 (Xcode 27.2, iOS 27.2 iPhone Duo sim
"Slant Duo 20261114", folded outer screen): Debug build, `scripts/capture-shots.sh … outer`
scenes solved, in progress and how to play all accepted; the solved scene shows
the new continue disc. `simctl launch --console-pty` printed `WebView
loaded`, no UIScene line and no errors, and the page logged its Duo fold bridge as wired (`SlantCheck duoFold=true duoHandler=true`). The other outer shots are
pixel-identical to 1.0's; `iphone-duo-outer/02-solved.png` was replaced
with the new disc. On the folded screen the toolbar stops short of the
trailing edge: that is iOS's status-bar column beside the camera, and 1.0
did the same. External links: no `allowNavigation` is set, so Capacitor
opens any outside host in Safari (iOS `WebViewDelegationHandler`) or the
browser (Android `Bridge.launchIntent`, `ACTION_VIEW`); read in the
Capacitor 8.5.3 source, not tapped. **Not run:** the unfolded Duo poses
(folding needs a click in Device Hub), an Android emulator (the Android
WebView is the Chromium checked above), a phone.

What's New, **approved 2026-11-18**, in
`app-store/metadata/en-US/release_notes.txt` and
`app-store/google-play/en-US/release_notes.txt`:

> Settings are grouped under headings, and Mode is now called Rules. Press
> Hint twice to fix a wrong diagonal. After a solve, the arrow takes you to
> the next board, and the board fills the whole screen on iPhone Duo.

Store screenshots retaken 2026-11-18 from Debug builds of the merged code
with `scripts/capture-shots.sh` on new simulators "Store iPhone 6.9
20261118" (iPhone 17 Pro Max) and "Store iPad 13 20261118" (iPad Pro 13"
M5), iOS 27.2: only `02-solved.png` and `02-solved-ipad.png` changed (the
continue disc); the in-progress, free-draw and how-to-play shots are
pixel-identical to 1.0.0's.


### Distribution results recorded 2026-11-19

- Android APK and AAB signature verification passed.
- iOS build 2 validated, uploaded and entered internal TestFlight testing.
  App Store version 1.0.1 was submitted and was waiting for review.
- The Google Play AAB was staged but had not been uploaded.
- The direct APK was published at
  <https://dr.eamer.dev/downloads/android/slant/slant-1.0.1-2-b470087f.apk>
  and added to the hosted F-Droid repository.
- The unfolded Duo poses and a phone run of the signed build were still
  unchecked at that point. Later shell checks are in
  [DEVICE_VERIFY.md](DEVICE_VERIFY.md).

## iOS 1.0.4 (7), 2026-12-09: the Minimal family icon

The live version was 1.0.3, so the new icon takes the next version. I archived
1.0.4 (7) at commit e5acc08 on Beast (smoke green, Apple Distribution, payload matching
`app/www`, compiled icon checked against `app/icon.svg`). IPA SHA-256 5cfbea52…d9db.
Uploaded and VALID; in internal testing, added to "Slant testers" and submitted for Beta App Review.
App Store version 1.0.4 created (release after approval) with What's New "A new app icon:
black ink on white, drawn from the game's own web icon." and submitted for App Review the
same day. Android keeps its version until its own next release.

## iOS 1.0.5 (8), prepared 2026-12-22

More games gains Bridges, Galaxies and Folding: three rows in `MoreGames.all`, their link schemes under
`LSApplicationQueriesSchemes`, and their icons. Every icon in the sheet is now the game's current app icon
(the earlier ones were the colored icons the apps had before 2026-12-09). Each row's line is the game's App
Store subtitle. Android 1.0.5 (7) carries the same list; a game with no Android app yet opens its download page. The game itself is unchanged.
The build number is one above the highest App Store Connect held on 2026-12-22.

The same build adds the system rating prompt (iOS only). The app counts solved boards and asks at 14, 34 and 54:
the last Intro board, the last Developing board and the last board of the campaign. It asks two seconds after the solve, never with a sheet up, and the
system decides whether the prompt shows (at most three times a year). The counts live in `RatingPrompt.moments`
(`ios/App/App/AppDelegate.swift`); they start from this version, so earlier solves are not counted. Android has no
prompt: the Play one needs a Google library that F-Droid builds cannot carry.
