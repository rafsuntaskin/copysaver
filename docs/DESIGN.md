# CopySaver design baseline

Source: approved concepts 1 and 2 in the [selected references](../designs/README.md) and [current requirements](../spec.md). This is a native SwiftUI/AppKit product, not a web interface.

## Scene and theme

Someone moving between work apps in a bright office uses a readable light library; the same person retrieving text in a dim evening workspace needs a quiet dark Focus panel. Follow the system appearance for both surfaces by default and offer explicit overrides. The mockups show equivalent structures in different appearances, not forced per-surface themes.

## Color and material

Restrained color strategy. Use semantic macOS window, content, separator, label, secondary-label, and accent colors so native appearance and contrast settings work. The user's selected system accent carries selection and primary actions. Approved menu bar status badges use semantic green, amber/gold and orange; stopped capture uses gray. Favor opaque surfaces, thin separators, and standard window/panel shadows. No decorative gradients, side stripes, or glass layers. Native semantic colors take precedence over inventing a separate fixed web palette.

## Typography

System font and SF Symbols. App title approximately 17 pt semibold; section title 18–20 pt; row/body 13–14 pt; metadata 11–12 pt. Text details may use the system monospaced font where preserving code/address formatting helps. Keep labels readable and support native accessibility scaling where applicable. No display font or rasterized UI text.

## Full window, concept 1

Three columns: approximately 210 pt navigation sidebar, 300–360 pt item list, and flexible text detail/editor. Start near 1040×680 pt and remain useful at smaller desktop widths through resizing and pane adaptation. Keep native traffic lights, search above the list, subdued source/time metadata, selected-row fill, and copy/save actions near the detail footer. History and Snippets use the same shell. Pinned is a history filter.

Keep the list title on its own line, followed by a full-width rounded native search field with explicit focus and Clear search. A small Recent/Results label and result count establish list context. Result rows use 32 pt symbol containers, 13 pt titles and 11 pt metadata, with approximately 62 pt library / 50 pt Focus row heights. Reuse the navigation hover/press/focus vocabulary; selection never scales or slides. Preview source context sits above the text, Pin/Edit and More actions sit in the header, and Copy stays at the lower trailing edge. Text views have transparent native backgrounds and reset their private editing state when the selected record changes.

## Focus mode, concept 2

A compact floating panel with search first, History/Snippets switch, optional pinned section, recent items, and a slim keyboard/action footer. No full sidebar or large preview pane. Opening Focus hides the Library window while preserving its state and unsaved draft; dismissing Focus keeps Library hidden until explicitly reopened. Focus search on opening; arrows navigate without copying; clicking a result or pressing Return copies and dismisses; Escape dismisses; Open Library transfers the current view/selection. Global shortcut configuration and full-screen/Space behavior require native integration validation.

Use the shared search field at a larger type size, compact single-line result titles, and understated keyboard hints. Distinguish Copy (Command-C, stays open) from Copy & close (Return or result activation); Library carries the current query and selection. After successful copy-and-close, show a small generic “Copied to clipboard” confirmation for 1.6 seconds at the horizontal and vertical center of the display that held Focus. It uses semantic colors, a checkmark and no motion, never receives saved content, cannot take focus or intercept input, and announces the same generic message to VoiceOver. Reopening Library/Focus or hiding the library clears it. Copy/authentication failures and metadata warnings remain in Focus; no success confirmation is shown for those failures. Result transitions stay immediate, with short background-only hover/press fades and no delayed search or animated list reordering.

## State and content rules

- Locked surfaces show no item names, counts, content, or previous queries.
- Empty states offer a useful action and do not seed a real vault with examples.
- A deliberate developer UI-preview mode may show synthetic records, with an unmistakable sample-data label and no clipboard/Keychain/vault access. It must never unlock a real vault or be a fallback for failed authentication.
- Sensitive bodies remain masked in previews and accessibility output. Community reveal/edit/copy requires no additional authentication; the protected profile retains its original authentication. Explicit reveal expires on deactivation or after 30 seconds.
- Focus mode is a launcher, not a Library destination. Clear its stored focus when opening/closing the panel, and draw keyboard outlines only in the actual hosting key window. Use an AppKit window-scoped key notification adapter rather than inferring key status from active appearance.
- Sidebar rows own their entire hit area. Only the active destination uses an accent selection fill; hover and press use quiet neutral fills. Keep text/icon positions stable, use a distinct keyboard focus outline, and fade state changes without scaling or sliding. Respect Reduce Motion and increased contrast.
- Show copy/save success only after the real operation succeeds. Controls for unavailable functionality must not pretend to work.
- Preserve dirty-draft warnings for normal navigation; lock clears drafts without waiting for confirmation.

## Craft and verification

Use live SwiftUI text, controls, lists, and SF Symbols for the approved visual ingredients; the mock PNGs are references only. The user-approved Layered C app icon is the only custom raster brand asset; content previews use native text/SF Symbols and, for nonsensitive website links, a fetched thumbnail stored only in the bounded encrypted preview cache and open-session presentation. Use short state transitions, respect reduced motion, and inspect the running native app at normal and compact sizes in light/dark appearance. Record pending checks rather than treating compilation or a generated screenshot as UX, accessibility, or security validation.

## Launcher widget

The approved generic launcher requirement is carried into native WidgetKit: small uses name/icon, a quiet Clipboard & snippets label, and Open Focus Mode; medium adds separate History/Snippets links. Use system widget margins, semantic foregrounds and SF Symbols. This is the same restrained utility direction, with no content thumbnails, status metrics, new imagery, or alternate visual theme. Actual system gallery rendering remains a native validation gate.

## App icon

Use the approved Layered C: graphite tile, cobalt outer C and silver inner C, subtly offset like saved copies. Source and native packaging notes are in the [icon reference](../designs/icons/README.md). The icon is bundled for Finder/Dock and used in the Library header; navigation retains semantic template symbols; the menu bar uses a native clipboard with the status treatment below.

## Menu bar capture status

Keep a recognizable native clipboard in a stable square menu bar slot. Capture on uses a green circular power badge, paused uses amber/gold pause bars, permission/storage/library failures use an orange exclamation badge, and stopped/locked/sample states use a gray slashed clipboard. The 8.5 pt badges are about 20% smaller than the approved preview's roughly 10.3 pt badge at menu bar size. Use dark graphite glyphs for contrast on the colored circles; the clipboard follows the menu bar's light/dark appearance. No blinking, per-copy animation, text counters or new setting.

Derive the indicator from existing capture admission, including legacy off, cleanup review, permission, storage and lifecycle state. Update while the menu is closed without a new polling timer, clipboard read or capture-state copy. Native click/keyboard menu behavior stays on the status button. Its tooltip and VoiceOver label include only CopySaver and a generic status, including “Capture on”; the decorative icon is hidden from accessibility. User/VoiceOver/menu wallpaper and contrast acceptance remain native validation gates.

## Content previews

Content type is a quiet aid to retrieval. Share type symbols and compact summaries in Library and Focus, retain snippet names, and keep full details in Library. A link uses one restrained preview surface with a bounded thumbnail, page title/description, actual host and explicit browser action; original saved text stays below. Load automatically only for the selected non-sensitive link in the active Library, with quiet loading and retry states and an encrypted off toggle. Contact previews use the same spacing. JSON and code offer a compact preview/original switch; no rich-text clipboard payload, decorative animation or embedded web view. Sensitive bodies never enter classification, even when explicitly revealed. All text copies route through the existing policy editor/output path.

## Preview cache controls

Keep the existing selected-link preview layout and literal text rendering. Privacy & Storage explains encrypted reuse for up to three days and offers Clear website preview cache, retaining saved text. Cache failure preserves the core library and encrypted cache, shows a quiet inline unavailable state with the same clear action, and does not silently refetch or fall back to plaintext storage. A clear action removes the optional cache; ordinary automatic loading may fetch again when an eligible link is selected. Never label a fresh/cached preview as verified or safe.
