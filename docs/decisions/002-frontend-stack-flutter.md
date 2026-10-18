# ADR-002: Frontend stack – Flutter

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** Technical (D1)
- **Feature / Phase:** Phase 0 – Foundations

## Context

One frontend must target iOS, Android and Web, pass store review, and have a strong visual identity from the MVP onwards. The developer is backend-focused, so the agent owns frontend quality. The core screens are custom-drawn: a commit graph (GitKraken-style) and side-by-side diffs.

## Decision

**Flutter 3 (Dart)**, built from one codebase in `app/` (`com.gastrogit` org, package `gastrogit`).

| Concern | Choice |
| --- | --- |
| State | Riverpod |
| Navigation | go_router (deep links / web URLs such as `/oscar/carbonara/commits/<hash>`) |
| Networking | Dio + client generated from `/api/openapi.yaml` |
| Models | freezed + json_serializable |
| Design system | Custom theme over Material 3 + own component library (Phase 3, gate G4) |
| Graph and diff | `CustomPainter`-based widgets |
| i18n | ARB / `flutter_localizations`, Spanish + English from day one |
| Quality | `flutter analyze` (strict casts/inference/raw types), widget and golden tests |

In Phase 0 the app is only a placeholder screen plus a smoke test. The shell (theme, routing, l10n, API client) is built in Phase 3, after the brand identity is approved. CI uses the **stable** channel.

## Alternatives considered

- **React Native / Expo:** large ecosystem and web skills transfer, but rendering differs between platforms and complex custom drawing (graph, diff) is harder to get pixel-consistent.
- **Native (Swift + Kotlin) plus a separate web app:** three codebases, not feasible for this team.

## Consequences

- One codebase and consistent rendering, so golden tests are meaningful.
- Flutter web is canvas-rendered: SEO for public recipe pages is weak. If SEO becomes important (Phase 10 discovery), a lightweight server-rendered public page may be needed. Recorded as a future consideration.
