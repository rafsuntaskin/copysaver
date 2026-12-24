# Product

This context records the approved specification and concepts 1/2 selected by the user. It does not reopen product discovery or replace the delivery checklist in [spec.md](../spec.md).

## Register

product

## Users

People working across macOS apps throughout the day who need to recover recently copied text and reuse named addresses, signatures, and other snippets. They need quick keyboard access during another task and a larger library when organizing saved information.

## Product Purpose

Make local text retrieval quick and understandable while encrypting stored content. No account, server or telemetry. Core text workflows work offline; automatic selected-link preview misses contact websites and image hosts, with an encrypted disable preference and a bounded encrypted cache reused for up to three days. A cached preview is not a safety verdict; sensitive, hidden and disabled contexts cannot load it. Community builds automatically open their login-Keychain-backed vault and capture new copies after OS approval. Pause Capture persists until Resume Capture; legacy History off appears as Paused. Sleep purges state and wake resumes the saved capture preference. Sensitive conceals previews and search results without requiring authentication inside an open community library. Earlier protected builds remain separate. Windows is a later effort.

## Brand Personality

Calm, precise, familiar. The interface should feel like a focused native macOS utility. Use direct copy and explicit states; never imply security or capture behavior that has not been established.

## Anti-references

Decorative dashboards, card grids, neon accents, ornamental glass, oversized headings, and cloud/account-first onboarding. Concept 3 is unselected. A widget is a generic launcher, not a place to display saved text.

## Design Principles

- Return users to their task quickly: search, select, copy, dismiss.
- Keep behavior honest: Locked, Paused, permission errors, and developer previews are explicit. The menu bar reflects actual capture availability even with Library closed, using the approved smaller green power, amber pause, orange attention and gray stopped indicators.
- Make native controls familiar and preserve keyboard/VoiceOver use.
- Preserve the selected full-window and Focus-panel structures.
- Keep content local and sensitive bodies concealed until an explicit reveal or edit. Community builds trust the logged-in user; the protected profile retains authentication.

## Accessibility & Inclusion

Keyboard-only workflows, VoiceOver, increased contrast, reduced motion, resizable windows, and native light/dark appearance are requirements. Never rely on color alone or expose masked bodies through accessibility text. Detailed validation remains tracked separately in [spec.md](../spec.md).
