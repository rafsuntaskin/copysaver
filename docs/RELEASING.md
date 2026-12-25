# Community beta release procedure

This procedure distributes the automatic login-Keychain app without an Apple-issued certificate. It creates a **beta**, never a stable release while the spec's native acceptance gates are open. Developer ID/notarization is a separate optional distribution path.

## Source and version

Create a focused release-preparation branch from `develop`, preserve personal Xcode edits, and update `release.json`, app/widget version and beta labels, the changelog, and `docs/releases/<tag>.md` together. Open its PR against `develop`; all ordinary changes, including urgent fixes, integrate there first. Run `make check` to catch version/tag drift. Review the source and keep the exact artifact commit reachable. Do not rewrite source/tag history or replace a published asset.

When the intended release is ready in `develop`, obtain explicit release-promotion authorization and open `gh pr create --base main --head develop`. `main` is protected and reserved for these promotions. Required CI and the branch-policy check must pass; review the complete release diff and resolve conversations. Merge using a merge commit to retain exact source ancestry. Do not squash/rebase a promotion, directly push to `main`, or use a bypass. After promotion, `develop` should include the release merge commit before subsequent work; bring it back through a reviewed maintenance PR to `develop` rather than rewriting either branch.

[`v0.1.7-beta.1`](https://github.com/rafsuntaskin/copysaver/releases/tag/v0.1.7-beta.1) is published with app/widget 0.1.7 (10), Beta 1, from main commit `709f029113c238b2c2a55914785c3f6129bd6d08`. Earlier `v0.1.6-beta.1` and `v0.1.5-beta.1` tags/assets remain unchanged. It retains the community identity, encrypted record/settings format and Keychain namespace; the optional preview cache uses the existing vault key. No protected-library migration is included.

## Build locally

For distributable releases, use the promoted **clean** `main` revision with full Xcode:

```sh
make verify
make community-dmg
make distribution
```

No Apple account, certificate, notarization credential or network key is required. Packaging makes no OS trust changes. The distribution tool audits the universal app/widget and a read-only mounted DMG, verifies its exact app/icon/layout, and creates `dist/<tag>/` with the versioned DMG, source archive, install/community/license/release notes, source/toolchain/dependency/build metadata, release manifest and checksums. It refuses dirty source, stale builds, existing output or unexpected files.

Preserve an existing `.build/community/CopySaver-community.dmg` before rebuilding. Build apps can appear as duplicate local applications; retire only those generated bundles through per-app unregistration/recovery archives as described in development.md. Never remove vaults or Keychain items.

## Hosted workflow

After source integration/review, manually run **Community beta release** from `main` using the exact tag in `release.json`. The workflow verifies source and universal Debug builds on Apple silicon/Intel runners, then packages/audits on macOS and uploads the bundle. GitHub's token has release-write permission only in the packaging job. The workflow creates a **draft prerelease** and never publishes it, changes repository visibility or replaces an existing release.

Source-verification CI passes on Apple silicon and Intel in [run 48482837812](https://github.com/rafsuntaskin/copysaver/actions/runs/48482837812), including Swift tests and universal native Debug builds. The manual release-packaging workflow remains a separate unverified gate. Source CI does not establish clean-Mac installation, VoiceOver or widget discovery.

## Create a local-build draft

The user must authorize pushing source/release work. Verify that the exact `SOURCE_REVISION.txt` commit has been promoted to `main` in the intended GitHub repository, then run:

```sh
bash scripts/draft-community-release.sh
```

The script validates the bundle and uploads every allowlisted file as a draft prerelease, targeted at the exact build commit. It never publishes, merges or changes repository visibility. Draft publication may create the tag; verify its final target after publishing.

Download **all** draft assets into a fresh folder and run:

```sh
python3 scripts/community-distribution.py verify /path/to/downloaded/assets
```

This verifies exact filenames, no links/extra files, checksums, manifest identity and safe source archive paths/commit/config. Download verification does not replace the native DMG audit done before upload or establish an independent publisher signature.

## Publication gate

Before publishing:

- Review/integrate normal source PRs into `develop`, then explicitly review/promote `develop` into protected `main`. Keep stable FUNC/SEC/REL gates unchecked where pending; the notes must disclose beta limitations.
- Confirm that the intended release is publicly downloadable and private vulnerability reporting is enabled. Repository visibility changes still require explicit approval.
- Enable GitHub private vulnerability reporting once available and verify it through the API/UI. Update SECURITY.md accurately. No security email or response-time promise is invented.
- Verify draft title, prerelease status, exact target revision and all downloaded assets. Attach the complete distribution directory; do not upload development apps, vaults, credentials or local logs.
- Publish as a **prerelease**, not Latest/stable. Record the release URL/tag/source/asset verification in spec.md. For corrections, publish a new version/tag instead of replacing distributed binaries.

Clean/quarantined macOS installation/update, supported-OS/Intel, lifecycle/permissions, VoiceOver, native network observation and widget-gallery checks remain required for stable promotion. Users follow Apple's supported first-run approval flow; never strip quarantine or disable Gatekeeper to mark a release passed.
