# CopySaver

A macOS-first, open source clipboard history and named-snippet utility designed to keep stored content encrypted locally.

<img src="designs/icons/layered-c-master.png" width="88" alt="CopySaver Layered C app icon">

**Community beta:** [Download CopySaver 0.1.6 Beta 1 for macOS](https://github.com/rafsuntaskin/copysaver/releases/download/v0.1.6-beta.1/CopySaver-0.1.6-beta.1-universal.dmg). Certificate-free app with encrypted local storage; see [release notes and checksums](https://github.com/rafsuntaskin/copysaver/releases/tag/v0.1.6-beta.1). Stable-release acceptance is unfinished. See [validation status](spec.md#0-delivery-checklist-and-progress).

## See it in action

![Animated CopySaver tour showing history capture and search, Focus mode, named snippets, concealed sensitive text, website and JSON previews, and privacy settings](docs/media/copysaver-demo.gif)

[Watch the 42-second video](docs/media/copysaver-demo.mp4) · [Read the transcript](docs/media/transcript.md) · [Captions](docs/media/copysaver-demo.vtt)

Scripted native views with fictional data. No audio; website metadata is a demo fixture.

## Install and use

Download the attached universal `.dmg` from the release, quit an older CopySaver, and drag the app into Applications. This build is ad-hoc signed and **not notarized by Apple**. macOS can require Privacy & Security approval; managed Macs may block it. Follow [installation/update instructions](docs/INSTALL.md) and verify the attached checksums. No Apple account or Terminal security bypass is required.

Targets macOS 14 or later, Apple silicon and Intel. Runtime verification on minimum macOS/Intel, clean-Mac upgrades, VoiceOver and widget discovery remains pending. Windows is not included.

Allow macOS clipboard access, copy new text, then press **Option-Command-V** to search and copy it. Paste with Command-V in the destination app. Change the shortcut or pause capture in Settings. See [troubleshooting](docs/TROUBLESHOOTING.md) if capture or opening fails.

## v0.1 scope

- Searchable plain-text clipboard history with pinning and automatic retention.
- Automatic website title/description/image previews, plus local email, phone, JSON and code views; exact original-text copying.
- Named snippets for addresses, signatures, and other reusable text.
- Sensitive snippets with hidden previews, explicit reveal, and private clipboard expiry.
- A full native library and a Spotlight-style Focus panel with a configurable global shortcut.
- Experimental small/medium launcher-widget source and bundle; gallery discovery in ad-hoc builds is unverified.
- An encrypted SQLite-backed vault with a random key kept separately in macOS Keychain.

The selected stack is Swift 6, SwiftUI, AppKit, CryptoKit, Security/LocalAuthentication, SQLite, and WidgetKit. macOS is the priority; Windows is a later, separately scoped client.

## Privacy design

Core capture, search, copy and storage work offline, without an account, server or telemetry. New community libraries capture automatically after OS clipboard approval, reopen after sleep, and remember Pause Capture until you choose Resume Capture. Hide and pause clears the interface and stops capture until explicit reopening; it is not an authentication lock. Sensitive snippets conceal previews/search bodies and require no additional authentication in the open community library. Copying deliberately puts plaintext on the system clipboard. The selected non-sensitive website link automatically loads metadata and an image, exposing your IP and URL to that site/image host. Disable this in Settings → Privacy & Storage. Sensitive snippets are never fetched; preview data is cached encrypted on this Mac for up to three days, with shorter/no-storage site directives respected. Clear it in Settings → Privacy & Storage. A preview is not a malware or phishing check; see [preview privacy and security](docs/website-previews.md). Open in browser remains explicit.

Community vault keys use the default login Keychain's calling-app ACL. Copied database files alone cannot reveal the contents; a compromised unlocked account or decryptable Keychain is outside this protection. No app-exclusivity or device-only guarantee is claimed for this profile. Portable backup/recovery is not included in v0.1, so keep another copy of important information. See [community installation/privacy notes](docs/COMMUNITY.txt) and [spec section 7](spec.md#7-security-model).

## Build from source

Use macOS with Swift 6 developer tools, Python 3 and Make. The community development app needs no Apple account or certificate:

```sh
git clone --branch develop https://github.com/rafsuntaskin/copysaver.git
cd copysaver
make app
open .build/CopySaverDev.app
```

This app uses its own development library. Allow clipboard access where macOS asks, then copy new fictional text. `make preview` instead opens sample-only UI without clipboard or Keychain access. Run `make verify` for source/test verification. Full Xcode is needed for the native widget build and universal DMG.

The shared Xcode scheme retains a separate protected compatibility profile. Use the community route above for ordinary contributions. See [development setup](docs/development.md) and the [architecture map](docs/architecture.md).

## Documentation

Start with the [documentation index](docs/README.md). It links installation, troubleshooting, current requirements, contribution/release procedures, technical references and design guidance. Historical planning and reference-Mac evidence are archived separately from current setup instructions.

## Contributing and security

Open focused PRs against `develop`; `main` is reserved for reviewed releases. See [CONTRIBUTING.md](CONTRIBUTING.md). Never attach real clipboard content, vaults, or credentials to issues. See [SECURITY.md](SECURITY.md) for the current reporting policy.

Licensed under [MIT](LICENSE).
