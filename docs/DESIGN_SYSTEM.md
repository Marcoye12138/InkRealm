# Design System · 设计系统

**Cyber-Ink Minimalism · 极简主义赛博水墨**

---

## The premise

Trading interfaces are loud. Red and green everywhere, numbers that flash, alerts that
demand. Ink Realm is what a person needs *after* that — so the design system starts by
deleting almost all of it.

The single most important rule: **there is no bright red and no bright green anywhere in
this product.** Not for gains, not for losses, not for success or error states. The
palette that signals profit and loss is precisely the palette this app exists to give
someone relief from.

最重要的一条规则：**本产品中不存在任何鲜红与鲜绿。** 无论盈亏、成败、对错皆然。
那套用于标示盈亏的配色，正是这个应用要让人从中脱身的东西。

---

## Colour · 色彩

### The five · 玄素黛金朱

| | Name | Hex | Dart | Used for |
|---|---|---|---|---|
| ⬛ | **玄** The Void | `#1A1A1B` | `InkColors.xuan` | The core background. Burnt-ink black, deep night, sober reason. Not pure `#000` — that reads as a void, and we want a surface. |
| ⬜ | **素** Raw Silk | `#F2F0E9` | `InkColors.su` | Primary text. Unsized xuan paper, snow on a far ridge. Deliberately not pure white, which is harsh against 玄 at night. |
| 🟩 | **黛** Deep Teal | `#2F3E3F` | `InkColors.dai` | Secondary UI. The shadow of distant mountains, stone under water. |
| 🟨 | **流金** Aura Gold | `#C5A059` | `InkColors.liujin` | Key interactive feedback — and *only* that. Gold leaf on a statue, last light. Its scarcity is what makes it register. |
| 🟥 | **朱砂** Vermilion | `#9E2A2B` | `InkColors.zhusha` | The digital seal, exclusively. Applied after the 归零 completes, nowhere else. Not an error colour. |

### Five gradations of ink · 墨分五色

The classical principle that a single ink, diluted, yields a full range:

| Name | Hex | Dart |
|---|---|---|
| 浓墨 Dense | `#0D0D0D` | `InkColors.moNong` |
| 淡墨 Light | `#3A3A3C` | `InkColors.moDan` |
| 青墨 Blue-black | `#5A5A5C` | `InkColors.moQing` |
| 灰墨 Grey | `#8E8E93` | `InkColors.moHui` |
| 白墨 Pale | `#D1D1D6` | `InkColors.moBai` |

Use these for depth in the landscape and for hierarchy in dense UI, rather than
introducing opacity variants of 素.

### Poster palette · 海报专用

The keepsake poster inverts the app — dark ink on pale paper, because it is meant to
look like something printed rather than something displayed.

| Name | Hex | Dart |
|---|---|---|
| Paper | `#F4F2EB` | `InkColors.posterPaper` |
| Ink | `#181819` | `InkColors.posterInk` |
| Seal | `#972728` | `InkColors.posterZhu` |

### Overlays

| Purpose | Hex | Dart |
|---|---|---|
| Modal scrim | `#CC1A1A1B` | `InkColors.xuanOverlay` |
| Hairline / divider | `#33F2F0E9` | `InkColors.suOverlay` |

---

## Typography · 字体

Defined in [`lib/core/theme/ink_theme.dart`](../lib/core/theme/ink_theme.dart).

| Role | Face | Weight | Notes |
|---|---|---|---|
| Display / headings (Latin) | **Cormorant Garamond** | Light (300) | Via `google_fonts`. Generous letter-spacing — 2px at 48pt, tapering to 1px at 28pt. |
| Body (CJK + Latin) | **Noto Sans SC** | ExtraLight (200) | Line height 1.8 at 16pt, 1.6 at 14pt. The looseness is the point. |
| Calligraphic display | **ShouJin (瘦金体)** | — | Optional; **not distributed with this repository**. See [ASSETS.md](ASSETS.md). Falls back to the system face. |

Two habits carry the aesthetic more than the typeface choice does:

- **Letter-spaced Latin small caps** for interface labels — `E N T E R`, `R E S E T`,
  `D I S S O L V E`. Applied in the string constants, not in a style.
- **Extremely light weights.** Nothing in this app is bold. If something needs emphasis,
  give it space or gold, not weight.

---

## Motion · 动效

### The 0.5s rule

**Every transition carries a deliberate 0.5s delay.** This is the ink-on-paper damping
model: ink does not arrive, it soaks in. An interface that responds instantly is an
interface that is hurrying you.

**每一次转场都带有刻意的 0.5 秒延迟。** 这是"墨落纸上"的阻尼模型：墨不是抵达，而是洇入。
即时响应的界面，是在催促你。

This is the rule most likely to be "fixed" by a well-meaning contributor. Please do not.

### Named motions

| Motion | Duration | Curve |
|---|---|---|
| Transition damping | 500 ms | `easeInOutCubic` |
| Ink diffusion bloom | 800–1200 ms | `easeOut`, blur sigma driven by `inkDiffusion` |
| Guqin fade-in | 2000 ms | linear, on playback start |
| Guqin fade-out | 2000 ms | linear, before stop |
| SSE character reveal | 80–120 ms per char | randomised gap, so it breathes |
| AI breathing delay | 500–1000 ms | server-side, before the response is sent |

---

## Haptics · 触感

Via `haptic_feedback`. The vocabulary is small on purpose:

| Event | Intensity |
|---|---|
| Ink drop | Heavy impact |
| 归零 reset | Heavy impact |
| Ink grinding (continuous) | Light impact, repeated |
| Selection (mood, element) | Selection click |

Heavy impact is reserved for the two moments that mark a threshold — entering and
letting go. Using it elsewhere devalues both.

---

## Components · 组件

| Component | File | Notes |
|---|---|---|
| Breathing button | [`breathing_button.dart`](../lib/core/widgets/breathing_button.dart) | An enso (円相) circle that pulses at rest. The primary CTA. |
| Wisdom card | [`wisdom_card.dart`](../lib/core/widgets/wisdom_card.dart) | Glass-blur surface, vertical ghost-text of the Chinese source behind the English, vermilion seal bottom-right. |
| Bilingual message | [`bilingual_zen_message.dart`](../lib/core/widgets/bilingual_zen_message.dart) | Paired CN/EN rendering with independent emphasis. |
| Vertical text | [`vertical_text.dart`](../lib/core/widgets/vertical_text.dart) | Traditional top-to-bottom CJK layout. |
| Five-elements selector | [`five_elements_selector.dart`](../lib/core/widgets/five_elements_selector.dart) | 五行 input, drawn not composed. |
| Breathing indicator | [`ink_breathing_indicator.dart`](../lib/core/widgets/ink_breathing_indicator.dart) | The 吸 / 呼 pacer. |

---

## Iconography and imagery · 图形

There is no icon set, and there are no illustrations. Every mark in the app is drawn at
runtime by a `CustomPainter`. If a new visual element seems to need an image asset, that
is usually a sign it can be reduced to geometry — which will also make it respond to
`ArtParams` for free.

应用中没有图标集，也没有插画。每一处图形都由 `CustomPainter` 在运行时绘制。
若某个新视觉元素似乎需要图片资源，通常说明它可以被化约为几何——
而这样做还能让它免费地响应 `ArtParams`。

---

## Bilingual text · 双语

All user-facing strings live in
[`lib/core/constants/ink_strings.dart`](../lib/core/constants/ink_strings.dart) as
paired accessors taking a `BuildContext`:

```dart
static String slogan(BuildContext c) =>
    isChinese(c) ? '在数字的尽头，见本心。' : 'Beyond Numbers, Finding Self.';
```

Two conventions worth following:

- **The two languages are not translations of each other.** They are two renderings of
  the same intent. `归 零` becomes `R E S E T`, not "Return to Zero" — the English is
  allowed to be its own thing.
- **Some strings are deliberately empty in one language.** `gatewayZh()` returns `''`
  in English because the English UI shows only `The Gateway`, with no Chinese
  subheading. An empty return is a design decision, not a missing translation.

**两种语言并非互为翻译**，而是同一意图的两种呈现。`归 零` 对应 `R E S E T`，
而非 "Return to Zero"——英文有权成为它自己。部分字符串在某一语言下刻意返回空字符串，
这是设计决策，而非缺失的翻译。

---

## Writing for Buer

The persona has its own document, and its rules override anything here:
[AI_PERSONA.md](AI_PERSONA.md).
