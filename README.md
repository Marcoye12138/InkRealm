<div align="center">

# 墨界 · Ink Realm

**Beyond Numbers, Finding Self.**

*A digital spiritual sanctuary for people who spend their days inside markets.*

[![License: MIT](https://img.shields.io/badge/License-MIT-C5A059.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.9%2B-2F3E3F.svg?logo=flutter)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20%2B-2F3E3F.svg?logo=nodedotjs)](https://nodejs.org)
[![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android-1A1A1B.svg)](#)

[English](README.md) · [简体中文](README.zh-CN.md)

</div>

---

## What it is

The market closes. The numbers stop moving. What is left is a person carrying the
residue of the day — the greed of a good run, the sting of a bad one, the low hum of
not being able to put it down.

**Ink Realm** is a mobile app that turns that residue into an image, a sound, and a
short conversation, and then dissolves it. There is no portfolio tracker here, no
signal feed, no advice. You enter one number — how your day went, as a percentage —
and the app renders it as a generative Chinese ink-wash landscape, scores it with a
guqin piece, lets you exchange a few lines with a Zen persona named **不二 (Buer)**,
and finally asks you to trace a single character with your finger and watch it turn
to smoke.

Four phases, in order, no shortcuts:

| Phase | 中文 | What happens |
|---|---|---|
| **The Gateway** | 入界 | Grind ink with your thumb until the mind settles |
| **The Realm** | 化境 | Your P&L becomes a landscape — sheer peaks or deep valleys |
| **The Whisper** | 对谈 | A bounded dialogue with Buer (limited turns, by design) |
| **The Void** | 归零 | Trace a character, dissolve it, keep the poster or let it go |

<div align="center">

<img src="docs/screenshots/01-home.png" width="24%" alt="Home — enter today's P&L and current mood" />
<img src="docs/screenshots/02-calming.png" width="24%" alt="Calming — breathing exercise drawn as a ridge line of classical text" />
<img src="docs/screenshots/03-whisper.png" width="24%" alt="Whisper — dialogue with Master Buer" />
<img src="docs/screenshots/04-void.png" width="24%" alt="The Void — traced character rendered as a keepsake poster" />

<sub>Home · Calming · Whisper · The Void</sub>

</div>

---

## Why it might interest you as a developer

Most of this repository is rendering and state, not CRUD. If you came for the code
rather than the philosophy, the interesting parts are:

- **Everything is a `CustomPainter`.** No shader plugins, no Lottie, no image assets
  for the visuals. The mountains, the ink diffusion, the smoke dissolve, the paper
  grain, the five-element selector — all drawn at runtime.
  See [`lib/core/widgets/`](lib/core/widgets/).
- **One number drives three media.** `ArtParams.fromPnl()` maps a single percentage
  onto landscape geometry, a pentatonic mode, and a corpus category — so the visual,
  the audio, and the dialogue all agree without any of them knowing about each other.
  See [`lib/models/art_params.dart`](lib/models/art_params.dart).
- **A velocity-sensitive calligraphy engine.** Stroke width is derived from pointer
  speed — fast strokes go thin and dry-brushed, slow strokes pool and thicken.
  See `_CalligraphyPainter` in [`lib/features/void_page/void_screen.dart`](lib/features/void_page/void_screen.dart).
- **A provider chain with a graceful floor.** The backend tries OpenAI → Gemini →
  Grok → Claude in a configurable order, and if every one of them is missing or
  failing, it answers from a local classical-text corpus instead of erroring.
  See [`server/src/services/ai-router.js`](server/src/services/ai-router.js).
- **The client works with no backend at all.** Lose the network and the app falls
  back to its own bundled corpus. See [`lib/services/zen_corpus.dart`](lib/services/zen_corpus.dart).

---

## Quick start

### Requirements

- Flutter **3.9+** (Dart 3.9+)
- Node.js **20+** (22 LTS recommended — the server uses native `--env-file`)
- Xcode 15+ for iOS, or Android SDK 34+ for Android

### 1. Backend

```bash
cd server
npm install
cp .env.example .env   # required: npm start passes --env-file=.env
npm run dev
```

The server listens on `http://localhost:3000`. Health check: `GET /health`.

You do **not** need any AI API key to run it. With every key blank the router logs
`本地语料库` (local corpus) mode and serves responses from
[`server/src/data/corpus.js`](server/src/data/corpus.js). Add keys to `.env` only
when you want live model responses.

### 2. App

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

Without the `--dart-define`, the app targets the placeholder host in
[`lib/core/constants/api_constants.dart`](lib/core/constants/api_constants.dart) —
change it to your own deployment before shipping.

### 3. Checks

```bash
flutter analyze --no-fatal-infos
flutter test
```

> **Note on assets.** The guqin recordings and the calligraphic display font used by
> the published app are **not redistributed in this repository** — their licences do
> not permit it. The app degrades gracefully: audio init fails silently, and the font
> falls back to the system face. See **[docs/ASSETS.md](docs/ASSETS.md)** to supply
> your own.

---

## Repository layout

```
ink-realm/
├── lib/                        Flutter app
│   ├── core/
│   │   ├── theme/              Colour system + Material theme
│   │   ├── constants/          Bilingual strings, API paths
│   │   └── widgets/            CustomPainters + shared components
│   ├── features/               One directory per phase of the journey
│   │   ├── splash/  home/  calming/
│   │   ├── gateway/  realm/  whisper/  void_page/
│   ├── models/                 P&L, art params, chat message
│   └── services/               Providers, HTTP client, corpus, audio
├── server/                     Fastify API gateway
│   └── src/
│       ├── routes/             One file per API domain
│       ├── services/           AI router + provider adapters + persona engine
│       └── data/               Classical-text corpus
├── buerPrompt.md               Buer's system prompt — a runtime dependency, not a doc
├── android/  ios/              Platform scaffolding
├── assets/                     Bundled data (media is user-supplied)
├── docs/                       Architecture, API, design system, persona
└── test/
```

> `buerPrompt.md` sits at the root because `ai-router.js` reads it from a hardcoded
> relative path at boot. Move it and the AI path silently disables itself, falling back
> to the local corpus. See [docs/AI_PERSONA.md](docs/AI_PERSONA.md#the-system-prompt--系统提示词).

---

## Documentation

| Document | Contents |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Data flow, state management, rendering pipeline |
| [docs/API.md](docs/API.md) | Every endpoint, request/response shapes, error semantics |
| [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) | Colours, type, motion, haptics |
| [docs/AI_PERSONA.md](docs/AI_PERSONA.md) | The rules that define Buer — read before touching dialogue |
| [docs/ASSETS.md](docs/ASSETS.md) | Which media is missing and how to supply it |
| [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) | Deploying the backend behind nginx + pm2 |

---

## The one hard constraint

If you contribute to the dialogue system, the persona has rules that are not
stylistic preferences — they are the product:

1. **No financial vocabulary.** Never "stop-loss", "position", "take-profit". Say
   *tides* for trends, *breath* for volatility, *obsession* for a position.
2. **No trading advice, ever.** Asked for a call, Buer answers with a koan.
3. **Never apologise, never self-identify as an AI.** No "As an AI…", no "Sorry…".
4. **Brevity.** Under 50 characters in Chinese. Metaphor over logic, question over answer.

The full specification is in [docs/AI_PERSONA.md](docs/AI_PERSONA.md).

---

## Privacy

The app is built to hold as little as possible. There are no accounts — login is
anonymous and device-derived. The MVP backend keeps sessions in memory, so a restart
forgets everything. `DELETE /v1/auth/wipe` ("归零") is a real, immediate deletion, not
a soft flag. No P&L history is retained.

One honest exception: `POST /v1/analytics/launch` writes a launch record — platform,
OS version, locale, timezone **and the client IP address** — to
`server/logs/launches.jsonl`, and `GET /v1/analytics/stats` reads it back
**without authentication**. If you deploy this backend, either disclose that in your
privacy policy and restrict `/stats` at the reverse proxy, or drop the `ip` field from
[`server/src/routes/analytics.js`](server/src/routes/analytics.js). See
[docs/API.md](docs/API.md#v1analytics--launch-telemetry--启动统计).

---

## A read-only repository

This repository is published as a **reference, not a collaborative project**. The code
is here to read, study, fork, and build on — but it is maintained by one person, and
outside contributions are not accepted.

- **Issues are disabled.** There is no bug tracker.
- **Pull requests will not be reviewed or merged.** GitHub does not allow a public
  repository to refuse them, so you can open one, but it will be closed unread.
- **Forking is welcome.** The MIT licence gives you everything you need to take this
  code in your own direction. That is the intended way to build on it.

The one exception: if you find a **security vulnerability**, please report it privately
following [SECURITY.md](SECURITY.md). That will be read.

---

## License

[MIT](LICENSE) © Marcoye12138.

The classical quotations in the corpus (*Dao De Jing*, *Diamond Sutra*, *The Art of
War*, Tang and Song poetry) are public-domain source texts; the English renderings,
the Zen interpretations, and all code are covered by the MIT licence above. Third-party
media referenced but not distributed here is governed by its own terms — see
[docs/ASSETS.md](docs/ASSETS.md).

---

<div align="center">
<sub>在数字的尽头，见本心。</sub>
</div>
