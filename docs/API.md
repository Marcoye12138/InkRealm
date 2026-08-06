# API Reference · 接口文档

Base URL (development): `http://localhost:3000`
All request and response bodies are JSON unless noted.

开发环境基地址：`http://localhost:3000`。除特别说明外，请求与响应均为 JSON。

---

## Status-code semantics · 状态码语义

The backend keeps standard HTTP codes but gives them the product's own vocabulary in
the message body. Clients should branch on the numeric code, not the phrase.

后端沿用标准 HTTP 状态码，但在消息体中赋予其产品自身的语汇。客户端应依据数字码判断，
而非文案。

| Code | Message | Meaning |
|---|---|---|
| `200` | 圆满 (Consummate) | Success |
| `204` | — | Accepted, no body |
| `400` | varies | Malformed request |
| `401` | 未入界 (Not yet entered) | Missing or unknown token |
| `403` | 本轮对谈已圆满 | Dialogue turn limit reached |
| `500` | 妄念 (Delusion) | Server error |

---

## Authentication · 认证

Anonymous and device-derived. `POST /v1/auth/login` returns a UUID bearer token for a
device ID with no verification of any kind — it identifies a session, not a person.
Send it as `Authorization: Bearer <token>`.

匿名、基于设备。`POST /v1/auth/login` 为设备 ID 签发一个 UUID Bearer Token，
不做任何校验——它标识的是会话，而非个人。请以 `Authorization: Bearer <token>` 发送。

> Sessions live in memory. Restarting the server invalidates every token.
> 会话存于内存，服务重启后所有 Token 失效。

---

## `/v1/auth` — Session · 会话

### `POST /v1/auth/login`

Anonymous login. 匿名登录。

**Request**

```json
{ "deviceId": "a3f1c8e0-2b47-4d9a-8f31-6c0e5b2d7a94" }
```

**Response `200`**

```json
{ "token": "9e4b1d2a-7c53-4f80-b6a1-2d8e0f4c9b37", "message": "入界成功" }
```

`400` if `deviceId` is absent. / 缺少 `deviceId` 时返回 `400`。

---

### `GET /v1/auth/settings`

Read the session's UI preferences. Requires a token.
读取会话的界面偏好，需要 Token。

**Response `200`**

```json
{ "inkDensity": 0.7, "guqinVolume": 0.5, "hapticEnabled": true }
```

`401` if the token is unknown. / Token 无效时返回 `401`。

---

### `PATCH /v1/auth/settings`

Merge-update preferences. 合并更新偏好。

**Request** — any subset of the settings object.

```json
{ "guqinVolume": 0.3 }
```

**Response `200`**

```json
{ "message": "圆满", "settings": { "inkDensity": 0.7, "guqinVolume": 0.3, "hapticEnabled": true } }
```

---

### `DELETE /v1/auth/wipe`

"归零" — physically deletes the session. Not a soft flag; the entry is removed from the
store and cannot be recovered. Always returns `200`, whether or not the token existed.

"归零"——物理删除会话。不是软标记，条目从存储中移除且不可恢复。
无论 Token 是否存在，均返回 `200`。

```json
{ "message": "万象皆空" }
```

---

## `/v1/data` — P&L and art parameters · 盈亏与艺术参数

### `POST /v1/data/pnl`

Submit the day's result. Stored against the bearer token, or under `anonymous` if none
is sent.

提交当日结果。以 Bearer Token 为键存储；未携带 Token 时归入 `anonymous`。

**Request**

```json
{ "percentage": -8.5, "mood": "anxious", "date": "2026-08-06T21:30:00.000Z" }
```

`mood` and `date` are optional. `percentage` is required — `400` otherwise.
`mood` 与 `date` 可选，`percentage` 必填，否则返回 `400`。

**Response `200`**

```json
{ "message": "圆满", "percentage": -8.5 }
```

---

### `GET /v1/data/art-params`

The core conversion: one number → rendering parameters. Returns the neutral "still
lake" preset if no P&L has been submitted for this token.

核心转换：一个数字 → 渲染参数。若该 Token 尚未提交盈亏，返回中性的"平湖秋月"预设。

**Response `200`**

```json
{
  "ruggedness": 0.55,
  "inkDiffusion": 0.8,
  "toneMode": 0,
  "fogDensity": 0.68,
  "waveFrequency": 0.1
}
```

| Field | Range | Drives |
|---|---|---|
| `ruggedness` | 0–1 | Peak sharpness of the landscape / 山峦险峻度 |
| `inkDiffusion` | 0–1 | Blur radius of the ink absorption / 墨的洇散半径 |
| `toneMode` | 0–4 | Pentatonic mode 宫商角徵羽 / 五声调式 |
| `fogDensity` | 0–1 | Cloud and mist opacity / 云雾浓度 |
| `waveFrequency` | 0–1 | Water surface animation rate / 水面波动频率 |

**The three branches / 三种意象**

| Condition | Imagery | Character |
|---|---|---|
| `pnl > 5` | 奇峰劲松 Sheer peaks, hardy pines | High ruggedness, low diffusion, 羽 mode (cool — to counter elation) |
| `pnl < -5` | 深谷云雾 Deep valleys, heavy fog | High fog and diffusion, 宫 mode (grounding — to settle fear) |
| otherwise | 平湖秋月 Still lake, autumn moon | Low ruggedness, 角 mode (expansive) |

The client implements the same mapping in `lib/models/art_params.dart` so the visual
holds up with no network.
客户端在 `lib/models/art_params.dart` 中实现了同一套映射，因此断网时视觉依然成立。

---

## `/v1/zen` — Master Buer · 禅师不二

### `POST /v1/zen/chat`

The main dialogue endpoint. Every response is deliberately delayed by **0.5–1.0s** —
the "breathing delay". Do not remove it client-side.

主对话接口。每次响应都被刻意延迟 **0.5–1.0 秒**——即"呼吸延迟"。请勿在客户端绕过。

**Request**

```json
{
  "message": "今天亏了很多，睡不着",
  "pnl": -8.5,
  "mood": "anxious",
  "sessionId": "b7c3e91f-5a2d-4e68-9c04-1f8a6d3b2e50"
}
```

`message` is required (`400` otherwise). Omit `sessionId` on the first turn and the
server issues one — reuse it for the rest of the conversation.
`message` 必填，否则 `400`。首轮可省略 `sessionId`，服务端会签发一个，后续复用即可。

**Response `200`**

```json
{
  "original_cn": "上善若水，水善利万物而不争。",
  "source": "《道德经》",
  "poetic_en": "The highest good is like water — it benefits all and contends with none.",
  "sessionId": "b7c3e91f-5a2d-4e68-9c04-1f8a6d3b2e50",
  "turnCount": 3,
  "maxTurns": 10,
  "mode": "ai"
}
```

`mode` is `"ai"` when a provider answered, `"corpus"` when it fell back to the local
corpus, and `"koan"` when extreme-emotion keywords forced the calming interaction.

`mode` 为 `"ai"` 表示由模型作答，`"corpus"` 表示回退到本地语料库，
`"koan"` 表示极端情绪关键词触发了公案模式。

**Response `403`** — the ten-turn limit is reached. This is a product rule, not a quota.

```json
{ "error": "本轮对谈已圆满", "sessionId": "…", "turnCount": 10, "maxTurns": 10 }
```

---

### `GET /v1/zen/quote?pnl=<number>`

A single quote chosen for the emotional state implied by the P&L. No session needed.
按盈亏所隐含的情绪状态选取一句金句，无需会话。

**Response `200`**

```json
{
  "quote": "宠辱不惊，闲看庭前花开落。",
  "quoteEn": "Unmoved by favour or disgrace, watch the courtyard flowers bloom and fall.",
  "source": "《菜根谭》",
  "interpretation": "得失皆是庭前花事。",
  "interpretationEn": "Gain and loss are both just flowers in the courtyard."
}
```

---

### `GET /v1/zen/stream?message=<text>&pnl=<number>`

Server-Sent Events. Emits the reply one character at a time with an 80–120 ms gap, so
the text surfaces the way ink spreads on paper. Answers from the local corpus.

SSE 流式接口。以 80–120 毫秒的间隔逐字下发，令文字如墨在纸上洇开般浮现。由本地语料库作答。

```
data: {"char":"上","index":0}

data: {"char":"善","index":1}

data: [DONE]
```

> Shell note: quote the URL — `?` and `&` will otherwise be mangled by your shell.
> 命令行注意：请给 URL 加引号，否则 `?` 与 `&` 会被 shell 解释。

```bash
curl -N "http://localhost:3000/v1/zen/stream?message=hello&pnl=-3"
```

---

## `/v1/media` — Audio, poster, calming · 音频、海报、静心

### `GET /v1/media/audio?pnl=<number>`

Guqin parameters. MIDI-ready — the values describe the music, they do not produce it.
古琴参数。MIDI-ready——这些数值描述音乐，但不生成音频。

```json
{
  "toneMode": 0,
  "toneName": "宫",
  "bpm": 60,
  "velocity": 0.6,
  "midiParams": {
    "rootNote": 60,
    "scale": "pentatonic",
    "octaveRange": [3, 5],
    "reverbLevel": 0.7
  }
}
```

The mode is chosen to *counterbalance* the mood rather than echo it: a big gain gets
the cool 羽 mode to temper elation; a big loss gets the grounding 宫 mode.

调式的选择是为了*对冲*情绪而非附和它：大盈用清冷的羽调以抑亢奋，大亏用沉稳的宫调以安恐惧。

---

### `GET /v1/media/calligraphy`

A random character to trace, with its English gloss. 48 characters in the pool.
随机返回一个待临摹的汉字及其英文注脚，字库共 48 字。

```json
{ "character": "无", "english": "Non-being" }
```

---

### `POST /v1/media/poster`

Returns the poster *configuration*; the image itself is composed on-device.
返回海报*配置*，图像本身在客户端合成。

**Request**

```json
{ "character": "无", "quote": "宠辱不惊，闲看庭前花开落。", "date": "2026-08-06" }
```

**Response `200`**

```json
{
  "message": "圆满",
  "poster": {
    "character": "无",
    "quote": "宠辱不惊，闲看庭前花开落。",
    "date": "2026-08-06",
    "seal": "界",
    "slogan": "在数字的尽头，见本心。",
    "style": {
      "background": "#1A1A1B",
      "textColor": "#F2F0E9",
      "sealColor": "#9E2A2B",
      "goldAccent": "#C5A059"
    }
  }
}
```

---

### `GET /v1/media/calming?pnl=<number>`

One randomly chosen breathing set matched to the P&L category, sourced from
`server/calm.json`.

按盈亏分类随机选取一组呼吸引导内容，数据来自 `server/calm.json`。

```json
{
  "title": "见素抱朴",
  "subtitle": "少私寡欲 · 绝学无忧",
  "text": "见素抱朴，少私寡欲，绝学无忧…",
  "source": "《道德经》第十九/二十章 · 老子",
  "curveStyle": "deep_valley",
  "music": "puan_zhou"
}
```

`curveStyle` is one of `rise_then_fall`, `gentle_rise`, `stillness`, `dip_recover`,
`deep_valley` — it tells the client which ridge-line shape to draw the text along.

`curveStyle` 取值为上述五种之一，用于告知客户端将文字沿哪种山脊曲线排布。

---

### `GET /v1/media/archive`

Yearly review. **Returns fixed mock data in the MVP** — there is no persistence layer
behind it yet.

年度回顾。**MVP 阶段返回固定的模拟数据**——其背后尚无持久化层。

```json
{
  "totalSessions": 42,
  "flowMinutes": 1260,
  "balancedDays": 28,
  "favoriteQuote": "宠辱不惊，闲看庭前花开落。",
  "mostUsedCharacter": "定",
  "emotionJourney": [{ "month": "2025-01", "avgPnl": 2.3, "sessions": 8 }]
}
```

---

## `/v1/analytics` — Launch telemetry · 启动统计

### `POST /v1/analytics/launch`

Appends one line to `server/logs/launches.jsonl`. Returns `204` with no body.

向 `server/logs/launches.jsonl` 追加一行记录，返回 `204` 且无响应体。

**Request**

```json
{
  "platform": "ios",
  "osVersion": "18.2",
  "appVersion": "1.0.0",
  "locale": "zh-Hans",
  "timezone": "America/New_York"
}
```

> ⚠️ **This endpoint records the client IP address** (from `X-Forwarded-For` if
> present, otherwise the socket address) alongside the fields above. It is the only
> place in the system that stores anything traceable to a person. If you deploy this,
> it is your responsibility to disclose it in your privacy policy, or to remove the
> `ip` field from `server/src/routes/analytics.js`.
>
> ⚠️ **该接口会记录客户端 IP 地址**（优先取 `X-Forwarded-For`，否则取连接地址），
> 与上述字段一并写入。这是系统中唯一存储可追溯到个人的信息之处。
> 若你部署本服务，请在隐私政策中如实披露，或从
> `server/src/routes/analytics.js` 中移除 `ip` 字段。

---

### `GET /v1/analytics/stats`

Aggregate view of the launch log — total, today's count, platform split, and the 20
most recent records **including their IP addresses**.

启动日志的汇总视图——总数、今日数、平台分布，以及最近 20 条记录（**含 IP 地址**）。

> ⚠️ This endpoint is **unauthenticated**. Do not expose it publicly — restrict it at
> the reverse proxy, or add authentication before deploying.
>
> ⚠️ 该接口**无鉴权**。请勿公开暴露——应在反向代理层限制访问，或在部署前加上认证。

```json
{
  "total": 128,
  "todayCount": 7,
  "platforms": { "ios": 96, "android": 32 },
  "recentLaunches": [{ "ip": "203.0.113.42", "platform": "ios", "timestamp": "…" }]
}
```

---

## Known discrepancies · 已知不一致

Worth knowing before you wire something up:

- **`ApiConstants.settings` and `ApiConstants.wipe` point at `/v1/user/…`, but the
  server serves them under `/v1/auth/…`.** These two constants are currently declared
  and never called, so nothing is broken today — but fix the paths in
  `lib/core/constants/api_constants.dart` before you use them.
- **`/v1/media/archive` returns hard-coded mock data.** There is no store behind it.
- **`ApiConstants.zenStream`, `.audio`, `.poster`, `.archive` are declared but unused**
  by the current client. The endpoints exist and work; the client simply does not call
  them yet.

接入前值得知道的几点：

- **`ApiConstants.settings` 与 `ApiConstants.wipe` 指向 `/v1/user/…`，
  而服务端注册在 `/v1/auth/…` 下。** 这两个常量目前声明了但未被调用，所以当前不影响运行——
  但在使用它们之前，请先修正 `lib/core/constants/api_constants.dart` 中的路径。
- **`/v1/media/archive` 返回硬编码的模拟数据**，其背后没有任何存储。
- **`ApiConstants.zenStream`、`.audio`、`.poster`、`.archive` 已声明但当前客户端未调用。**
  这些接口本身可用，只是客户端尚未接入。

---

## `GET /health`

Unversioned health check, used by the CI smoke test and by pm2/nginx probes.
未加版本前缀的健康检查，供 CI 冒烟测试与 pm2/nginx 探活使用。

```json
{ "status": "圆满", "timestamp": "2026-08-06T21:30:00.000Z" }
```
