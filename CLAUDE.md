# Drippy: steering file

Every chat reads this file. Keep it short. Area details live in `docs/agents/<area>.md`; read only the one for your area.

## What Drippy is
An AI outfit-rating app.
- You snap a mirror selfie, or upload a photo. The app gives one big score, the occasions the outfit suits best, a score and reason for every occasion, and tips.
- The result shares as a 9:16 story card.
- The AI rates **clothes only, never the body or face**.
- Today it's a friends pilot on the web, with ~116 users and 2 real accounts as of 28 Nov 2026.
- Plan: a social platform (posts, feed, ratings, leaderboards), plus iOS and Android apps.

## Stack
| Part | What | Where it runs |
|---|---|---|
| `web/` | Next.js 16 App Router, React 19, TypeScript, no UI library, hand-written CSS | Vercel, from `main`. Live at **https://drippy-ai.org**; also drippy-kappa-eight.vercel.app |
| `supabase/` | Postgres + RLS, Auth (anonymous guests upgraded in place), Storage, Deno edge functions | Supabase project `lqoocllzxcbmkoxigzmm` ("drippy") |
| `ios/` | SwiftUI, iOS 17+, XcodeGen `project.yml` | Not shipped. Xcode/xcodegen aren't installed on this Mac yet |
| AI | `claude-haiku-5-5` vision, forced JSON tool output, called **only** from `score-fit` | Anthropic key stored as a Supabase secret |
| Email | Resend over SMTP for auth emails, plus the API for the welcome email; sender `hello@drippy-ai.org` | DNS on Cloudflare |
| Analytics | Vercel Web Analytics (visits) and PostHog (funnel, daily users; project 720058) | `web/lib/analytics.ts` |

Repo: `github.com/manasbolt945/drippy` over SSH. There's no `gh` CLI; use git, or curl against the GitHub API.

## Map: where things are
- **`web/components/DrippyApp.tsx`**: the screen state machine.
  - Flow: welcome → camera → preview → scanning → result, plus the sheets.
  - It's the shared wiring point, so keep each edit to it small.
- **`web/lib/backend.ts`**: every Supabase call, in sections (scoring, history, account). Has a demo mode when the env is empty.
- **`web/lib/types.ts`, `occasions.ts`**: shared types and the occasion list.
- **`web/app/globals.css`**: theme tokens and shared classes. **`mascot.css`**: mascot animation.
- **`supabase/functions/score-fit/`**:
  - `index.ts`: auth, limits, Claude call, insert.
  - `prompt.ts`: the rubric.
  - `schema.ts`: output validation.
- **`supabase/functions/welcome-email/`**: sends the welcome email once per real account.
- **`supabase/migrations/`**: the schema.
- **`supabase/templates/`**: auth email HTML.
- **Docs:**
  - `DEPLOY.md`: ops (deploy, logs, SQL, analytics, email). Read it only when doing ops.
  - `docs/contracts.md`: the shared interfaces.
  - `docs/notion.md`: where the work lives. **Features, stories, bugs and the roadmap are on the Notion board "Drippy Work"** (IDs `DRP-n`), not in git.
  - `docs/decisions.md`: why things are the way they are.
  - `docs/changes.md`: what each area changed, newest first.
  - `docs/status/`: weekly status files.
- **`.claude/agents/`**: sub-agents. **`.claude/skills/`**: `/bug`, `/fix`, `/review`, `/status`.
- **`scripts/check.sh`**: rule checks. **`.github/`**: CI and Dependabot.

## Commands
Node isn't on PATH by default. Prefix commands with `export PATH="$HOME/.local/node/bin:$PATH";`
```bash
cd web && npm run typecheck && npm run build        # before every web commit
npx -y supabase@3.0.0 db query --remote=lqoocllzxcbmkoxigzmm --read-only "select ..."
npx -y supabase@3.0.0 functions deploy <name> --remote=lqoocllzxcbmkoxigzmm
npx -y supabase@3.0.0 db push --remote=lqoocllzxcbmkoxigzmm   # migrations, only when asked
```
Local preview: `.claude/launch.json` in this folder. Open Drippy sessions in `FitScore/`, not its parent. `drippie-web` (port 3000) uses the real backend; `drippy-demo` (port 3100) uses demo mode.

## Hard rules
1. **Secrets:**
   - Never put keys or passwords in chat, code or git.
   - The user sets secrets (`secrets set`) in the Terminal panel themselves, with hidden input.
   - The PostHog `phc_` key and the Supabase anon key are public on purpose.
2. **Production:**
   - `--yes`, `db push` or anything that deletes data runs only when the user asked for it.
   - Never delete the stored photos (`scans` bucket) without an explicit OK.
   - Never create accounts or enter passwords on the live backend; the user tests sign-ups.
3. **Migrations:**
   - Add a new timestamped file.
   - Never edit one that's already applied.
   - Every new table gets RLS policies and grants in the same file.
4. **Privacy:**
   - Clients can never write scores.
   - Photos stay private, under `<user_id>/…`.
   - Off-topic, explicit or under-16 photos are never stored.
5. **UX** (the user's standing preference):
   - Minimal text, icons, lots of open space.
   - Night theme with gold buttons; the starfish mascot carries the mood.
   - Details go behind an icon or a sheet.
   - Show new screens as a design first: the "Drippy Login UX" canvas is at claude.ai/artifact/N3jSayWuhKnPkuv6CWeFCQ.
6. **Shipping:**
   - "Commit, push and confirm deploy" means: typecheck/build, commit to `main`, push, then check the change is live on https://www.drippy-ai.org.
   - Commit messages are a short summary of what changed for users.

## Working as an area agent
Each chat owns one area. Read `docs/agents/README.md` once for the full protocol. In short:
- Read `CLAUDE.md`, then `docs/agents/<your-area>.md`, then only the files that brief lists. Don't scan the whole repo.
- Edit only files your area owns. For shared files (`DrippyApp.tsx`, `backend.ts`, `globals.css`, `types.ts`, migrations, `analytics.ts`), make small additive edits inside your section.
- When you change an interface (table, function API, event, localStorage key), update `docs/contracts.md` in the same commit.
- If you need something from another area, add it to `docs/handoffs.md` instead of doing it yourself.
- When you finish, update your area brief's "State" section with a few lines.
- **Shared change log:** every change to `web/`, `supabase/` or `ios/` adds one line at the top of `docs/changes.md` in the same commit (CI checks this). New chats get its top 20 lines automatically, so every area sees what the others did. This file (`CLAUDE.md`) changes only when the structure or rules change, not for every feature.

Areas: `platform` · `auth` · `scan` (camera → score → result → share → history) · `profile` (profile + mascot avatar) · `social` (posts, feed, ratings, comments, moderation) · `leaderboard` · `ios`.

## Lead session and sub-agents
A chat with no area is the **lead**. It plans, triages and dispatches; it doesn't write area code itself. Sub-agents live in `.claude/agents/`:
- **Builders**, one per area (`area-scan`, `area-auth`, …). They work on an `area/<area>-<slug>` branch in their own worktree (`isolation: "worktree"`), and never push, merge or deploy.
- **`notion-pm`** owns the Notion board: plans epics, features and stories, logs bugs, moves statuses. Never touches code.
- **Checkers** only report:
  - `pr-reviewer`: the diff against the hard rules and `contracts.md`, plus typecheck.
  - `design-reviewer`: UI against rule 5, in the `drippy-demo` preview.
  - `tracker`: weekly status into `docs/status/<year>-W<week>.md`.

Commands:
- `/bug <what you saw>`: talk it through, find the owner, log it as a Bug in Notion.
- `/fix DRP-n`: send it to the area agent, then `/review` the fix.
- `/review [branch]`: both checkers; the item goes to In review in Notion with the verdicts.
- `/status`: runs the tracker.

**Automatic checks:** `scripts/check.sh` enforces rules 1, 3 and 4, plus `npm audit`. CI (`.github/workflows/checks.yml`) runs it on every PR and every push to `main` or `area/**`, along with typecheck/build, gitleaks and CodeQL.

**Approvals belong to the user.** Run `/review` before merging any `area/*` branch. Merge or ship only when the user says "approve <item>" in chat. Then:
1. `bash scripts/check.sh main` on the branch.
2. Merge it into `main` and follow rule 6.
3. Set the Notion item to Done with the commit link (`docs/notion.md`). A status changed in Notion never counts as approval.

## Saving tokens
- Read files with line ranges once you know where to look; `grep -n` first.
- The biggest files are `backend.ts`, `DrippyApp.tsx`, `AuthScreen.tsx`, `globals.css` and `shareCard.ts`, at 270–320 lines each.
- Don't read `DEPLOY.md`, `README.md`, `ios/` or `package-lock.json` unless your task is about them.
- Check UI with the DOM or `read_page`, not repeated screenshots. Browser pane screenshots can lag.
- Keep briefs and this file current, so the next chat doesn't have to rediscover things.
