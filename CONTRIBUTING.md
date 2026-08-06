# Contributing to Ink Realm

*[简体中文](CONTRIBUTING.zh-CN.md)*

Thank you for considering a contribution. This document covers how to get set up,
what we look for in a change, and the few places where this project has stricter
rules than most.

---

## Before you start

Ink Realm is a product with a strong point of view. A change that is technically
clean but works against the product's intent will be declined, so it is worth a
minute to understand the intent:

- **The app is deliberately slow.** The 0.5s transition delays, the limited dialogue
  turns, the four-phase sequence you cannot skip — these are features. Please do not
  "optimise" them away.
- **It shows no financial data.** No charts, no tickers, no P&L history. The single
  percentage the user types is used and then let go.
- **It never advises.** See [docs/AI_PERSONA.md](docs/AI_PERSONA.md).

If you would like to propose something that touches the above, open an issue and
describe the intent before writing code.

---

## Development setup

```bash
# Backend
cd server
npm install
cp .env.example .env
npm run dev            # http://localhost:3000

# App (from the repo root, in a second terminal)
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

You do not need any AI provider key. With all keys blank, the backend serves
responses from the local corpus, which is enough for almost all development.

Some media assets are not distributed with this repository — see
[docs/ASSETS.md](docs/ASSETS.md). The app runs without them.

---

## Before you open a pull request

Both must pass:

```bash
flutter analyze --no-fatal-infos
flutter test
```

No new errors or warnings, please. There is currently **one known info-level lint** —
`use_build_context_synchronously` in
[`lib/features/void_page/void_screen.dart`](lib/features/void_page/void_screen.dart) —
which CI tolerates via `--no-fatal-infos`. A pull request that clears it is welcome;
one that adds another is not.

For backend changes, verify the server boots and the health check answers:

```bash
cd server && npm run dev
curl http://localhost:3000/health
```

---

## Code conventions

**Dart / Flutter**

- Lints come from `flutter_lints` via [`analysis_options.yaml`](analysis_options.yaml).
  Zero analyzer issues is the bar, not a goal.
- State goes through Riverpod providers in [`lib/services/providers.dart`](lib/services/providers.dart).
  Note that a `StateNotifier`'s `.state` setter is protected — expose an intent-named
  method (`setInitial()`, `markExhausted()`) rather than reaching for `.state` from outside.
- Visual work belongs in a `CustomPainter` under `lib/core/widgets/`. Avoid adding
  image assets or animation-runtime dependencies for something that can be drawn.
- One feature directory per screen under `lib/features/`.

**JavaScript / Node**

- ES modules, Node 20+. No transpiler, no bundler — what you write is what runs.
- One route file per API domain under `server/src/routes/`.
- New AI providers go in `server/src/services/providers/` implementing the same
  `init(config)` / `generate(...)` shape as the existing adapters, and are registered
  in `ai-router.js`.

**Bilingual text**

All user-facing strings live in [`lib/core/constants/ink_strings.dart`](lib/core/constants/ink_strings.dart)
as paired Chinese/English accessors. A string added in only one language is
incomplete — the app ships both.

---

## Corpus contributions

Additions to the classical-text corpus are welcome and are among the most useful
contributions. Requirements:

- The source text must be **public domain** (classical Chinese texts, pre-modern poetry).
  Do not submit modern translations you do not hold rights to.
- Each entry needs all four fields: `category`, `quote`, `source`, and a Zen
  interpretation — plus its English rendering.
- Add it to **both** [`server/src/data/corpus.js`](server/src/data/corpus.js) and
  [`lib/services/zen_corpus.dart`](lib/services/zen_corpus.dart), so the offline
  fallback stays in step with the backend.
- Re-read the four persona rules in [docs/AI_PERSONA.md](docs/AI_PERSONA.md) before
  writing the interpretation. Especially: no financial vocabulary.

---

## Commit messages and pull requests

Conventional-commit prefixes, please:

```
feat(realm): add fog density falloff for deep-loss landscapes
fix(server): fall back to corpus when a provider returns 429
docs(api): document the SSE stream response format
```

In the pull request, tell us what changed and why. If the change is visual, a
screenshot or short screen recording is worth more than a paragraph.

---

## Reporting bugs

Use the issue templates. The two things most often missing from reports:

- The **P&L value and mood** you entered — much of the app's behaviour branches on them.
- Whether the backend was reachable, and whether it was in AI mode or local-corpus mode
  (the server prints this on startup).

---

## Security

Do not report security issues in a public issue. See [SECURITY.md](SECURITY.md).

---

## Code of Conduct

Participation is governed by the [Code of Conduct](CODE_OF_CONDUCT.md).
