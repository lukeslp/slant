# After signing: Play, App Store, downloads, F-Droid

Use the signed candidate from [RELEASE.md](RELEASE.md). Existing store records
were created in November 2026; check their current state before changing a
listing or uploading another build. This checklist does not describe a new
app setup. Private signing instructions and storage locations stay outside
this repository.

## Identity and inputs

- Bundle id / application id: `com.oneimpossiblethingatatime.slant`.
- Store title: `Slant: Line Puzzle`; home-screen name: `Slant`.
- Read versions from the native projects, not from an older release checklist.
- Record the signed candidate's version, build number, SHA-256 and signer
  certificate before uploading it. Keep the existing Android signing key so
  updates remain compatible across Play, direct download and hosted F-Droid.

## Google Play

1. Open the existing Slant app record and confirm the package and signing
   certificate match the candidate.
2. Upload the signed AAB from `android/app/build/outputs/bundle/release/`
   to the intended test track. Use `app-store/google-play/en-US/` for the
   listing and release notes.
3. Store assets are under `app-store/google-play/images/`: `icon-512.png`,
   `feature-1024x500.png` and the `phone/` screenshot set.
4. Check Data safety, content rating and target audience against
   `app-store/PRIVACY.md`. Review the release before rolling it out.

## App Store Connect

1. Open the existing app with bundle id
   `com.oneimpossiblethingatatime.slant`. Validate and upload the signed iOS
   archive with Xcode or Transporter, then check processing and TestFlight.
2. Use `app-store/metadata/en-US/` for listing copy and release notes.
   Support and marketing URL: <https://lukesteuber.com/games/slant/>.
   Privacy policy: <https://lukesteuber.com/games/slant/privacy.html>.
   Copyright: `2026 Luke Steuber`.
3. Screenshots are in `app-store/screenshots/en-US/` (iPhone and iPad) and
   `app-store/screenshots/iphone-duo-outer/` (folded Duo). Compare the images
   to the candidate; [DEVICE_VERIFY.md](DEVICE_VERIFY.md) records layout
   changes that have not all had new screenshots.
4. Check the privacy and age-rating answers against `app-store/PRIVACY.md`.
   Attach the processed build and review the version before submission.

## Direct download

The public download page is <https://lukesteuber.com/downloads/apps/slant/>.
Use the signed release APK, its exact hash and version when updating the
catalog. Published APK URLs use
`https://dr.eamer.dev/downloads/android/slant/<apk-filename>`.
Verify the published bytes against the candidate's checksum and confirm that
the page links to that file.

## Hosted F-Droid repository

Use the same signed APK and certificate as the direct download. The hosted
binary repository is separate from the official F-Droid catalog. Update its
metadata and release entry with the candidate's versionName, versionCode,
SHA-256, byte count and public URL, then verify the index and downloaded APK.
Keep repository-specific publish paths and scripts in private release docs.
