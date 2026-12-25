# Changelog

## 0.1.7 Beta 1 (10) · community beta · December 25, 2026

- Show actual capture availability in the menu bar with green power, amber pause, orange attention and gray stopped indicators, including generic tooltip and VoiceOver labels.
- Reuse encrypted website titles, descriptions and thumbnails for up to three days. Respect shorter/no-storage site directives; add clear-cache controls that retain saved text.
- Click a Focus result to copy and close, with a centered clipboard confirmation. Opening Focus from Library hides the Library window while preserving its state and draft.
- Keep community identity, Keychain namespace, existing pause choices and encrypted record/settings formats. The optional preview cache uses the existing vault key; no protected-library migration is introduced.
- Document malicious-link privacy and security boundaries: previews do not execute page scripts or establish that a site is safe.

Published as [v0.1.7-beta.1](https://github.com/rafsuntaskin/copysaver/releases/tag/v0.1.7-beta.1) from main source `709f029113c238b2c2a55914785c3f6129bd6d08`. This remains an ad-hoc community beta without Apple notarization; independent native acceptance gates remain pending.

## 0.1.6 Beta 1 (9) · community beta · December 20, 2026

- Replace Disable/Enable History and the separate pause control with one Pause Capture / Resume Capture action across the menu bar, sidebar, settings and empty state.
- Preserve legacy History off and paused choices across restart and sleep; resume capture in one action without importing copies made while stopped. Saved history and snippets remain available while paused.
- Improve source-build/CI reliability and clarify community versus protected development setup.
- Add an embedded animated feature tour, contributor documentation index and archived historical evidence. Contributions target develop; main is reserved for reviewed release promotions.
- Preserve the community app identity, Keychain namespace, encrypted settings/vault formats and protected-library separation.

Published as [v0.1.6-beta.1](https://github.com/rafsuntaskin/copysaver/releases/tag/v0.1.6-beta.1) from main source `de05ea7`. The beta is ad-hoc signed, without Apple Developer ID signing or notarization. Native clean-Mac, lifecycle, accessibility and widget acceptance remain pending.

## 0.1.5 Beta 1 (8) · community release candidate · November 12, 2026

- Prepare the first versioned community beta for GitHub, preserving the existing library identity and storage format.
- Add installer/update/troubleshooting guides, safe bug reporting and explicit privacy/recovery disclosures.
- Add audited distribution manifests, checksums, exact source archives and draft-only release automation.
- Retain the Layered C icon, automatic capture, local content views and automatic selected-link website previews from the tested previews.

Stable native/security/accessibility/clean-Mac gates remain pending; this is a beta, without Apple Developer ID signing or notarization.

## 0.1.4 (7) · local development preview · November 12, 2026

- Load real website titles, descriptions and thumbnails automatically for the selected non-sensitive HTTPS link.
- Add an encrypted preview-disable preference in Privacy & Storage, bounded memory-only networking, cancellation guards and retry states.
- Keep sensitive snippets out of network requests and preserve exact text copying.

## 0.1.3 (6) · local development preview · November 12, 2026

- Adopt the approved graphite, cobalt and silver Layered C app icon.
- Recognize web links, email addresses, phone numbers, JSON and code in History and Snippets, with shared type cues in Focus.
- Add offline link/contact previews and JSON/code preview/original views; keep the Copy button faithful to saved text.
- Keep sensitive bodies concealed and unclassified, with no automatic network requests or storage migration.

## 0.1.2 (5) · local development preview · November 11, 2026

- Clear the Focus mode launcher’s stored focus when opening or closing the panel.
- Draw sidebar keyboard outlines only in the actual key window, preserving keyboard focus feedback and navigation selection.

## 0.1.1 (4) · local development preview · November 11, 2026

- Bump the app and launcher widget together so this installer is distinguishable from the earlier 0.1.0 previews.
- Preserve the community bundle identity and encrypted storage format; no data migration is introduced.
- Document retiring duplicate development builds while preserving their app archives, stored libraries and Keychain keys.

This patch retains the UI and capture behavior of 0.1.0 build 3. Native release acceptance remains tracked in spec.md; this entry does not announce a tagged or notarized release.
