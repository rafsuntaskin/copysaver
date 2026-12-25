# Architecture

CopySaver is a Swift 6 macOS app using SwiftUI, AppKit, CryptoKit, Security, SQLite and WidgetKit. There are no third-party runtime package dependencies. Windows, sync, rich clipboard formats and portable encrypted export/import are outside v0.1.

## Source map

| Location | Responsibility |
| --- | --- |
| `App/` | Native entry point, app metadata, entitlements and icon |
| `Sources/CopySaverDomain/` | Records, limits, capture/retention rules and text classification |
| `Sources/CopySaverVault/` | Authenticated encryption, SQLite and vault session boundaries |
| `Sources/CopySaverPlatform/` | Keychain transports, vault service, routes and website metadata transport |
| `Sources/CopySaverDesktop/` | Main-actor UI/model, AppKit lifecycle, clipboard and global shortcut adapters |
| `Sources/CopySaverWidgets/`, `Widget/` | Generic launcher layouts and native extension entry point |
| `Tests/` | Deterministic synthetic domain, crypto, storage, platform and UI regressions |
| `TestsSupport/` | Separate crash, Keychain and automatic-vault fixtures; never shipped inside the app |
| `scripts/`, `Makefile` | Toolchain selection, verification, local builds and explicit packaging |

The Xcode project references the local Swift package and embeds the widget extension. SwiftPM and Xcode serve different build tasks; they are not two independent app implementations.

## Protection profiles

The community app selects `CopySaverStorageProfile=automatic` in its built metadata. Development uses `org.copysaver.CopySaver.community.dev` and a separate development library; the public app uses `org.copysaver.CopySaver.community`. A random key in the login Keychain opens automatically at launch/resume when available. Pause Capture persists until Resume Capture. Legacy History off is treated as paused; one explicit Resume Capture clears both stored stop flags without changing the encrypted format. OS Keychain/clipboard approval can still be necessary, including after ad-hoc updates.

The shared Xcode scheme uses the older protected identity and data-protection Keychain with user presence. It requires suitable Apple development signing/provisioning for real vault access. An unsigned Xcode compilation is useful build evidence but cannot unlock that protected library. The profiles never silently migrate, inspect or delete one another's keys or data. Do not switch profiles as an authentication-error fallback.

## Data boundaries

Complete record payloads are encrypted before SQLite receives them. Search/classification and selected-link metadata stay in the open session; no plaintext full-text index or user-derived diagnostics are persisted. The [vault-format contract](vault-format.md) defines authenticated identities, serialization, limits and error handling.

Actors and session/request generations reject work that outlives suspension, concealment or selection changes. Missing keys, corruption, storage failures and unsupported formats preserve the existing library and fail closed. Account/session compromise and a decryptable Keychain are outside the community at-rest guarantee. See the [security model](../spec.md#7-security-model).

Only the parent app has outgoing website-preview permission. Preview cache misses use bounded ephemeral HTTP, never a web view or scripts. Complete URL/metadata/thumbnail/time payloads live in a separate bounded encrypted cache under VaultSession, using the current key and a distinct authenticated vault/cache/version context. It reuses entries for up to 72 hours, obeys shorter/no-storage Cache-Control directives, and never persists raw HTML, cookies or credentials. See [preview privacy and security](website-previews.md). The widget has no clipboard, vault, key, shared-container or saved-content access. It emits generic navigation routes only. Global Focus access uses a hotkey; copying does not simulate paste or require Accessibility permission.

## Validation boundaries

`make verify` exercises synthetic adapters, production crypto/storage and non-Keychain admission guards. Opt-in render/demo fixtures use fictional records. Full OS lifecycle, clipboard permission, VoiceOver, supported-OS/Intel installation, widget discovery and release security checks remain separately tracked in the [requirements checklist](../spec.md#12-verification-and-acceptance-criteria).
