# Architecture · 架构

*How Ink Realm is put together, and why it is put together that way.*

---

## The central idea

The whole system exists to answer one question: **what does today feel like?** The user
supplies a single percentage and a mood word. Everything downstream — a landscape, a
piece of music, a line of classical text — is derived from that.

整个系统只回答一个问题：**今天是什么感觉？** 用户提供一个百分比与一个心境词，
下游的一切——山水、音乐、古籍文句——皆由此推导。

This gives the architecture an unusual shape. There is very little data, almost no
persistence, and no CRUD to speak of. What there is instead is a **fan-out from one
scalar into three independent media**, and a set of renderers that turn parameters into
pixels and sound.

```
             ┌─────────────────────────────────────────┐
   P&L % ───▶│  ArtParams.fromPnl()  (lib/models/)     │
   + mood    └───────────────┬─────────────────────────┘
                             │
        ┌────────────────────┼────────────────────┐
        ▼                    ▼                    ▼
  InkLandscapePainter   GuqinEngine /       ZenCorpus category
  (visual)              AudioService        (dialogue)
  CustomPainter         pentatonic mode     classical text
```

None of the three knows the others exist. They agree because they read the same
parameters. Add a fourth medium — haptics, scent, whatever — and it plugs in the same way.

三者互不感知，之所以彼此一致，是因为读取同一组参数。若要加入第四种媒介，接法相同。

---

## Two halves that do not need each other

```
┌──────────────────────────────┐         ┌──────────────────────────────┐
│  Flutter client              │         │  Fastify backend             │
│                              │  HTTP   │                              │
│  • Riverpod state            │◀───────▶│  • Anonymous session         │
│  • CustomPainter rendering   │         │  • Art-param conversion      │
│  • Local corpus (offline)    │         │  • AI router → 4 providers   │
│  • Guqin playback            │         │  • Local corpus (fallback)   │
└──────────────────────────────┘         └──────────────────────────────┘
        ▲                                             │
        └── works standalone if the backend is gone ───┘
```

The client carries its own copy of the corpus and its own copy of the P&L → art-params
mapping. Lose the network and the journey still completes end to end; only live AI
dialogue is missing, replaced by corpus responses. This is not a degraded mode bolted
on afterwards — it is the default the network path improves upon.

客户端自带一份语料库与一份盈亏→艺术参数映射。断网时整段旅程依然可以走完，
仅缺少实时 AI 对话，由语料库回复替代。这不是事后加装的降级模式——
它是默认路径，网络只是对它的增强。

---

## Client

### State — Riverpod

All state lives in [`lib/services/providers.dart`](../lib/services/providers.dart).
The important ones:

| Provider | Type | Holds |
|---|---|---|
| `localeProvider` | `StateProvider<Locale>` | zh / en, seeded from the system locale |
| `pnlProvider` | `StateNotifierProvider` | The day's percentage and mood |
| `artParamsProvider` | `Provider` | Derived — recomputes when `pnlProvider` changes |
| `zenSessionProvider` | `StateNotifierProvider` | Session id, turn count, exhausted flag |
| `zenMessagesProvider` | `StateNotifierProvider` | The dialogue transcript |
| `journeyStageProvider` | `StateProvider<int>` | Which of the four phases is active |
| `inkGrindProgressProvider` | `StateProvider<double>` | Gateway grinding progress, 0–1 |

`artParamsProvider` is a plain derived `Provider`, not a notifier — the art parameters
are a pure function of the P&L and should never be settable independently. If you find
yourself wanting to set them directly, the thing you actually want is a different P&L.

`artParamsProvider` 是一个纯派生 `Provider` 而非 notifier——艺术参数是盈亏的纯函数，
不应可被独立赋值。若你想直接设置它，你真正想要的其实是另一个盈亏值。

> **Gotcha.** A `StateNotifier`'s `.state` setter is `@protected`. Mutating from
> outside the notifier will not compile. Expose an intent-named method instead —
> `setInitial()`, `markExhausted()`, `update()` — which is better API design anyway.
>
> **注意。** `StateNotifier` 的 `.state` setter 是 `@protected` 的，外部赋值无法通过编译。
> 请改为暴露语义化方法——`setInitial()`、`markExhausted()`、`update()`——这本身也是更好的 API 设计。

### Rendering — everything is a painter

There are no image assets behind the visuals and no animation runtime. Every visual in
the app is drawn at frame time by a `CustomPainter` in
[`lib/core/widgets/`](../lib/core/widgets/):

| Painter | Draws |
|---|---|
| `ink_landscape_painter.dart` | The generative mountain landscape from `ArtParams` |
| `ink_painter.dart` | `InkPoolPainter` (the gateway ink pool) and `SmokePainter` (the void dissolve) |
| `xuan_paper_painter.dart` | Xuan-paper grain and fibre texture |
| `ink_entity_painter.dart` | The living ink form that responds to touch |
| `five_elements_painter.dart` | The 五行 selector geometry |
| `ink_breathing_indicator.dart` | The breathing pacer |
| `breathing_button.dart` | The enso-circle button |

Two techniques carry most of the weight:

- **`MaskFilter.blur` for ink absorption.** Rather than simulating fluid dynamics, the
  ink diffusion is a blurred stroke whose sigma is driven by `inkDiffusion`. Cheap, and
  it reads correctly because paper absorption really is roughly a gaussian.
- **Velocity-derived stroke width.** In `_CalligraphyPainter`
  ([`void_screen.dart`](../lib/features/void_page/void_screen.dart)), the distance
  between consecutive pointer samples sets the width of that segment: fast strokes go
  thin and break into dry-brush (飞白), slow strokes pool and thicken. This is the
  single detail that makes the tracing feel like a brush rather than a pen.

### The journey

One directory per phase under [`lib/features/`](../lib/features/), each a screen:

```
splash/    4-phase boot: matrix → ink drop → enso → enter
home/      P&L input + mood selection
calming/   standalone breathing exercise (text drawn along a ridge line)
gateway/   入界 — thumb-driven ink grinding
realm/     化境 — the generative landscape
whisper/   对谈 — bounded dialogue with Buer
void_page/ 归零 — trace, dissolve, poster
```

The order is enforced and there is no skip affordance. That is a product decision, not
an oversight.

顺序是强制的，也没有跳过入口。这是产品决策，不是疏忽。

### Networking

[`api_service.dart`](../lib/services/api_service.dart) is a thin `http` client holding
a bearer token in memory. Every call is wrapped so a failure returns null rather than
throwing — the callers treat "no answer" as "use the local corpus", which is why the
offline path needs no special casing.

Base URL comes from a compile-time `String.fromEnvironment('API_BASE_URL')`, so
switching environments is a `--dart-define`, not a code edit:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

---

## Backend

### Shape

Fastify 5, ES modules, no build step. One route file per domain, registered with a
prefix in [`src/index.js`](../server/src/index.js):

```
/v1/auth       auth.js        anonymous session, settings, wipe
/v1/data       data.js        P&L ingestion, art-param conversion
/v1/zen        zen.js         dialogue, daily quote, SSE stream
/v1/media      media.js       audio params, calligraphy, poster, calming, archive
/v1/analytics  analytics.js   launch telemetry
/health                       liveness
```

**Storage is a `Map`.** Sessions, P&L, and dialogue state live in process memory; a
restart clears everything. For the MVP this is a deliberate trade — a product that
promises to hold nothing is easier to build honestly on a store that cannot hold
anything. It is also the first thing to replace if you take this to production at
scale. The only thing written to disk is the launch log, `server/logs/launches.jsonl`.

**存储就是一个 `Map`。** 会话、盈亏与对话状态都在进程内存中，重启即清空。
对 MVP 而言这是一个有意的取舍——一个承诺"什么都不留"的产品，
建立在一个"什么都留不住"的存储上反而更诚实。当然，若要规模化上生产，
这也是第一个该替换的东西。唯一落盘的是启动日志 `server/logs/launches.jsonl`。

### The AI router

[`src/services/ai-router.js`](../server/src/services/ai-router.js) is the most
interesting file on the server. It walks a configurable provider chain and stops at the
first one that answers:

```
AI_PROVIDER_ORDER=openai,gemini,grok,claude
                     │       │      │      │
                     ▼       ▼      ▼      ▼
          ┌──────────────────────────────────────┐
          │  each adapter: init(cfg) / generate  │
          │  providers/openai.js  gemini.js      │
          │  providers/claude.js  (grok reuses   │
          │                        the OpenAI    │
          │                        adapter)      │
          └──────────────────┬───────────────────┘
                             │  all missing or all failed
                             ▼
                  zen-master.js → data/corpus.js
                     (local classical corpus)
```

Two properties worth preserving if you extend it:

1. **A missing key is not an error, it is a skipped link.** Providers with blank keys
   are simply not registered. Running with zero keys is a supported configuration, not
   a broken one — the server logs `本地语料库` and carries on.
2. **The floor never fails.** The corpus is in-process, synchronous, and has an answer
   for every emotional category. There is no path where the user gets an error page
   instead of a reply.

Adding a provider means writing an adapter in `src/services/providers/` with the same
`init(config)` / `generate(...)` shape as the existing three, and registering it in the
switch in `initAIRouter()`.

### Dialogue

[`zen-master.js`](../server/src/services/zen-master.js) is the local response engine.
It classifies before it selects:

```
user message
    │
    ├── extreme-emotion keywords? ──▶ koan mode (forced calming interaction)
    │
    ├── greed keywords?  ──▶ category = greed
    ├── fear keywords?   ──▶ category = fear
    │
    └── otherwise ──▶ category from P&L
                        pnl > +5%  ──▶ cool-down     (道德经 Dao De Jing)
                        pnl < −5%  ──▶ emptiness     (金刚经 Diamond Sutra)
                        oscillating ─▶ stillness     (孙子兵法 Art of War)
```

The three source traditions are not decoration — they map onto three different problems:
Daoist texts for the grip of gain and loss (空性层), military strategy for the question
of advance and retreat (势能层), Zen for the immediate moment (当下层).

三种典籍来源不是装饰，它们对应三类不同的问题：道家处理"得失心"（空性层），
兵法处理"进退感"（势能层），禅宗处理"执行力"（当下层）。

The persona rules that constrain all of this are in [AI_PERSONA.md](AI_PERSONA.md), and
they are binding — read them before changing anything here.

### Deliberate latency

Every AI reply is held for **500–1000 ms** before being sent
([`zen.js`](../server/src/routes/zen.js)). This is not a rate limit or a cost control.
A reply that arrives instantly reads as a lookup; a reply that takes a beat reads as
consideration. Do not remove it, and do not compensate for it client-side.

每条 AI 回复在发出前都会被保留 **500–1000 毫秒**。这不是限流，也不是成本控制。
瞬时返回的回复读起来像查表，隔一拍返回的读起来像思量。请勿移除，也勿在客户端补偿它。

The ten-turn cap works the same way. It is not a quota — it is the product saying the
conversation should end while it is still worth having.

---

## Data flow, end to end

```
1.  Home        user enters P&L % + mood
                    │
2.                  ├──▶ POST /v1/data/pnl              (fire and forget)
                    └──▶ PnlNotifier.setInitial()
                              │
3.                            ▼
                        artParamsProvider  ── ArtParams.fromPnl()
                              │
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
4.  Gateway              GuqinEngine            ZenCorpus
    ink grinding         .playForPnl()          category selection
        │                (5 pieces, random
        ▼                 start offset,
5.  Realm                 2s fade-in)
    InkLandscapePainter
    (ruggedness, fog,
     diffusion)
        │
        ▼
6.  Whisper  ──▶ POST /v1/zen/chat ──▶ AI chain ─┐
                                                  ├──▶ wisdom card
             ◀── corpus fallback ─────────────────┘     (≤10 turns)
        │
        ▼
7.  Void     trace character → SmokePainter dissolve → poster
             (velocity-based       (particles)          composed
              stroke width)                              on-device
```

---

## Where to start reading

If you want to understand this codebase quickly, read these five files in order:

1. [`lib/models/art_params.dart`](../lib/models/art_params.dart) — the conversion the
   whole product hangs on. Small file, high leverage.
2. [`lib/services/providers.dart`](../lib/services/providers.dart) — the complete state
   graph in one screen.
3. [`lib/core/widgets/ink_landscape_painter.dart`](../lib/core/widgets/ink_landscape_painter.dart) —
   how parameters become a mountain.
4. [`server/src/services/ai-router.js`](../server/src/services/ai-router.js) — the
   provider chain and its floor.
5. [`lib/features/void_page/void_screen.dart`](../lib/features/void_page/void_screen.dart) —
   the calligraphy engine and the dissolve. The longest file, and the most fun.

---

## Related documents

- [API.md](API.md) — endpoint-by-endpoint reference
- [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) — colour, type, motion, haptics
- [AI_PERSONA.md](AI_PERSONA.md) — the rules governing Buer
- [ASSETS.md](ASSETS.md) — what media is missing and how to supply it
- [DEPLOYMENT.md](DEPLOYMENT.md) — running the backend in production
