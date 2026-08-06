# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

本项目的重要变更记录于此，格式遵循 Keep a Changelog，版本号遵循语义化版本。

---

## [Unreleased]

Nothing yet. 暂无。

---

## [1.0.0] — 2026-08-06

First public open-source release of the Ink Realm client and backend.
墨界客户端与后端的首个公开开源版本。

### Added — 新增

**The four-phase journey / 四段式旅程**

- **入界 Gateway** — thumb-driven ink-grinding interaction with light haptic feedback,
  gated on completion before the journey continues.
- **化境 Realm** — generative ink-wash landscape rendered entirely with `CustomPainter`,
  its geometry derived from the day's P&L: sheer peaks and pines for gains, deep valleys
  and fog for losses, still water for a flat day. Long-press parts the fog.
- **对谈 Whisper** — bounded dialogue with the Zen persona 不二 (Master Buer), rendered
  as glass-blur wisdom cards with vertical ghost-text and a vermilion seal.
- **归零 Void** — velocity-sensitive calligraphy tracing, smoke dissolve, and a
  shareable keepsake poster composed on-device.

**静心 Calming** — standalone breathing exercise that draws its guide curve as a ridge
line assembled from classical text.

**Rendering / 渲染**

- Ink diffusion, smoke dissolve, xuan-paper grain, ink entity, five-element selector,
  breathing enso button, and the generative landscape — all `CustomPainter`
  implementations with no image assets or animation-runtime dependencies.
- Four-phase boot animation: matrix → ink drop → enso → enter.

**Backend / 后端**

- Fastify API gateway with anonymous device-derived auth, P&L ingestion,
  art-parameter conversion, Zen dialogue (plain and SSE-streaming), guqin audio
  parameters, poster configuration, and a yearly archive endpoint.
- **AI router with a configurable provider chain** — OpenAI → Gemini → Grok → Claude
  by default, order set via `AI_PROVIDER_ORDER`, with per-provider adapters under
  `src/services/providers/`.
- **Local-corpus fallback.** With no keys configured, or when every provider fails,
  responses come from the bundled classical-text corpus instead of erroring.
- A 0.5–1.0s "breathing delay" before every AI response, and custom status-code
  semantics: 200 = 圆满, 401 = 未入界, 500 = 妄念.

**Offline and privacy / 离线与隐私**

- The client runs fully offline against its own bundled corpus when the backend is
  unreachable.
- `DELETE /v1/auth/wipe` performs an immediate, physical deletion of session state.
- No accounts, and no P&L history retained. The one exception is the launch-telemetry
  endpoint, which records the client IP — see [docs/API.md](docs/API.md) and the
  Privacy section of the README.

**Internationalisation / 国际化**

- Full Simplified Chinese and English throughout, auto-selected from the system
  locale, with all strings paired in `lib/core/constants/ink_strings.dart`.

**Design system / 设计系统**

- The 玄素黛金朱 palette — deliberately excluding the bright red/green of trading
  interfaces — plus the five ink gradations 浓/淡/青/灰/白.
- 0.5s deliberate transition damping and a haptic vocabulary across the journey.

### Notes for this release / 本次发布说明

- Guqin recordings, the calligraphic display typeface, and the app-icon artwork used by
  the published app are **not redistributed** in this repository for licensing reasons.
  The app degrades gracefully without them — see [docs/ASSETS.md](docs/ASSETS.md).
- All configuration values in this repository (API keys, keystore passwords, bundle
  identifiers, development team, backend host) are **randomized placeholders**, not the
  production values. Replace them with your own before building for release.
- The MVP backend stores sessions in memory; there is no database. A restart clears
  all state.

[Unreleased]: https://github.com/Marcoye12138/InkRealm/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/Marcoye12138/InkRealm/releases/tag/v1.0.0
