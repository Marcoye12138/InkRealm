# Deployment · 部署

Running the Ink Realm backend in production behind nginx and pm2.

在生产环境中以 nginx + pm2 运行墨界后端。

> Hostnames, paths, and credentials below are placeholders — replace
> `ink-realm-api.example.com` and `/var/www/ink-realm` with your own.
>
> 下文的域名、路径与凭据均为占位符，请将 `ink-realm-api.example.com`
> 与 `/var/www/ink-realm` 替换为你自己的取值。

---

## Target setup

| | |
|---|---|
| OS | Ubuntu 22.04 (any modern Linux works) |
| Runtime | Node.js 22 LTS — **20 is the minimum**, for native `--env-file` |
| Process manager | pm2 |
| Reverse proxy | nginx |
| App listen address | `0.0.0.0:3000` — **hardcoded** in `src/index.js` |
| Health check | `GET /health` |

The port is not configurable via environment variable. Change it in
[`server/src/index.js`](../server/src/index.js) or, better, leave it and let nginx map it.

端口未通过环境变量暴露。如需修改请直接改 `src/index.js`，或者更推荐的做法——
保持不变，由 nginx 做映射。

---

## 1. Node.js

```bash
node -v   # must be >= 20
npm -v
```

If you are below 20, upgrade before going further — `npm start` passes
`--env-file=.env`, which older versions do not understand.

---

## 2. Code

```bash
cd /var/www
git clone https://github.com/Marcoye12138/InkRealm.git ink-realm
cd /var/www/ink-realm/server
npm ci
```

`npm ci` rather than `npm install` — it installs exactly what `package-lock.json`
pins, which is what you want on a server.

---

## 3. Environment

The server reads `server/.env`. Because the start command uses `--env-file=.env`,
**the file must exist** or the process will not boot.

服务读取 `server/.env`。由于启动命令使用了 `--env-file=.env`，**该文件必须存在**，
否则进程无法启动。

```bash
cd /var/www/ink-realm/server
cp .env.example .env
vim .env
```

Then replace every placeholder value with your own:

```env
AI_PROVIDER_ORDER=openai,gemini,grok,claude

GEMINI_API_KEY=
OPENAI_API_KEY=
OPENAI_MODEL=gpt-4o-mini
GROK_API_KEY=
GROK_MODEL=grok-3-mini-fast
CLAUDE_API_KEY=
CLAUDE_MODEL=claude-sonnet-4-5-20250929
```

- `AI_PROVIDER_ORDER` is the fallback chain, tried left to right.
- A blank key means that provider is skipped, not that startup fails.
- **All keys blank is a valid production configuration.** The server answers from the
  local corpus and logs `本地语料库` on boot.

Lock the file down:

```bash
chmod 600 .env
```

> **Never commit a real key.** `.gitignore` excludes `.env`, but if one has ever been
> committed anywhere in history, rotate it — deleting the file does not un-leak the value.
>
> **切勿提交真实密钥。** `.gitignore` 已排除 `.env`，但若密钥曾出现在历史提交中，
> 请立即轮换——删除文件并不能收回已泄露的值。

---

## 4. pm2

```bash
cd /var/www/ink-realm/server
pm2 start npm --name ink-realm-server -- start
```

Day-to-day:

```bash
pm2 list
pm2 logs ink-realm-server
pm2 logs ink-realm-server --lines 100
pm2 restart ink-realm-server
pm2 stop ink-realm-server
pm2 delete ink-realm-server
```

Survive a reboot:

```bash
pm2 startup     # run the command it prints
pm2 save
```

---

## 5. nginx

```bash
sudo vim /etc/nginx/sites-available/ink-realm-api.example.com
```

```nginx
server {
    listen 80;
    server_name ink-realm-api.example.com;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;

        proxy_set_header Host              $host;
        proxy_set_header X-Real-IP         $remote_addr;
        proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        proxy_set_header Upgrade    $http_upgrade;
        proxy_set_header Connection "upgrade";

        # The SSE endpoint streams for a while — do not let the proxy cut it short.
        # SSE 接口会持续推送一段时间，不要让代理提前断开。
        proxy_read_timeout 300;
        proxy_send_timeout 300;
        proxy_buffering    off;
    }

    # Launch statistics are unauthenticated and include IP addresses.
    # 启动统计接口无鉴权且包含 IP 地址。
    location /v1/analytics/stats {
        allow 127.0.0.1;
        # allow <your office IP>;
        deny all;
        proxy_pass http://127.0.0.1:3000;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/ink-realm-api.example.com \
           /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

`proxy_buffering off` matters: with buffering on, nginx holds the SSE stream from
`/v1/zen/stream` and the character-by-character reveal arrives all at once.

`proxy_buffering off` 很重要：若开启缓冲，nginx 会把 `/v1/zen/stream` 的流攒起来，
逐字浮现的效果会变成一次性到达。

### HTTPS

Use certbot, then move the same `location` blocks into the `443` server block:

```bash
sudo certbot --nginx -d ink-realm-api.example.com
```

Note that `ios/Runner/Info.plist` currently sets `NSAllowsArbitraryLoads = true`, which
permits plaintext HTTP. Once your backend is on HTTPS, remove that exception before
submitting to the App Store — reviewers ask about it, and you no longer need it.

注意 `ios/Runner/Info.plist` 目前设置了 `NSAllowsArbitraryLoads = true`，允许明文 HTTP。
后端启用 HTTPS 后，请在提交 App Store 前移除该例外——审核会问到，而你也不再需要它。

---

## 6. Verify

```bash
# On the box
curl http://127.0.0.1:3000/health
# → {"status":"圆满","timestamp":"..."}

# Through nginx
curl https://ink-realm-api.example.com/health

# A real dialogue round-trip
curl -X POST https://ink-realm-api.example.com/v1/zen/chat \
  -H 'Content-Type: application/json' \
  -d '{"message":"今天很难","pnl":-8.5}'
```

Check the boot log to confirm which mode you are in:

```bash
pm2 logs ink-realm-server --lines 20
# 🧠 对话模式: AI 链 (openai → gemini)     ← providers registered
# 🧠 对话模式: 本地语料库                    ← corpus fallback
```

If you configured keys but still see 本地语料库, look one line up for:

```
❌ 无法读取 buerPrompt.md: ENOENT
```

That means `buerPrompt.md` is not at the repository root where `ai-router.js` expects
it. The AI path cannot initialise without it, no matter how many keys are set.

若你已配置 Key 却仍显示"本地语料库"，请看上一行是否有 `❌ 无法读取 buerPrompt.md`。
这表示 `buerPrompt.md` 不在 `ai-router.js` 期望的仓库根目录下——缺少它，
无论配置多少 Key，AI 路径都无法初始化。

---

## 7. Point the app at it

The base URL is a compile-time constant, so it is a build flag, not a runtime setting:

```bash
flutter build apk    --dart-define=API_BASE_URL=https://ink-realm-api.example.com
flutter build ipa    --dart-define=API_BASE_URL=https://ink-realm-api.example.com
```

Or change the `defaultValue` in
[`lib/core/constants/api_constants.dart`](../lib/core/constants/api_constants.dart).

---

## 8. Releasing an update

```bash
cd /var/www/ink-realm
git pull
cd server
npm ci
pm2 restart ink-realm-server

pm2 logs ink-realm-server --lines 50
curl http://127.0.0.1:3000/health
```

> **A restart clears all state.** Sessions, submitted P&L, and in-flight dialogues live
> in memory. Anyone mid-conversation will find their session gone. Deploy when it is
> quiet, or add a persistence layer first.
>
> **重启会清空全部状态。** 会话、已提交的盈亏与进行中的对话都在内存里。
> 正在对话的用户会发现会话消失。请在低峰期发布，或先加上持久化层。

---

## Troubleshooting · 故障排查

**The service will not start**

```bash
pm2 logs ink-realm-server
```

In order of likelihood: `server/.env` does not exist; Node is below 20; `npm ci` was
never run; a malformed value in `.env`.

**nginx returns 502**

nginx cannot reach port 3000. Work inward:

```bash
pm2 list
curl http://127.0.0.1:3000/health
sudo systemctl status nginx
```

If the direct curl fails, the problem is the app, not the proxy.

**`.env` changes have no effect**

`--env-file` reads once at boot. `pm2 restart ink-realm-server`.

**SSE arrives all at once instead of character by character**

`proxy_buffering off;` is missing from the nginx location block.

**Memory grows steadily**

Expected under sustained load — sessions accumulate in a `Map` and are only swept by
the 30-minute timer in `src/index.js`. For anything beyond MVP traffic, replace the
in-memory stores with Redis or a database.

内存持续增长在高负载下是预期行为——会话累积在 `Map` 中，仅由 `src/index.js`
的 30 分钟定时器清理。超出 MVP 量级的流量，请将内存存储替换为 Redis 或数据库。

---

## Pre-flight checklist · 发布检查清单

- [ ] Node.js ≥ 20 confirmed on the server
- [ ] `npm ci` run in `server/`
- [ ] `server/.env` exists, is `chmod 600`, and contains **your own** keys — no placeholder values
- [ ] pm2 process started and `pm2 save` run
- [ ] nginx proxies your domain to `127.0.0.1:3000` with `proxy_buffering off`
- [ ] `/v1/analytics/stats` restricted at the proxy, or the endpoint removed
- [ ] HTTPS in place, and `NSAllowsArbitraryLoads` removed from `Info.plist`
- [ ] `/health` answers through the public domain
- [ ] The app is built with `--dart-define=API_BASE_URL=` pointing at this deployment
- [ ] Privacy policy discloses the launch-telemetry IP logging, or the `ip` field is removed
