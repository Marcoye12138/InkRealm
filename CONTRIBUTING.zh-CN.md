# 参与贡献 · 墨界

*[English](CONTRIBUTING.md)*

感谢你考虑参与贡献。本文说明如何搭建开发环境、我们看重什么样的改动，
以及本项目比一般项目更严格的几处约定。

---

## 动手之前

墨界是一款立场鲜明的产品。一个技术上干净、却与产品意图相悖的改动会被拒绝，
所以值得花一分钟理解这些意图：

- **应用是刻意慢的。** 0.5 秒的转场延迟、有限的对话轮次、不可跳过的四段式流程——
  这些都是特性，请不要把它们"优化"掉。
- **它不展示任何金融数据。** 没有图表，没有行情，没有盈亏历史。用户输入的那一个百分比，
  用过即放下。
- **它永不建议。** 见 [docs/AI_PERSONA.md](docs/AI_PERSONA.md)。

若你想提出触及以上原则的改动，请先开 Issue 说明意图，再动手写代码。

---

## 开发环境

```bash
# 后端
cd server
npm install
cp .env.example .env
npm run dev            # http://localhost:3000

# 应用（仓库根目录，另开一个终端）
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

**不需要任何 AI Provider Key。** 所有 Key 留空时，后端从本地语料库作答，
足以覆盖绝大部分开发场景。

部分媒体资源未随仓库分发，见 [docs/ASSETS.md](docs/ASSETS.md)。缺少它们应用照常运行。

---

## 提交 PR 之前

以下两条必须通过：

```bash
flutter analyze --no-fatal-infos
flutter test
```

请勿引入新的 error 或 warning。目前存在**一处已知的 info 级提示**——
[`lib/features/void_page/void_screen.dart`](lib/features/void_page/void_screen.dart)
中的 `use_build_context_synchronously`——CI 通过 `--no-fatal-infos` 容忍它。
欢迎提交清除该提示的 PR，但请不要再添新的。

后端改动请确认服务可启动、健康检查有响应：

```bash
cd server && npm run dev
curl http://localhost:3000/health
```

---

## 代码约定

**Dart / Flutter**

- Lint 规则来自 [`analysis_options.yaml`](analysis_options.yaml) 引入的 `flutter_lints`。
  零 analyzer 问题是底线，不是目标。
- 状态一律走 [`lib/services/providers.dart`](lib/services/providers.dart) 中的 Riverpod provider。
  注意 `StateNotifier` 的 `.state` setter 是 protected 的——请暴露语义化方法
  （`setInitial()`、`markExhausted()`），而不要从外部去够 `.state`。
- 视觉相关代码放在 `lib/core/widgets/` 下的 `CustomPainter` 中。凡是能画出来的，
  就不要引入图片资源或动画运行时依赖。
- `lib/features/` 下每个页面一个目录。

**JavaScript / Node**

- ES Module，Node 20+。无转译、无打包——写什么就跑什么。
- `server/src/routes/` 下每个 API 域一个文件。
- 新增 AI Provider 放在 `server/src/services/providers/`，实现与现有适配器一致的
  `init(config)` / `generate(...)` 结构，并在 `ai-router.js` 中注册。

**双语文案**

所有面向用户的字符串都放在
[`lib/core/constants/ink_strings.dart`](lib/core/constants/ink_strings.dart)，
以中英成对的访问器形式存在。只加一种语言的文案视为未完成——应用两种语言同时发布。

---

## 语料库贡献

欢迎扩充古籍语料库，这是最有价值的贡献之一。要求：

- 原文必须属于**公有领域**（中国古典典籍、近代以前的诗词）。请勿提交你不持有权利的现代译本。
- 每条需完整包含四个字段：`category`、`quote`、`source`，以及禅意解读——
  外加对应的英文译写。
- 需同时加入 [`server/src/data/corpus.js`](server/src/data/corpus.js) 与
  [`lib/services/zen_corpus.dart`](lib/services/zen_corpus.dart)，
  以保持离线兜底与后端一致。
- 撰写解读前请重读 [docs/AI_PERSONA.md](docs/AI_PERSONA.md) 中的四条人格规则，
  尤其是：不得使用金融术语。

---

## 提交信息与 Pull Request

请使用 Conventional Commits 前缀：

```
feat(realm): 为深亏山水增加雾气密度衰减
fix(server): provider 返回 429 时回退到语料库
docs(api): 补充 SSE 流式响应格式说明
```

在 PR 中说明改了什么、为什么。若是视觉改动，一张截图或一段短录屏胜过一整段文字。

---

## 报告缺陷

请使用 Issue 模板。报告中最常缺失的两项信息：

- 你输入的**盈亏数值与心境选择**——应用大量行为依此分支。
- 后端是否可达，以及当时处于 AI 模式还是本地语料库模式（服务启动时会打印）。

---

## 安全问题

请勿在公开 Issue 中报告安全问题，见 [SECURITY.md](SECURITY.md)。

---

## 行为准则

参与本项目须遵守[行为准则](CODE_OF_CONDUCT.md)。
