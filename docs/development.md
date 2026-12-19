# Development

Use the community app for normal contributions. It opens its development library automatically after any required macOS approval. No Apple account or signing certificate is needed for this route.

## Prerequisites

- macOS 14 or later with Swift 6 Command Line Tools or full Xcode, Python 3, Git and Make.
- Full Xcode is needed for the native widget build and universal community DMG.
- Apple silicon and Intel compile/test CI exists. Minimum-macOS and clean-Mac runtime acceptance remain separate release gates.

## Build and run

```sh
git clone --branch develop https://github.com/rafsuntaskin/copysaver.git
cd copysaver
make app
open .build/CopySaverDev.app
```

This builds a sandboxed/hardened ad-hoc community development app with a separate identity/library from the installed public app and protected compatibility app. Allow clipboard access if macOS asks, then copy new text. Startup skips existing clipboard content. Use synthetic text for development; never import a production library into tests.

For fictional UI samples without clipboard, Keychain or vault access:

```sh
make preview
```

The preview disables real save/copy/reveal operations and is available only in Debug. It is not an authentication fallback.

## Verify a change

```sh
make check
make verify
```

`make check` validates project references, documentation links/checklist IDs, release metadata and shell syntax. `make verify` additionally builds package targets, runs distribution/toolchain-layout regressions, probe admission guards and functional Swift tests. Tests use temporary synthetic storage and injected clipboard/Keychain transports. They do not read the system clipboard or production Keychain. Signed manual fixtures are opt-in and are not executed by this command.

Run a focused regression first when changing behavior:

```sh
./scripts/swift.sh test --disable-xctest --filter wrongKey
```

The wrapper respects `DEVELOPER_DIR`; otherwise it prefers installed CLT and falls back to the active tools. SDK/compiler/testing paths are process-local. `Testing.framework` dependencies determine whether a separate interop library is required. SwiftPM caches stay in `.build/`. In a nested coding sandbox, use the approved execution environment if SwiftPM's manifest sandbox cannot start; do not disable its sandbox or modify system frameworks.

## Xcode and the protected compatibility profile

`CopySaver.xcodeproj` and its shared `CopySaver` scheme build the separate protected profile. For ordinary community capture, use `make app` above. Real protected-vault access needs a valid development certificate/private key and appropriately provisioned app identity; Sign to Run Locally cannot grant those restricted entitlements. Protected keys and libraries are not migrated or reset by community builds.

A compile-only native app/widget check, without signing credentials, is:

```sh
env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  -project CopySaver.xcodeproj -scheme CopySaver -configuration Debug \
  -destination 'generic/platform=macOS' -derivedDataPath .build/xcode-verification \
  ONLY_ACTIVE_ARCH=NO CODE_SIGNING_ALLOWED=NO build
```

Change the developer path only for the process when Xcode is installed elsewhere. Do not change global developer selection, accept licenses, install support packages or change OS trust settings as an automatic test fallback. Advanced protected validation has a separate [operator guide](keychain-validation.md).

## Native UI and website fixtures

`COPY_SAVER_RENDER_UI=1 ./scripts/swift.sh test --disable-xctest --filter renderCommunityUIFixtures` renders fictional offscreen Library/Focus/settings states under `.build/ui-review/`. The related sidebar/window and automatic-preview appearance fixtures use the same flag. These are not recordings of the installed app or proof of live keyboard/VoiceOver behavior.

`./scripts/swift.sh test --disable-xctest --filter websitePreview` uses synthetic bounded transports. `COPY_SAVER_WEB_SMOKE=1` enables the separately opt-in fixed public-site title/image smoke. Ordinary verification does not contact websites. See [architecture](architecture.md) for preview privacy boundaries.

## Packaging and duplicate app entries

Follow [RELEASING.md](RELEASING.md) for clean-source universal packaging, artifact audits and explicit draft creation. `make community-dmg` needs full Xcode but no Apple signing key. Existing published tags/assets must never be replaced.

Use the Applications copy for normal use. Generated development/Xcode app bundles can appear as additional local apps. Retire only a confirmed generated bundle, preserving a recovery archive when needed and unregistering that exact app path. Do not remove libraries, containers or Keychain items, reset Launch Services, or delete an earlier protected app still needed to access its separate library.

## Feature-tour media

`python3 scripts/build-demo-video.py` runs the opt-in native demo fixture, then writes the checked-in MP4/GIF/poster/captions/transcript under `docs/media/`. It requires existing local `ffmpeg`/`ffprobe` for authoring only, downloads nothing, and adds no app dependency. `--encode-only` reuses `.build/demo-video/` frames. Review fictional frames and media before committing; do not regenerate them for unrelated documentation work.

## Current evidence and remaining gates

[Hosted run 48482837812](https://github.com/rafsuntaskin/copysaver/actions/runs/48482837812) passes Swift tests and universal native Debug app/widget builds on Apple silicon and Intel. This is source CI evidence. Clean/quarantined installation/updates, real permissions/lifecycle, VoiceOver, minimum-OS runtime, runtime network observation and widget discovery remain pending in [the checklist](../spec.md#12-verification-and-acceptance-criteria).

Older toolchain repairs, signed reference-Mac results and build counts are in the [archive](archive/README.md); they are not prerequisites for a new contributor.
