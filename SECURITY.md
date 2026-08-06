# Security Policy · 安全策略

> **Maintainer note / 维护者注意**
> Replace `<YOUR-GITHUB-ORG>/<YOUR-REPO>` and `security@example.com` below with the
> real repository path and contact address before publishing.
> 发布前请将下文的 `<YOUR-GITHUB-ORG>/<YOUR-REPO>` 与 `security@example.com`
> 替换为真实仓库路径与联系邮箱。

---

## Supported versions

| Version | Supported |
|---|---|
| 1.0.x | ✅ |
| < 1.0 | ❌ |

## Reporting a vulnerability

**Please do not open a public issue for a security problem.**

Preferred: use GitHub's private reporting at
`https://github.com/<YOUR-GITHUB-ORG>/<YOUR-REPO>/security/advisories/new`.

Alternative: email `security@example.com`.

Please include:

- What the issue is and where in the code it lives
- Steps to reproduce, or a proof of concept
- What an attacker could achieve with it
- Any suggested fix

You can expect an acknowledgement within **72 hours** and an assessment within
**7 days**. If the report is valid we will keep you updated through to a fix, and
credit you in the release notes unless you would rather not be named.

## Scope

**In scope**

- The Flutter client under `lib/`
- The Fastify backend under `server/`
- Build and deployment configuration in this repository

**Out of scope**

- Vulnerabilities in third-party AI providers (report those to the provider)
- The placeholder credentials in `.env.example` and `key.properties.example` — these
  are deliberately fake values, not leaked secrets
- Denial of service achieved purely by request volume against your own deployment

## Notes on this codebase

Two things worth knowing before you assess it:

- **The MVP backend stores sessions in memory.** There is no database and no
  persistence layer. A restart clears all state. This is by design for the MVP, but it
  means the current session store has no eviction guarantees beyond the 30-minute
  cleanup timer in `src/index.js` — memory growth under load is a legitimate finding.
- **Authentication is anonymous and device-derived.** `POST /v1/auth/login` issues a
  UUID bearer token for a device ID with no verification. This is intentional for a
  product that deliberately holds no personal data, but do not build features on top
  of it that assume the token proves identity.

## Handling secrets

Never commit real credentials. The repository's `.gitignore` excludes `.env`,
`key.properties`, and `*.jks`/`*.keystore`, but the ultimate check is yours. If you
believe a real secret has been committed at any point in history, report it privately
using the process above rather than opening a pull request that deletes it — the value
still needs rotating.
