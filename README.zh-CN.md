<div align="center">

# 墨界 · Ink Realm

**在数字的尽头，见本心。**

*一个为终日浸在市场里的人准备的数字心灵结界。*

[![License: MIT](https://img.shields.io/badge/License-MIT-C5A059.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.9%2B-2F3E3F.svg?logo=flutter)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20%2B-2F3E3F.svg?logo=nodedotjs)](https://nodejs.org)
[![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android-1A1A1B.svg)](#)

[English](README.md) · [简体中文](README.zh-CN.md)

</div>

---

## 这是什么

收盘了，数字不再跳动，剩下的是一个带着一整天残留的人——赚钱时的贪、亏钱时的刺痛、
以及那种放不下的低频嗡鸣。

**墨界**是一款把这些残留转化为一幅画、一段琴音、一次简短对谈，然后让它散掉的移动应用。
这里没有持仓看板，没有信号推送，没有建议。你只输入一个数字——今天的盈亏百分比——
应用会把它渲染成一幅生成式水墨山水，配上相应的古琴曲，让你与名为**不二**的禅者交谈几句，
最后请你用手指临摹一个汉字，看它化为青烟。

四个阶段，依次进行，不可跳过：

| 阶段 | English | 发生了什么 |
|---|---|---|
| **入界** | The Gateway | 以拇指研墨，直到心绪沉定 |
| **化境** | The Realm | 盈亏化作山水——或奇峰劲松，或深谷云雾 |
| **对谈** | The Whisper | 与不二有限次数的对话（限制是刻意的） |
| **归零** | The Void | 临摹一字，化烟归零，海报可留可弃 |

<div align="center">

<img src="docs/screenshots/01-home.png" width="24%" alt="首页——输入当日盈亏与当下心境" />
<img src="docs/screenshots/02-calming.png" width="24%" alt="静心——呼吸引导绘制为古籍文字构成的山脊线" />
<img src="docs/screenshots/03-whisper.png" width="24%" alt="对谈——与禅师不二的对话" />
<img src="docs/screenshots/04-void.png" width="24%" alt="归零——临摹汉字生成的留念海报" />

<sub>首页 · 静心 · 对谈 · 归零</sub>

</div>

---

## 对开发者而言，值得一看的地方

这个仓库的大部分代码是渲染与状态，而非增删改查。如果你是为代码而来，以下几处最有意思：

- **视觉全部由 `CustomPainter` 绘制。** 没有 shader 插件，没有 Lottie，视觉部分不依赖任何图片资源。
  山峦、墨的洇散、化烟消散、宣纸纹理、五行选择器，全部在运行时绘制。
  见 [`lib/core/widgets/`](lib/core/widgets/)。
- **一个数字驱动三种媒介。** `ArtParams.fromPnl()` 把单一百分比映射为山水几何形态、
  五声音阶调式与语料库分类——视觉、听觉、对话三者彼此不感知，却始终一致。
  见 [`lib/models/art_params.dart`](lib/models/art_params.dart)。
- **速度感应的书法引擎。** 笔画宽度由指针速度推导——快则细而飞白，慢则墨聚而粗。
  见 [`lib/features/void_page/void_screen.dart`](lib/features/void_page/void_screen.dart) 中的 `_CalligraphyPainter`。
- **带优雅兜底的 Provider 链。** 后端按可配置顺序依次尝试 OpenAI → Gemini → Grok → Claude，
  若全部缺失或失败，则改用本地古籍语料库作答，而不是抛错。
  见 [`server/src/services/ai-router.js`](server/src/services/ai-router.js)。
- **客户端完全可以脱离后端运行。** 断网时应用回退到自带语料库。
  见 [`lib/services/zen_corpus.dart`](lib/services/zen_corpus.dart)。

---

## 快速开始

### 环境要求

- Flutter **3.9+**（Dart 3.9+）
- Node.js **20+**（推荐 22 LTS——服务端使用原生 `--env-file`）
- iOS 需 Xcode 15+，Android 需 SDK 34+

### 1. 后端

```bash
cd server
npm install
cp .env.example .env   # 必需：npm start 会传入 --env-file=.env
npm run dev
```

服务监听 `http://localhost:3000`，健康检查接口为 `GET /health`。

**运行它不需要任何 AI API Key。** 所有 Key 留空时，路由器会打印 `本地语料库` 模式，
从 [`server/src/data/corpus.js`](server/src/data/corpus.js) 取答。只有需要真实模型回复时，
才需要在 `.env` 中填入 Key。

### 2. 应用

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

不传 `--dart-define` 时，应用会指向
[`lib/core/constants/api_constants.dart`](lib/core/constants/api_constants.dart)
中的占位域名——正式发布前请改为你自己的部署地址。

### 3. 检查

```bash
flutter analyze --no-fatal-infos
flutter test
```

> **关于资源文件。** 已上架版本使用的古琴录音与书法展示字体**未随本仓库分发**——其授权不允许再分发。
> 应用会优雅降级：音频初始化静默失败，字体自动回退到系统字体。
> 如何自行补齐，见 **[docs/ASSETS.md](docs/ASSETS.md)**。

---

## 目录结构

```
ink-realm/
├── lib/                        Flutter 应用
│   ├── core/
│   │   ├── theme/              色彩系统 + Material 主题
│   │   ├── constants/          中英文案、API 路径
│   │   └── widgets/            CustomPainter 与公共组件
│   ├── features/               每个阶段一个目录
│   │   ├── splash/  home/  calming/
│   │   ├── gateway/  realm/  whisper/  void_page/
│   ├── models/                 盈亏数据、艺术参数、对话消息
│   └── services/               Provider、HTTP 客户端、语料库、音频
├── server/                     Fastify API 网关
│   └── src/
│       ├── routes/             按 API 域拆分
│       ├── services/           AI 路由 + Provider 适配 + 禅师引擎
│       └── data/               古籍语料库
├── buerPrompt.md               不二的系统提示词——运行期依赖，而非文档
├── android/  ios/              平台脚手架
├── assets/                     内置数据（媒体需自行提供）
├── docs/                       架构、接口、设计系统、人格设定
└── test/
```

> `buerPrompt.md` 置于根目录，是因为 `ai-router.js` 在启动时以硬编码相对路径读取它。
> 移动该文件会导致 AI 路径静默失效并回落到本地语料库。
> 详见 [docs/AI_PERSONA.md](docs/AI_PERSONA.md#the-system-prompt--系统提示词)。

---

## 文档

| 文档 | 内容 |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | 数据流、状态管理、渲染管线 |
| [docs/API.md](docs/API.md) | 全部接口、请求/响应结构、错误语义 |
| [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) | 色彩、字体、动效、触感 |
| [docs/AI_PERSONA.md](docs/AI_PERSONA.md) | 定义"不二"的规则——改对话前必读 |
| [docs/ASSETS.md](docs/ASSETS.md) | 缺哪些媒体资源、如何补齐 |
| [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) | nginx + pm2 部署后端 |

---

## 唯一的硬约束

如果你要改动对话系统，人格设定中有几条不是风格偏好，而是产品本身：

1. **禁用金融术语。** 永不出现"止损""持仓""止盈"。用**潮汐**代指趋势，**呼吸**代指波动，
   **执念**代指仓位。
2. **永不给出交易建议。** 被问及方向，不二以公案作答。
3. **永不道歉，永不自称 AI。** 不说"作为 AI……"，不说"抱歉……"。
4. **克制。** 中文回复控制在 50 字以内。以隐喻代替逻辑，以反问代替答案。

完整规范见 [docs/AI_PERSONA.md](docs/AI_PERSONA.md)。

---

## 隐私

应用被设计为尽可能少地留存数据。没有账号体系——登录是匿名的、基于设备的。
MVP 后端将会话保存在内存中，重启即遗忘。`DELETE /v1/auth/wipe`（"归零"）
是真实的立即删除，而非软标记。不保留任何盈亏历史。

需要如实说明的一个例外：`POST /v1/analytics/launch` 会将启动记录——平台、系统版本、
语言、时区**以及客户端 IP 地址**——写入 `server/logs/launches.jsonl`，
而 `GET /v1/analytics/stats` **无鉴权**即可读回。若你部署本后端，
请在隐私政策中如实披露并在反向代理层限制 `/stats` 访问，
或从 [`server/src/routes/analytics.js`](server/src/routes/analytics.js) 中移除 `ip` 字段。
详见 [docs/API.md](docs/API.md#v1analytics--launch-telemetry--启动统计)。

---

## 这是一个只读仓库

本仓库作为**参考资料发布，而非协作项目**。代码供阅读、研究、fork 与二次开发，
但由个人维护，不接受外部贡献。

- **Issue 已关闭**，本项目没有缺陷跟踪。
- **Pull Request 不会被评审或合并。** GitHub 不允许公开仓库拒绝 PR，
  因此你可以提交，但它会被直接关闭。
- **欢迎 Fork。** MIT 许可已赋予你所需的全部权利，
  沿着自己的方向发展这份代码——这才是本项目期望被使用的方式。

唯一的例外：若你发现**安全漏洞**，请按 [SECURITY.md](SECURITY.md) 的流程私下报告，
这类报告一定会被阅读。

---

## 许可证

[MIT](LICENSE) © Marcoye12138.

语料库中的古籍原文（《道德经》《金刚经》《孙子兵法》及唐宋诗词）属公有领域；
其英文译写、禅意解读与全部代码适用上述 MIT 许可。本仓库引用但未分发的第三方媒体
遵循其各自条款，详见 [docs/ASSETS.md](docs/ASSETS.md)。

---

<div align="center">
<sub>Beyond Numbers, Finding Self.</sub>
</div>
