# CopySaver repository instructions

## Start here

Read [CONTRIBUTING.md](CONTRIBUTING.md), the relevant current requirements/checklist in [spec.md](spec.md), and [development setup](docs/development.md). Use [docs/README.md](docs/README.md) to find deeper references. For UI work, read [product](docs/PRODUCT.md), [design](docs/DESIGN.md) and the [selected mockups](designs/README.md). Archived journals provide historical evidence, not current setup instructions.

## Product and architecture

- macOS-first Swift 6, SwiftUI and targeted AppKit; use OS frameworks and no third-party runtime dependencies without a concrete need and license/maintenance explanation. Windows, sync, rich clipboard formats and encrypted export/import are outside v0.1.
- Keep the approved three-column Library and compact global Focus panel. Default configurable shortcut: Option-Command-V. Copy text; users paste with Command-V. No Accessibility permission or simulated paste.
- Separate domain policies, persistence/crypto, platform adapters, clipboard and main-actor UI. Use actors and session generations to prevent stale work across concealment/suspension boundaries. Inject clock/clipboard/authentication/storage/lifecycle for deterministic tests.
- The widget is generic navigation only: no clipboard, saved content, counts, vault/key, shared container or content-bearing URLs/snapshots.

## Security invariants

- Encrypt complete payloads before SQLite using CryptoKit AES-256-GCM, fresh nonces and authenticated vault/record/version identity. Keep secrets, content, titles, source metadata, queries and hashes out of plaintext preferences, logs, widget state and diagnostics.
- Community builds use the login Keychain with a caller-only ACL and automatic launch/resume. Protected compatibility builds retain device-only data-protection Keychain/user presence. No file/hardcoded key, broad ACL, plaintext fallback, implicit profile switch or silent migration. Missing keys/decryption failures preserve the vault and fail closed.
- Community capture starts after OS approval for new libraries, respecting saved pause (including legacy History off). Suspension stops read/write admission, invalidates work, clears decrypted state and owned sensitive clipboard content; return resumes automatically. Explicit Hide and pause needs explicit reopening. Protected builds start locked.
- Exclude concealed/transient/generated clipboard types and self-writes. Source attribution, application exclusions and secret heuristics are best effort.
- Community Sensitive conceals previews/body search/VoiceOver, with explicit reveal/edit and owned-copy expiry, without extra authentication in an open library. Protected sensitive actions retain fresh authentication. Preserve stale-result and clipboard ownership guards.
- Only the selected nonsensitive public HTTPS link may load bounded ephemeral metadata/image, default on with an encrypted off toggle. No web views/scripts/cookies/plaintext or HTTP caches. The user-approved app preview cache stores complete encrypted payloads under the current vault key for at most 72 hours of reuse, with bounded size/count, sensitive/source admission, cancellation and explicit clear controls. Cancel and reject late results. Only the parent has outgoing networking; widget/probes have none.
- Use synthetic data and separate development identities/libraries. Never test against production data. Do not overstate app exclusivity, secure deletion, memory erasure, detection or recovery; an open compromised account is outside the community guarantee.
- Keep App Sandbox/hardened runtime and minimal entitlements. System installers, developer-directory/trust changes and OS security changes require explicit authorization; never make them an automatic test fallback.

## Git and validation

- Inspect status/diff first; never reset, clean, overwrite or stash unrelated changes without need and authorization.
- Create focused `feat/`, `fix/`, `docs/`, `test/`, `refactor/` or `chore/` branches from current `origin/develop`. Explicitly use `--base develop` for normal PRs, including urgent fixes. Document stacked dependencies. `main` is protected for authorized `--base main --head develop` release promotions only, using merge commits to preserve ancestry.
- Use coherent Conventional Commits with related code/tests/spec evidence. Stage explicit paths, inspect the staged diff and run `git diff --cached --check`. Do not disable hooks/signing or invent author/signing identities.
- Local commits are normal authorized work. Do not amend, rebase, force-push, merge shared branches, create remotes or publish/push without authorization. Do not auto-merge unreviewed PRs or bypass release protection.
- Run targeted meaningful regressions first and the relevant complete suite once. `make check` is appropriate for documentation-only changes. Do not add tests that mirror code or documentation. Record missing validation honestly.
- Update affected spec requirements, stable checklist IDs and a concise progress entry in implementation/test/status commits. Preserve pending gates and historical evidence; never renumber IDs or mark planned tests passed. Keep screenshots/fixtures synthetic. Review UI in light/dark, keyboard and VoiceOver; renders do not prove native acceptance.
- Releases use reviewed main source, release.json, audited DMG/source/provenance/checksums and draft review. No visibility changes without approval, no replacement of published assets, and no stable promotion while native gates remain open.

## Handoff

Report changes, validation, remaining blockers, branch/commit and next checklist task. Link actual files/artifacts. Keep credentials, user data, temporary output and editor state out of commits; do not invent passing tests or implemented features.
