# Assets · 资源文件

**Short version:** the app builds and runs with nothing in this document done. Audio
fails silently, the display font falls back to the system face, and the launcher icon
stays at the Flutter default. Everything below is optional polish.

**一句话：** 不做本文任何一步，应用也能正常构建与运行。音频静默失败，
展示字体回退到系统字体，启动图标保持 Flutter 默认。以下全部是可选的完善项。

---

## Why these files are not in the repository

The published app uses guqin recordings, a calligraphic typeface, and icon artwork whose
licences permit use in the shipped application but **not redistribution as part of an
open-source repository**. Rather than ship them under an unclear licence or misrepresent
what MIT covers, they are omitted and the code is written to survive their absence.

已上架版本使用的古琴录音、书法字体与图标图形，其授权允许用于成品应用，
但**不允许作为开源仓库的一部分再分发**。与其在授权不清的情况下随附它们、
或错误地宣称 MIT 覆盖了它们，不如将其省略，并让代码在缺失时依然工作。

---

## What is missing

| Path | What it is | Without it |
|---|---|---|
| `assets/audio/*.mp3` | Five guqin pieces | `GuqinEngine.init()` catches the load failure and the journey runs silent |
| `assets/audio/motifs/**/*.wav` | Short motif stings by P&L category | Not played |
| `assets/fonts/ShouJin.ttf` | 瘦金体 calligraphic display face | Text using `fontFamily: 'ShouJin'` renders in the system font |
| `assets/images/app_icon.png` | 1024×1024 launcher source | `flutter_launcher_icons` has nothing to generate from |

What **is** in the repository: `assets/data/calm.json` and `server/calm.json` — the
breathing-exercise content, which is the project's own work.

---

## 1. Guqin audio · 古琴音频

[`lib/services/guqin_engine.dart`](../lib/services/guqin_engine.dart) maps five
traditional pieces onto P&L categories. Each is preloaded at launch, started from a
random offset (excluding the final 60 seconds), looped, and faded in over 2 seconds.

| P&L | Category key | Expected filename | Piece |
|---|---|---|---|
| > +5% | `bigWin` | `assets/audio/meihua_sannong.mp3` | 梅花三弄 *Three Variations on Plum Blossom* |
| 0 to +5% | `smallWin` | `assets/audio/liushui.mp3` | 流水 *Flowing Water* |
| = 0 | `flat` | `assets/audio/pingsha_luoyan.mp3` | 平沙落雁 *Wild Geese on the Sandbank* |
| −10% to 0 | `smallLoss` | `assets/audio/yangguan_sandie.mp3` | 阳关三叠 *Three Refrains on Yangguan* |
| < −10% | `bigLoss` | `assets/audio/puan_zhou.mp3` | 普庵咒 *Puan Mantra* |

**Sourcing.** These are classical compositions in the public domain, but **a recording
is a separate copyright** held by the performer and the label. You need recordings you
are licensed to use. Options:

- Commission or record your own performance.
- License from a rights holder.
- Use a CC0 / public-domain recording — verify the licence covers the *recording*, not
  only the composition.

Drop the files in with exactly the filenames above, or edit `_categoryToFile` in
`guqin_engine.dart` to match what you have.

古琴曲本身属公有领域，但**录音是独立的著作权**，归演奏者与出版方所有。
你需要自己有权使用的录音：自行录制、向权利人授权，或使用 CC0 录音
（请确认授权覆盖的是*录音*，而不仅是曲目）。

### Motif stings

`assets/audio/motifs/<category>/<category>_motif_NN.wav` — short phrases for
`smallWin` (9), `smallLoss` (5), and `flat` (5) in the original build. Same licensing
considerations apply. Optional; the app does not require them.

---

## 2. Calligraphic font · 书法字体

The published app uses **瘦金体 (Shoujin / "Slender Gold")**, the distinctive script
attributed to Emperor Huizong of Song. It appears in three places:

- [`wisdom_card.dart`](../lib/core/widgets/wisdom_card.dart) — the vertical ghost-text
  behind the English rendering
- [`void_screen.dart`](../lib/features/void_page/void_screen.dart) — the traced
  character on the poster, and the character prompt

**The script is historical; a digital typeface of it is not.** Modern 瘦金体 fonts are
copyrighted works with their own licences, several of which prohibit redistribution.
Source one you are licensed to redistribute or embed, then:

1. Place it at `assets/fonts/ShouJin.ttf`
2. Uncomment the `fonts:` block at the bottom of [`pubspec.yaml`](../pubspec.yaml)
3. `flutter pub get`

Without step 2 the family is simply undeclared and Flutter falls back — no error, no
crash, just a less distinctive character.

字体的*书体*是历史的，但*字库*不是。现代瘦金体字库是有著作权的作品，
多数授权禁止再分发。请自行获取你有权嵌入的字库，放至 `assets/fonts/ShouJin.ttf`，
再取消 `pubspec.yaml` 底部 `fonts:` 段落的注释。

### Latin and CJK body faces

These need no action — **Cormorant Garamond** and **Noto Sans SC** are both SIL Open
Font Licence and are fetched at build time by the `google_fonts` package.

> Note: `ios/Runner/Info.plist` lists `CormorantGaramond-Italic.ttf` and
> `NotoSerifSC-Light.otf` under `UIAppFonts`. Those entries are vestigial — the fonts
> actually come through `google_fonts`, and the bundle does not contain those files.
> Harmless, but do not be misled by them.

---

## 3. Launcher icon · 应用图标

[`pubspec.yaml`](../pubspec.yaml) points `flutter_launcher_icons` at
`assets/images/app_icon.png`. Supply a 1024×1024 PNG there and run:

```bash
dart run flutter_launcher_icons
```

The adaptive-icon background is pinned to `#1A1A1B` (玄), which is what makes the mark
sit correctly on Android.

The generated icons already present under `android/app/src/main/res/mipmap-*/` and
`ios/Runner/Assets.xcassets/AppIcon.appiconset/` are the project's own artwork and are
included — regenerating overwrites them.

---

## Verifying your setup

```bash
flutter pub get
flutter analyze          # should be zero issues either way
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

With audio present you should hear a 2-second fade-in shortly after entering 化境.
Silence there means the files were not found or not decodable — check the filenames
against `_categoryToFile`, since `GuqinEngine.init()` swallows the error by design.

音频就位后，进入化境不久应能听到 2 秒淡入。若是静默，说明文件未找到或无法解码——
请对照 `_categoryToFile` 检查文件名，因为 `GuqinEngine.init()` 按设计会吞掉该错误。

---

## Licensing reminder

Anything you add under `assets/` is yours to clear. `.gitignore` excludes `*.mp3`,
`*.wav`, `*.ttf`, `*.otf`, and `assets/images/*.png` precisely so that a licensed asset
does not get committed by accident. If you are building a fork you intend to publish,
confirm your rights before removing those ignore rules.

你在 `assets/` 下添加的任何内容，授权由你自行确认。`.gitignore` 排除了上述扩展名，
正是为了避免有授权限制的资源被误提交。若你打算发布分支版本，
在删除这些忽略规则前请先确认权利。
