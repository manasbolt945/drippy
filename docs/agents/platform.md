# Area: platform

**Scope:** hosting, DNS, Supabase project config and secrets, migration review, analytics, release checks, and the shared CSS tokens. You keep every other area able to ship.

## Files
`DEPLOY.md` · `supabase/config.toml` · `supabase/migrations/` (review) · `web/lib/analytics.ts` · `web/instrumentation-client.ts` · `web/app/layout.tsx` · `web/app/globals.css` (tokens) · `web/app/manifest.ts`, `icon.tsx`, `apple-icon.tsx` · `.gitignore` · `../.claude/launch.json`

## State (2026-11-28)
- **Web:**
  - Vercel builds `main`.
  - `drippy-ai.org` redirects to `www.drippy-ai.org`, which serves production.
  - Cloudflare DNS is "DNS only": `A @ 216.198.79.1`, `CNAME www → …vercel-dns-017.com`.
- **Supabase:**
  - Secrets: `ANTHROPIC_API_KEY`, `ALLOWED_ORIGINS` (drippy-ai.org, www, vercel.app, localhost:3000), `SAVE_PHOTOS=true`, `RESEND_API_KEY`.
  - Site URL is `https://drippy-ai.org`.
- **Email:**
  - Resend domain is verified, with DKIM and the `send` and `rsend` records.
  - The DMARC record `_dmarc` is **not added yet**. Optional, but it keeps emails out of spam.
- **Analytics:**
  - PostHog: US cloud, project 720058. Its key is built into `analytics.ts`; it doesn't run on localhost or in demo mode. No cookies, no session recording, autocapture off.
  - Vercel Web Analytics: on.
  - `daily_stats` SQL view: scans, people and estimated Claude cost per day.
- **Usage:** 116 users, 2 real accounts.

## Next
- Privacy, Terms and data-deletion pages (`web/app/privacy`, `/terms`). Facebook login needs them; see `handoffs.md`.
- DMARC record.
- A CI check: typecheck and build on pull requests, once branches are in use.
- Phase 3 work, when it's needed: an image CDN, a queue for scoring.

## Gotchas
- Node lives in `~/.local/node/bin`.
- Supabase CLI: `npx -y supabase@3.0.0 … --remote=lqoocllzxcbmkoxigzmm`.
- Claude can't write secrets. The user runs `secrets set` in the Terminal panel; the chat `!` box can't take hidden input.
- `NEXT_PUBLIC_*` values are baked in at build time. A change needs a Vercel redeploy.
- When checking a deploy, curl `www.drippy-ai.org` directly. The apex domain redirects.
