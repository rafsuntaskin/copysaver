# Contributing to CopySaver

Start with the [community development quickstart](docs/development.md). Use [the documentation index](docs/README.md) for architecture, design, release and advanced validation topics. Read the relevant current requirements in [spec.md](spec.md); the archived development journal is not required onboarding.

## Contribution workflow

1. Check the working tree and preserve unrelated changes.
2. Fetch the remote, fast-forward a clean local `develop`, and create a focused branch from it. Use `feat/`, `fix/`, `docs/`, `test/`, `refactor/` or `chore/` followed by a short lowercase hyphenated topic. Document stacked dependencies when necessary.
3. Keep one concern per change. Use Swift 6 concurrency boundaries, descriptive names and four-space indentation. Avoid new runtime dependencies without a concrete need and license/maintenance explanation.
4. Run relevant focused tests, then `make verify` for code changes. Documentation-only changes need `make check` and whitespace/link review. Record unavailable manual checks honestly.
5. Use a Conventional Commit subject such as `fix(clipboard): ignore app-owned writes`. Stage explicit paths and review the staged diff with `git diff --cached --check`.
6. Open a review PR explicitly targeting `develop`: `gh pr create --base develop`. Include the problem, resulting behavior, validation, remaining limits and relevant checklist IDs. Do not merge your own unreviewed work automatically. Remove feature branches only after their work is integrated and no longer needed.

`main` is reserved for explicitly authorized release promotions from this repository's `develop`. Release PRs use `--base main --head develop`, required CI/branch-policy checks and a merge commit that preserves tested ancestry. No direct/force pushes, deletion or protection bypass. See the [release procedure](docs/RELEASING.md). Urgent fixes still integrate through `develop` first.

## Scope and safety

- Keep the native Swift/macOS stack and approved Library/Focus layouts. Windows, sync, rich clipboard formats and encrypted export/import remain outside v0.1.
- Use fictional text and test-owned storage. Never attach real clipboard content, vaults, Keychain files or credentials to issues, PRs, logs or screenshots. Report vulnerabilities through [SECURITY.md](SECURITY.md).
- Preserve exact copied text, encryption before SQLite, missing-key/corruption preservation, profile isolation, minimal entitlements and session/race boundaries. Do not switch protection profiles or silently migrate data to repair an authentication error.
- Keep OS approval, signed Keychain isolation, lifecycle, VoiceOver, widget discovery and clean-install evidence separate from unit tests and renders. Never claim an unrun gate passed.
- Do not rewrite shared history, change global/system security settings, or publish/push without authorization. Preserve personal Xcode settings and production libraries.

## Requirements and evidence

Keep stable checklist IDs and update affected requirements, checkboxes and a concise progress entry in `spec.md` for requirement, implementation, test or milestone changes. `[x]` requires actual evidence; pending acceptance remains `[ ]`. Link commands/results or the relevant PR; avoid command transcripts. Keep historical evidence in the archive rather than copying it into new onboarding pages. Pure prose edits outside delivery scope need a progress entry only when they change the plan or contributor workflow.

## Issues and review

Use the bug-report form with synthetic reproduction steps, version/build and macOS/chip. Search existing issues before opening a new one. Small, coherent PRs are easiest to review. Follow the [design baseline](docs/DESIGN.md) for UI work and [repository agent guidance](AGENTS.md) when using a coding agent.

CopySaver uses the [MIT license](LICENSE). Contributors retain their attribution through Git history.
