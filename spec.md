# CopySaver requirements and roadmap

Current product contract and delivery checklist. Last updated: December 24, 2026.

Start with [development](docs/development.md) to contribute and the [documentation index](docs/README.md) for specialist guides. This page is public so contributors can understand scope, security boundaries and unfinished work. It contains no private planning or credentials. The [full pre-cleanup specification](docs/archive/spec-2026-12-10.md) retains detailed baseline constraints, stable-ID evidence and the dated journal; condensing this page does not remove those contracts or change app behavior. Current community-profile policy below takes precedence over older protected-profile prose in that snapshot.

## 0. Delivery checklist and progress

`[x]` means the stated deliverable has evidence; `[ ]` remains pending/in progress. Preserve stable IDs and independently pending native/security/release gates. Update affected requirements/checklist entries and a concise progress entry with implementation/test/status changes. Historical commands, test counts and authentication sessions belong in the [archive](docs/archive/README.md).

The 0.1.6 Beta 1 community release and its [download/provenance assets](https://github.com/rafsuntaskin/copysaver/releases/tag/v0.1.6-beta.1) are public. Core capture/storage/snippet/preview implementations exist. Hosted source CI passes on Apple silicon and Intel; clean/quarantined Mac installation/updates, minimum-OS runtime, OS lifecycle/permission coverage, VoiceOver, native network observation and widget discovery remain unfinished. The protected profile's recorded signed-key tests do not establish community app exclusivity.

`develop` is the default integration branch. All ordinary PRs target it; protected `main` accepts explicitly reviewed release promotions from this repository's `develop`. See [contributing](CONTRIBUTING.md) and [releasing](docs/RELEASING.md).

### Repository foundation

- [x] **M0-01** Initialize `main` with a bootstrap commit and use a dedicated planning branch.
- [x] **M0-02** Add repository agent guidance and a documented branch/review/Conventional Commit workflow.
- [x] **M0-03** Add an accurate README, MIT license, development guide, security reporting policy, PR template, ignore rules, and editor/attribute defaults.
- [x] **M0-04** Consolidate scope, security requirements, stable delivery IDs, independent acceptance gates, and progress-update rules in this spec.
- [x] **M0-05** Preserve selected UI references and widget requirements.
- [x] **M0-06** Record the usable standalone toolchain and the full-Xcode blocker without modifying system components.
- [x] **M0-07** Validate document links, task-ID uniqueness, checklist accounting, staged whitespace, and artifact exclusions; review and commit the foundation branch.


### Platform and encrypted vault

- [x] **M1-01** Add the Swift package/module scaffold and documented, reproducible core build/test entry points using the available toolchain.
- [x] **M1-02** Implement versioned history/snippet/settings models, UTC timestamps, and lossless text serialization with validation for stated limits.
- [x] **M1-03** Implement AES-256-GCM envelopes, fresh nonces, authenticated vault/record/version identity, and the vault verification record.
- [x] **M1-04** Add serialized SQLite persistence, parameterized SQL, durable transactions, bounded WAL handling, and the encrypted payload budget.
- [x] **M1-05** Add schema/envelope migration policy and fail-safe missing-key, corruption, unsupported-version, and write-failure behavior.
- [x] **M1-06** Test production CryptoKit round trips, tampering/row swaps, repeat-update nonces, synthetic plaintext-canary scans, and transaction recovery.
- [x] **M1-07** Add testable session/capture-state interfaces and cancellation/generation handling; cover delayed reads, writes, and queries crossing lock.
- [x] **M1-08** Add the committed Xcode app project, shared schemes, development/production identity separation, sandbox, and hardened-runtime configuration.
- [x] **M1-09** Implement device-only, app-scoped Keychain key storage with user-presence authentication, password fallback, and no plaintext fallback.
- [x] **M1-10** Validate authenticated Keychain access with a signed app and denial from a separately signed helper; preserve existing vaults when the key is missing.
- [ ] **M1-11** Integrate public system/session/sleep/idle events and prove capture stops and decrypted state is concealed on all lock paths.
- [ ] **M1-12** Prove sandboxed pasteboard access/permission behavior and a global shortcut without Accessibility or Input Monitoring permission.
- [ ] **M1-13** Prove minimal WidgetKit-to-app navigation without sharing vault data or Keychain access; validate strict URL routing.
- [ ] **M1-14** Pass the M1 exit scenario: signed create → unlock → encrypted save → relaunch → authenticated load, unauthorized-helper denial, and safe denied-permission/missing-key handling. Record supported OS/toolchain evidence.


### History and Focus

- [x] **M2-01** Implement change-count polling, permission-aware admission, startup/resume baselines, size/type checks, and mid-read change rejection.
- [x] **M2-02** Implement confidential/transient/generated marker exclusions, conservative secret filtering, application exclusions, and source/activation race handling.
- [x] **M2-03** Implement exact-byte duplicate refresh, encrypted metadata, in-memory lookup, and self-copy suppression.
- [x] **M2-04** Implement pinning, count/age retention, payload-budget eviction, lower-limit confirmation, and explicit capacity errors.
- [x] **M2-05** Implement Unicode-aware in-memory search and sorting without persisted queries or plaintext indexes.
- [ ] **M2-06** Build concept 1's shared library shell, history list/details, copy/save-as-snippet actions, and readable compact-window navigation.
- [ ] **M2-07** Build concept 2's Focus panel, immediate search focus, keyboard selection/copy/dismissal, and Open Library selection handoff.
- [ ] **M2-08** Implement global shortcut recording, persistence, validation/conflict handling, atomic replacement, and current-display/Space behavior.
- [ ] **M2-09** Implement menu bar status, capture pause/resume, optional login launch, locked states, and accurate first-run permission guidance.
- [ ] **M2-10** Implement clipboard output markers/current-host-only writes, ownership tracking, accurate copy failure reporting, and destination focus restoration.
- [ ] **M2-11** Cover history, policy, permissions, self-capture, capacity, and lock races with meaningful tests; run the copy → encrypted save → search → copy-back scenario.


### Snippets

- [x] **M3-01** Implement snippet CRUD, validation, category labels, text preservation, duplicate-name handling, and independent history promotion.
- [x] **M3-02** Implement General/Address/Card templates, sensitive-by-default card templates, and explicit create/edit/unsaved-draft states.
- [ ] **M3-03** Add snippet list/details/editor within concept 1's shell, plus Focus panel snippet search/copy.
- [ ] **M3-04** Enforce fresh authentication for sensitive reveal/copy/edit and sensitivity changes; test cancellation, failure, and lockout.
- [ ] **M3-05** Mask sensitive bodies across previews, search, VoiceOver, tooltips, and feedback; implement reveal expiry/deactivation/lock behavior.
- [ ] **M3-06** Implement sensitive clipboard marking and owned-copy expiry/lock clearing without erasing newer external copies or restoring old content.
- [x] **M3-07** Implement item deletion, confirmed clear-history behavior, and explicit destructive vault reset, including missing-key recovery handling.
- [ ] **M3-08** Validate snippet persistence/promotion/retention independence, sensitive action flows, timer/ownership races, and draft disposal on lock. Pass related FUNC/SEC checks.


### Native validation and releases

- [ ] **M4-01** Implement small/medium static launcher widgets, strict navigation links, cold-launch/locked routing, and add-widget instructions.
- [ ] **M4-02** Validate widget discovery/placement in Notification Center and on the desktop; inspect snapshots/timelines/extension storage/entitlements for data leaks.
- [ ] **M4-03** Complete onboarding, settings, locked/loading/empty/search-empty, permission/error, and shortcut-recording states within approved concepts 1/2.
- [ ] **M4-04** Verify light/dark/increased-contrast/reduced-motion behavior and keyboard/VoiceOver completion of all main workflows.
- [ ] **M4-05** Measure panel latency, search, capture delay, idle CPU, and near-limit memory against section 11; record hardware/OS, dataset, and results.
- [ ] **M4-06** Run signed lifecycle/security/permission tests and audit entitlements, runtime networking, diagnostics, migrations, and crash recovery.
- [x] **M4-07** Add CI for available core tests and the real app build; document and verify source build/test commands from a clean checkout.
- [ ] **M4-08** Confirm public name/repository owner, production bundle ID, signing credentials, and license-holder attribution; configure the private security-reporting channel.
- [ ] **M4-09** Confirm the v0.1 backup/recovery release decision and prominently document device-bound data-loss limitations. Do not market v0.1 as a durable archive.
- [ ] **M4-10** Build/sign/notarize the app and DMG, publish checksums/toolchain/dependency inventory, and validate installation/launch on clean supported Macs.
- [ ] **M4-11** Pass every applicable FUNC/SEC/REL check in section 12 and the M4 exit gate before tagging a stable release. Explicitly labeled community beta tags may be prepared under BETA-01–BETA-04; they retain all unverified native gates and do not imply stable readiness.


### Community delivery

- [x] **AUTO-01** Implement login-Keychain key storage and automatic create/open with no Apple-issued certificate; retain AES-GCM and fail-closed missing-key/tamper behavior.
- [ ] **AUTO-02** Enable capture for new community vaults automatically, respect saved pause and legacy History off choices, rebaseline on startup/resume, and resume after sleep/session activation without repeated authentication. **Implementation/tests passed:** automatic start, three suspension reasons, overlap, manual hide, error-retry latch, delayed-open cancellation, encrypted capture/wake/relaunch/pause pipeline. Actual OS sleep/session/clipboard-permission and native visual checks remain pending; CUA failed to initialize its native pipe.
- [x] **AUTO-03** Build a certificate-free DMG, audit its identity/entitlements, document first-run/update approval and security limits, and preserve existing protected vaults.
- [x] **UI-01** Replace stale community authentication/lock/login/reset text, make sensitive actions prompt-free inside an open community session, and verify protected behavior remains intact.
- [ ] **UI-02** Refine Library/Focus/settings hierarchy and sidebar button interaction states with stable selection, contained hover/press feedback, keyboard focus, Reduce Motion and native light/dark styling. **Implemented and rendered:** shared fixed-size row styling separates selection, hover, press and focus; clears inactive hover; scopes fades to backgrounds and respects Reduce Motion. `COPY_SAVER_RENDER_UI=1 ./scripts/swift.sh test --disable-xctest --filter renderCommunityUIFixtures` passes and produces synthetic light/dark Library, compact, Focus, snippet/editor, hidden-library, settings/privacy and row-state fixtures under `.build/ui-review/`. Interactive pointer/keyboard/VoiceOver/motion acceptance remains pending; static rendering does not establish it.
- [x] **UI-03** Modernize Library and Focus within the approved native layouts: full-width search, clearer list hierarchy, compact result rows, quiet preview actions and consistent copy/keyboard affordances.
- [x] **UI-04** Reduce repeated search/sorting during rendering and arrow navigation with bounded session-only results.
- [x] **UI-05** Fix the Focus mode launcher’s persistent outline during/after panel handoff. Clear launcher focus on activation/presentation changes and use actual hosting-window key state.
- [x] **UI-06** Activate a Focus result with one click to select, copy and close through the same path as Return; show a generic, nonactivating, click-through confirmation at the center of the Focus display for 1.6 seconds after successful clipboard write and metadata commit. Opening Focus hides the Library window without discarding its state or unsaved draft; Library stays hidden until explicitly reopened. Preserve arrows/Command-C, sensitive policy, draft cancellation, failure reporting and stale presentation guards. **Evidence:** `./scripts/swift.sh test --disable-xctest --filter 'focusRowActivation|focusCopy|copyDismisses'` passes seven tests, including parameterized failure/race cases. `make verify` passes 135 Swift tests, 18 admission guards and distribution/toolchain checks. `COPY_SAVER_RENDER_UI=1 ./scripts/swift.sh test --disable-xctest --filter 'renderFocusCopyFeedback|focusPresentationReplacesLibrary|focusRowActivation|focusCopy|copyDismisses'` passes nine tests, including light/dark rendering, attached-display centering, focus/input/expiry checks and synthetic native Library → Focus → dismiss → reopen window routing. The documented universal unsigned native Debug app/widget build passes. Live VoiceOver, Space switching and previous-app restoration acceptance remains separate and pending.
- [x] **DIST-01** Bump app/widget to 0.1.1 (4), produce a version-labeled community DMG from committed source, and verify matching metadata, signatures, identity and checksum.
- [x] **DIST-02** Retire generated development/test app bundles through verified compressed recovery archives and per-bundle unregistration or verified absence.
- [x] **BRAND-01** Package the approved Layered C icon in both SwiftPM community and Xcode apps; preserve its source and audit bundled resources.
- [x] **PREVIEW-01** Detect web links, email, phone, JSON and fenced/code-like text locally; show shared type-aware Library/Focus rows and structured Library details without altering saved/copied text. No remote page metadata, images, favicons or content execution.
- [x] **PREVIEW-02** Verify sensitive/locked concealment, bounded classification, mutation/session invalidation, exact copy, light/dark/compact rendering and build a local installer.
- [x] **PREVIEW-03** Automatically load title/description/thumbnail for the selected non-sensitive public HTTPS link in the active Library. Add an encrypted disable preference, bounded ephemeral HTTP/image handling, stale-result rejection, and loading/failure states; keep copying and non-link previews unchanged.
- [x] **PREVIEW-04** Verify metadata/image behavior, preference compatibility, sensitive/lock/selection races, real appearance-triggered loading and public-site smoke; audit parent-only outgoing entitlement and produce 0.1.4 (7).
- [x] **BETA-01** Add beta version/channel metadata, install/update/troubleshooting/security notes, issue templates, release-manifest verification and a draft-only manual GitHub workflow.
- [x] **BETA-02** Build/audit the committed-source universal beta and complete DMG/source/license/install/provenance/checksum assets; retain independent native acceptance gaps.
- [x] **BETA-03** Push the release source, open its review PR, create a GitHub draft prerelease and verify every downloaded asset.
- [x] **BETA-04** Obtain explicit visibility/source-publication approval, integrate reviewed source, enable/verify private vulnerability reporting, publish the prerelease and verify its tag/assets/public download.
- [x] **BETA-05** Prepare v0.1.6-beta.1 / 0.1.6 (9) app/widget metadata, workflow input, changelog and release notes. Evidence: `make check` passes 60 project objects, 100 task IDs, 166 local links and version/tag consistency; `./scripts/swift.sh test --disable-xctest --filter unifiedCapture` passes both parameterized regressions; `make verify` passes 127 Swift tests, 18 admission guards and distribution/toolchain checks. Publication remains tracked separately in BETA-06.
- [x] **BETA-06** Integrate reviewed version work, promote develop to protected main, build/audit the exact promoted revision, create and download-verify the draft, and publish the new immutable beta tag/assets after approval. Evidence: authorized PRs #10/#11 merged; both-architecture CI and branch policy pass; main/tag source is `de05ea7600518682ed8797481f7cf706a2cab08c`. `make verify` passes 127 Swift tests and 18 guards; `make community-dmg`, `make distribution` and downloaded-bundle verification pass. The public prerelease, peeled tag and all 12 anonymous asset downloads are verified. DMG SHA-256: `ca8b5bd6b22f12d9f1b23d622c272f38988a989582c40b4319dab6047eb40375`. Independent native/stable gates remain pending.
- [x] **FLOW-01** Configure develop as the default integration branch, protect main for release promotions, and document/enforce PR targets. Evidence: PR #7 is integrated; the active main ruleset and default branch are verified during this cleanup.


- [x] **DEMO-01** Create a synthetic native feature-tour video, inline README preview, captions/transcript and repeatable authoring command.

- [x] **CAPTURE-01** Consolidate capture controls into Pause Capture / Resume Capture; preserve legacy stopped settings, single-action resume, permission/session admission, saved records, restart/wake persistence and encrypted format compatibility. Evidence: `./scripts/swift.sh test --disable-xctest --filter unifiedCapture` passes both parameterized regressions; `make verify` passes 127 Swift tests and distribution/toolchain/probe guards. `COPY_SAVER_RENDER_UI=1 ./scripts/swift.sh test --disable-xctest --filter renderUnifiedCaptureControls` passes with synthetic light/dark active, paused and legacy-off settings/empty-state fixtures. Native keyboard/VoiceOver acceptance remains separate and pending.

- [x] **UI-07** Reflect actual capture availability in the menu bar with the approved smaller green power, amber pause, orange attention and gray stopped indicators. Update while the menu is closed, retain native menu input and generic tooltip/VoiceOver labels, and preserve all capture/security policies. **Evidence:** `./scripts/swift.sh test --disable-xctest --filter menuBarStatus` passes the focused model regressions; `COPY_SAVER_RENDER_UI=1 ./scripts/swift.sh test --disable-xctest --filter 'menuBarStatus|renderMenuBarCaptureStatus'` passes five tests, including light/dark rendering, closed-menu state/tooltip/accessibility updates and native button hit routing. `make verify` passes 132 Swift tests, 18 admission guards and distribution/toolchain checks. Manual VoiceOver, wallpaper/contrast and user acceptance remain pending. This feature is independent of unmerged PR #13; local acceptance builds must retain its Focus fixes.

- [x] **PREVIEW-05** Reuse bounded encrypted website previews for up to 72 hours from fetch, surviving relaunch and sleep. Preserve exact URL/query identity, current nonsensitive source admission and stale-result rejection; honor shorter/no-storage site directives. Provide cache clear/recovery without changing saved text, vault format, key profile or network trust. **Evidence:** `COPY_SAVER_RENDER_UI=1 ./scripts/swift.sh test --disable-xctest --filter 'websitePreview|renderWebsitePreviewCacheControls'` passes 26 tests with synthetic light/dark settings/error renders. `make verify` passes 146 Swift tests, 18 admission guards and distribution/toolchain checks. The unsigned universal Xcode app/widget Debug build from `docs/development.md` passes. Real sleep/network observation, keyboard/VoiceOver and clean-Mac acceptance remain independently pending; these checks do not establish them. UI-06 from PR #13 remains independent; the installed local build retains it and has not been replaced by this cache branch.

### Documentation maintenance

- [x] **DOC-01** Simplify public onboarding and archive dated planning/evidence while keeping app behavior, build tooling and security tests unchanged. Evidence: `make check` passes 60 project objects, 97 unique task IDs and 167 local links; whitespace checks pass. Baseline comparisons retain all 96 original IDs and every FUNC/SEC/REL state, with only the verified FLOW-01 closure and new DOC-01 item. Exact diff/hash checks confirm unchanged app, build, workflow, security-test/fixture, icon and demo-media paths; archived prose/evidence is preserved apart from link relocation/banners.

### Recent progress

- **2026-12-24, UI-06 release prerequisite:** Integrate develop `f22a03a` into PR #13 without rewriting its history, retaining Focus, menu bar status and preview-cache requirements and journals. Only the progress journal conflicted. Exact comparison of Sources/Tests/App/Widget/package/project/scripts/workflows matches local acceptance source `e70c34c`, whose 154-test suite passed. The current opt-in Focus regression/render command from UI-06 passes nine tests. Existing hosted cancellations were runner-acquisition/capacity failures; fresh CI must pass before the previously authorized develop merge. Native acceptance remains pending. Next: finish that CI/integration, then prepare the 0.1.7 beta from the combined reviewed source.

- **2026-12-23, UI-06 follow-up:** Center the generic copy confirmation on the display that held Focus, independently of the old panel position. Hide Library when presenting Focus and keep it hidden after dismissal, retaining window state and unsaved drafts for explicit reopening. Extend the native feedback fixture to check both center coordinates on every attached display; exercise actual Library → Focus → dismiss → reopen actions with a preview-only delegate and no capture/Keychain/shortcut setup. Anchor expiry to display time so a busy window transition does not extend feedback. The combined opt-in targeted command in UI-06 passes nine tests, `make verify` passes 135 Swift tests/18 guards/9 distribution/8 toolchain checks, and the documented universal unsigned native Debug app/widget build passes. User acceptance, VoiceOver and Space/full-screen checks remain pending. Next: update PR #13 against develop, install this committed test build and complete user acceptance.

- **2026-12-23, UI-06:** Route Focus row activation through validated selection and the existing copy-and-close flow. Add generic native confirmation after dismissal without saved content, focus stealing, input interception or motion, plus a VoiceOver announcement. Reject stale/filtered rows, repeated clicks and delayed actions across dismissal/reopen/lock/deactivation. Seven targeted regressions and `make verify` pass (134 Swift tests, 18 admission guards, 9 distribution and 8 toolchain checks). The opt-in `renderFocusCopyFeedback` fixture passes light/dark renders and nonactivation/click-through/expiry checks; both-architecture unsigned native Debug app/widget build passes using the command in [development](docs/development.md). Existing live keyboard/VoiceOver/Space/restoration acceptance gates remain open; the installed app and published release are unchanged. Next: review the focused fix against develop, then perform native interaction acceptance before a future release.

- **2026-12-23, UI-07 / PREVIEW-05:** PR #14 merged into develop at `be4f95d` after all Apple silicon/Intel and branch-policy checks passed. On a separate branch from that baseline, add a complete encrypted preview sidecar with 72-hour default reuse, exact URL keys, 64-entry/8 MiB payload bounds, fixed expiry, cancellation/source guards and clear controls. Honor response privacy directives and shorter freshness on page/image/redirect responses. Explicit deletes, history clears, sensitive saves and reset invalidate cache; retention eviction and metadata-only updates do not flush it. Document existing tracking/parser/DNS-rebinding risks without claiming malware screening. Validation: `make verify` passes 146 Swift tests, 18 admission guards and distribution/toolchain regressions; `make check` passes 60 project objects, 102 task IDs and 171 local links. The opt-in preview/cache renderer command above passes 26 tests with light/dark settings/error review, and the documented unsigned universal Xcode app/widget Debug build succeeds. Ciphertext replacements set restrictive permissions and backup exclusion before atomic rename, preserving the previous file if preparation fails. Real OS/network/keyboard/VoiceOver gates remain open. No cache installer was installed or published. Next: review and integrate PREVIEW-05 through a PR against develop; retain unmerged UI-06 in local acceptance builds.

- **2026-12-23, UI-07:** Implement the approved status icons with 8.5 pt badges and high-contrast dark glyphs. Observe the existing capture model through a noninteractive SwiftUI view inside the native status button, with no new polling, clipboard reads, stored state or permissions. Keep failure, permission, manual/legacy pause, cleanup review, stopped/locked and preview states honest; expose generic labels only. Focused model regressions, the five-test opt-in native/render command in UI-07, and `make verify` pass (132 Swift tests, 18 guards, 9 distribution and 8 toolchain checks). Native fixtures prove closed-menu pause/resume/permission/sleep transitions, generic tooltip/accessibility updates and native button hit routing; light/dark renders were inspected. Manual VoiceOver, wallpaper/contrast and user acceptance remain pending. Feature branch starts from current develop independently of PR #13; a separate local test integration retains PR #13 without adding it to the feature PR. Next: open the PR against develop, install the combined local test build and complete user acceptance.

- **2026-12-20, BETA-06:** Published [v0.1.6-beta.1](https://github.com/rafsuntaskin/copysaver/releases/tag/v0.1.6-beta.1), app/widget 0.1.6 (9), after explicit merge/release approval and green version/promotion PRs #10/#11. Rebuilt the exact main merge commit `de05ea7`; universal ad-hoc signatures, sandbox/hardened runtime, mounted-DMG layout, source archive, manifest and checksums pass. All 12 uploaded draft assets and subsequent anonymous public downloads verify against that source. Updated the live README pointer and prepared a documentation-only publication PR to carry main release ancestry back into develop. No stable/native acceptance gate changed. Next: clean-Mac installation/update and remaining native keyboard/VoiceOver/widget validation.

- **2026-12-20, BETA-05 / BETA-06:** Prepare 0.1.6 Beta 1 (9) after merged capture simplification PR #9. Preserve community identity, encrypted format, stopped preferences and the existing public release. `make check`, targeted capture regressions and `make verify` (127 Swift tests; 18 guards) pass. Candidate packaging will use this committed source; its audit evidence belongs in the version PR until final main promotion. Next: review the version PR against develop, then explicitly authorize the main promotion and final tag/draft; existing native/stable gates remain pending.

- **2026-12-18, CAPTURE-01:** Replace the separate History on/off control with one Pause Capture / Resume Capture action. Legacy off and paused choices remain stopped until explicit resume, which updates both stored flags together. Encryption/profile/clipboard admission boundaries stay intact. Targeted compatibility/save-failure regressions, `make verify` (127 Swift tests; 18 probe guards; distribution/toolchain checks), and synthetic light/dark capture fixtures pass. `make check` validates 98 task IDs and 166 local links. Existing native interaction/VoiceOver and release gates remain pending. Next: review the capture simplification PR against develop.

- **2026-12-10, DEMO-01 / DOC-01:** Embed the existing animated GIF directly in the README feature tour, replacing its static poster and removing the collapsed duplicate. Video, captions and transcript links remain available; media bytes and app/security tests are unchanged. `make check` passes 60 project objects, 97 unique task IDs and 166 local links; whitespace checks pass. Next: review/merge the same documentation PR against develop.

- **2026-12-10, DOC-01:** Replaced the long root planning log with current requirements and stable checklists; preserved the full snapshot and historical evidence under docs/archive. Added a documentation index and architecture map, clarified community versus protected build paths, moved product/design context under docs, and archived unselected design history. `make check`, link/ID/status comparisons, archive-preservation and unchanged-runtime/test/media checks pass. No app, build script, workflow or security test changed. Next: review/merge the documentation-only PR against develop; remaining native/release gates stay pending.

## Current product requirements

- macOS-first Swift 6, SwiftUI and targeted AppKit; target macOS 14+, Apple silicon and Intel where supported by the toolchain. No third-party runtime packages. Windows, sync, rich clipboard formats and encrypted export/import are outside v0.1.
- The three-column Library and compact globally accessible Focus panel share History/Snippets, selection, capture state and search. Default configurable shortcut is Option-Command-V. Arrows navigate without copying; clicking a result or pressing Return copies/closes; Command-C copies without closing; Escape dismisses; Open Library transfers context. Opening Focus hides Library while preserving its window state and unsaved draft; dismissing Focus leaves Library hidden until explicitly reopened. Successful copy-and-close shows a generic “Copied to clipboard” confirmation centered horizontally and vertically on the display that held Focus for 1.6 seconds without activating the app or intercepting input. Clipboard/authentication failure keeps Focus open without success feedback; a metadata-save failure keeps its warning visible. Delayed work cannot copy after dismissal or close a newly opened Focus presentation. Users paste with Command-V; no simulated paste or Accessibility permission.
- Named snippets support categories/templates, exact original text and sensitive concealment. They do not expire with history. Delete/clear/reset require the existing explicit admission and destructive-confirmation policies.
- New community libraries capture future plain-text copies automatically after OS approval and preserve saved pause choices. Offer only Pause Capture / Resume Capture in the menu bar, sidebar, settings and history empty state. Treat either legacy disabled or paused flag as Paused until explicit Resume Capture clears both stop flags atomically; opening, wake and unrelated settings edits never resume a stopped library. The menu bar shows a green power badge only when existing capture admission is ready, amber pause for stopped preferences/cleanup review, orange attention for permission/storage/library errors, and gray slashed clipboard for stopped/locked/sample states. Its 8.5 pt badges, neutral clipboard, generic tooltip/VoiceOver label and native menu behavior update even with the menu closed, without additional clipboard reads, polling, persisted state or permissions. Pause does not delete records or block manual retrieval/snippets. Startup/resume establishes a baseline without importing old clipboard content. Source attribution, exclusions and secret heuristics are best effort; polling can miss intermediate copies.
- Reject concealed/transient/generated types, self-writes, files/images, unsupported multiple items, empty text and oversized input. Preserve exact UTF-8 bytes without trimming/normalizing. Refresh exact duplicate history metadata; snippets remain independent. Never persist lookup hashes or queries in plaintext.
- Suspend stops read/write admission, invalidates work, clears decrypted presentation and owned sensitive clipboard content; community return events reopen automatically when permitted. Ordinary idle does not pause community capture. Explicit Hide and pause requires explicit reopening; protected compatibility builds start locked.
- Copy writes plain text with app/ownership and current-host-only markers; sensitive writes add concealment and an owned 30-second expiry. Never restore old clipboard data or deliberately erase a newer external copy. Ownership/check-clear races and suspension/crash timing limit cleanup guarantees. Report success only after a successful operation.

### Limits and search

| Policy | Contract |
| --- | --- |
| History | Default 1,000 items; selectable 100–5,000, including pins |
| Retention | Default 30 days; choices 1, 7, 30 or 90 days |
| Pins | Exempt from automatic age/count eviction; not explicit deletion |
| Snippets | At most 2,000; no automatic expiry/eviction |
| Text body | At most 256 KiB UTF-8; reject rather than truncate |
| Live encrypted payload budget | 128 MiB; physical SQLite/WAL size can exceed this temporarily |

Apply cleanup on capture, periodically while open and before presenting reopened history. Evict oldest unpinned history transactionally; never silently evict pins/snippets. Reject writes that cannot fit safely and stop capture on storage failure. Lower-limit changes require preview/confirmation and cannot silently invalidate pins. Search/sort use ephemeral open-session state; sensitive bodies are excluded. The [vault format](docs/vault-format.md), domain models and archived baseline retain exact field/serialization/retention contracts.

### Previews and interface

Classify bounded complete text into links, email, phone, JSON or code; Copy always uses original bytes. Sensitive bodies never enter classification, even when revealed. JSON/code rendering never executes content. Follow [product](docs/PRODUCT.md), [design](docs/DESIGN.md) and the [selected references](designs/README.md); keep native light/dark, keyboard, VoiceOver, contrast and reduced-motion requirements.

Website previews default on with an encrypted off toggle. Only the active Library's selected nonsensitive public HTTPS link may fetch metadata/one resized thumbnail. No Focus-row/sample/sensitive/hidden/disabled preview loading, web views, scripts, cookies, credentials, plaintext caches or persistent HTTP caches. The user-approved encrypted app cache below is the sole persistent preview exception. Keep ordinary TLS validation, redirect/destination/size/time/image bounds, ephemeral transport, closed-session plaintext clearing and late-result cancellation. Requests disclose IP and URL to page/image hosts; DNS checks are best effort. Exact bounds remain in the [baseline preview contract](docs/archive/spec-2026-12-10.md#431-content-previews) and production transport. Core capture/search/copy/storage works offline; no telemetry/account/cloud/automatic update polling.

Reuse complete URL/title/description/re-encoded-thumbnail/fetch-time payloads in an authenticated AES-256-GCM sidecar bound to vault/cache/version identity, using the already open vault key with fresh nonces. Do not change records or Keychain formats/profiles. Maximum 64 entries and 8 MiB encoded plaintext payload, with generic filenames and ciphertext-only atomic temporary files; never persist HTML, URL indexes, content hashes, cookies or credentials. Default reuse is 72 hours from fetch, never extended by a hit; shorter Cache-Control max-age/Age values apply and no-store/no-cache/private responses are not persisted. Page, accepted image and redirect policies all constrain lifetime. Cache hits need no network/DNS lookup and still require a current nonsensitive saved source in the active Library; check admission before network and after asynchronous cache/network/write steps. Lock/suspension cancels work, closes key access and clears decrypted presentation while ciphertext survives. Explicit delete/clear-history/sensitive-save/reset invalidates caches in the same vault actor boundary as the mutation. Expiry controls reuse, with old entries pruned on writes; disk/backups may retain ciphertext. Clear website preview cache removes only the optional file. Cache authentication/format/read/write failures preserve core records and the cache, fail the preview closed with a clear action, and never trigger plaintext or network-error fallbacks; primary vault integrity failures still conceal/lock the library. Site metadata is untrusted and no safety verdict is provided. Public-address checks remain best effort without connection-time IP pinning; native image decoding remains an attack surface.

The bundled small/medium widget is generic navigation only. It receives no clipboard/vault/key, saved text, item counts, user-derived URLs or snapshot metadata, and has no shared container or network entitlement. Gallery discovery and native navigation remain acceptance gates.

## 7. Security model

Encrypt complete record payloads before SQLite using CryptoKit AES-256-GCM, fresh nonces and authenticated vault/record/version identity. The key is separate from the database; no file-stored/hardcoded key, plaintext fallback, broad trusted-app list or silent profile migration. Keep titles/content/source metadata/queries/hashes out of logs, defaults, widgets and diagnostics. See [vault format](docs/vault-format.md) for the unchanged envelope/persistence contract.

The community profile uses the login Keychain with a caller-only ACL and trusts the open account/session. It does not promise app exclusivity against account compromise, device-only key protection, secure deletion, memory erasure or portable recovery. Sensitive conceals previews/search/accessibility and uses explicit reveal/edit without extra authentication inside an open community library. The protected compatibility profile retains data-protection Keychain, device-only/user-presence policies and fresh sensitive-action authentication. Keep separate production/development/profile identities and libraries.

Missing keys, authentication/decryption failure, corruption and unsupported versions preserve the existing library and fail closed. Never regenerate a key over an existing vault or automatically reset it. Keep sandbox/hardened runtime and minimal entitlements; only the parent app has preview networking. No sensitive state may cross a closed session boundary. Use synthetic fixtures for all testing.

There is no portable backup/recovery. Losing the Keychain key may make saved text unrecoverable. Copying intentionally exposes plaintext to the clipboard/destination app. OS approvals can recur after an ad-hoc update. Published DMGs are not Apple-notarized; follow supported first-run approval without disabling Gatekeeper or stripping quarantine. [SECURITY.md](SECURITY.md) describes private vulnerability reporting; [community/privacy notes](docs/COMMUNITY.txt) describe user-visible boundaries.

## Performance targets

Targets remain separate from measured acceptance: warm Focus p95 below 200 ms, representative 5,000-history/2,000-snippet search p95 below 100 ms, typical observed capture visible within 1 second, and idle CPU below 1% on reference Apple silicon hardware. Bound memory by input/storage limits and avoid blocking the main thread for full-vault indexing/decryption. See [recorded measurements](docs/performance.md) and the [baseline targets](docs/archive/spec-2026-12-10.md#11-performance-and-reliability-targets).

## 12. Verification and acceptance criteria

Native gates stay independent from core tests, source CI and fictional renders. Recorded protected-profile signed Keychain passes apply to their reference-Mac scenarios, not community app exclusivity or general release readiness. All original acceptance contracts and evidence are retained in the [baseline](docs/archive/spec-2026-12-10.md#12-verification-and-acceptance-criteria).

### Functional

- [ ] **FUNC-01** A fresh install can create a vault, enable capture, observe a new plain-text copy, search it, and copy it back without internet or Accessibility permission.
- [ ] **FUNC-02** Snippets survive relaunch, preserve exact text, and remain independent of history cleanup.
- [ ] **FUNC-03** Duplicate refresh, retention, pinned limits, maximum sizes, storage exhaustion, denied permissions, and failed clipboard writes have deterministic behavior.
- [ ] **FUNC-04** Manual pause survives lock/unlock and relaunch. Old clipboard content is not imported on startup/resume/unlock.
- [ ] **FUNC-05** CopySaver writes do not create history feedback loops or duplicate saved snippets into history.
- [ ] **FUNC-06** Shortcut, menu bar, login launch, and standard window behavior work on the minimum supported macOS and the latest stable release at test time.
- [ ] **FUNC-07** A user can record a global Focus Mode shortcut, use it from another app while the library is closed, navigate/search/copy, and return to that app. The binding survives restart; replacing it unregisters the old binding, and a failed replacement preserves the last working one. Test current-Space/display behavior and supported full-screen contexts.
- [ ] **FUNC-08** Focus mode and the full library share the same records, capture status, and vault lock state. Open Library carries the selected item across; locking conceals both surfaces immediately.
- [ ] **FUNC-09** Small/medium widgets can be added to Notification Center and the desktop. Their links reach Focus mode, History, or Snippets as specified, including a cold app launch and a locked vault. Cancellation leaves the vault locked; a widget action never copies data or silently enables capture.

### Security

- [ ] **SEC-01** Seed unique canary bodies, titles, categories, source identifiers, and settings. After CRUD, retention, crash recovery, migration, and checkpointing, inspect database/WAL/SHM, preferences, temporary files, app logs, and app-generated diagnostic artifacts for plaintext canaries.
- [x] **SEC-02** Decryption fails with the wrong key and after changing ciphertext, nonce, tag, record ID, vault ID, or authenticated version. Swapping encrypted row envelopes fails.
- [x] **SEC-03** Repeated updates of the same record use different nonces and ciphertext; test the actual encryption path and verify round trips with independent format fixtures.
- [ ] **SEC-04** A copied database cannot be opened by a fresh installation without its key. Missing-key handling preserves the original vault.
- [x] **SEC-05** Validate Keychain user-presence enforcement and app identity restrictions using signed builds, including a separately signed helper that must not retrieve the key. Debug-only tests are insufficient evidence.
- [ ] **SEC-06** Verify lock, sleep, fast user switching, idle timeout, and termination paths. Race delayed reads, commits, and searches against lock; no stale content may reappear or commit after Locked is published.
- [ ] **SEC-07** Community sensitive actions require no additional authentication in an open library, preserve concealed accessibility/search output, and reject stale actions after deactivation/hide. Protected-profile denied/cancelled authentication never reveals, edits, or copies sensitive bodies. Native VoiceOver validation remains required for both profiles.
- [ ] **SEC-08** Sensitive auto-clear does not overwrite a newer external clipboard item. Test timer expiry, sleep/wake, lock, and ownership-marker replacement.
- [ ] **SEC-09** Concealed/transient markers and excluded-app transitions prevent persistence in tested cases; document attribution limits and residual races.
- [ ] **SEC-10** Audit entitlements and observe runtime network activity: only authorized website/image preview requests occur, with none for sensitive/disabled/hidden content and no content-bearing diagnostics.
- [ ] **SEC-11** Inspect widget previews, timelines, snapshots, URLs, extension storage, and entitlements: no vault access, content, keys, or user-derived metadata. Test valid and malformed deep links while the app is stopped, locked, and unlocked; only valid navigation occurs and authentication remains enforced.

### Usability and release

- [ ] **REL-01** Keyboard-only and VoiceOver completion of setup, search/copy, snippet CRUD, locking/unlocking, and permission-error recovery.
- [ ] **REL-02** Readable light/dark/high-contrast states with no content leaked behind locked views.
- [ ] **REL-03** Clean-Mac DMG installation, signature/notarization verification, and launch without Gatekeeper bypass instructions.
- [ ] **REL-04** Contributor build/test instructions work from a clean checkout. CI runs core tests and builds the app; release validation additionally covers signed Keychain and real OS permission flows.
