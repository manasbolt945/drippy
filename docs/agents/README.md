# Area agents: how the chats work together

One chat per **area**. Each chat starts with only two files: `CLAUDE.md`, which is always loaded, and its own brief. It never needs the whole history of the project. This keeps every chat small and cheap.

## Starting a chat
Paste this as the first message, with the area and task filled in:

> You are the **<area>** agent for Drippy. Read `docs/agents/<area>.md` and follow `CLAUDE.md`. Task: <what to do>.

If two chats will edit code at the same time, start each one in its **own worktree** (the desktop app's worktree option). Each one then works on its own `area/<name>` branch and merges to `main` when done. A single chat at a time can work on `main` as usual.

## Areas and who owns what
| Area | Owns | Status |
|---|---|---|
| [platform](platform.md) | Deploys, DNS, Supabase config, migrations review, analytics, `DEPLOY.md`, shared CSS tokens | Live |
| [auth](auth.md) | Guests, sign up, log in, social providers, email templates, `welcome-email` | Live |
| [scan](scan.md) | Camera, upload, `score-fit` + prompt, result, share card, history | Live |
| [profile](profile.md) | Profile screen, stats, Drippy avatar and unlocks | Designed |
| [social](social.md) | Posts, feed, community ratings, comments, follows, moderation | Planned |
| [leaderboard](leaderboard.md) | Leaderboards (global, region, occasion, weekly) | Planned |
| [ios](ios.md) | SwiftUI app in `ios/`, App Store release | Built, not shipped |

## Shared files: rules
These files belong to everyone, so edits to them should be small and additive:
- `web/components/DrippyApp.tsx`: add your screen or sheet with a state flag plus one render line. Put your logic in your own component.
- `web/lib/backend.ts`: add functions under your area's `// --- <Area> ---` section (see `// --- Accounts ---`). If a section grows past about 100 lines, move it to `web/lib/<area>.ts`.
- `web/app/globals.css`: reuse the existing tokens and classes. Put new classes in a block commented `/* <area> */`.
- `web/lib/types.ts`, `web/lib/analytics.ts`: add, don't rename.
- `supabase/migrations/`: one new file per change, named `YYYYMMDDHHMMSS_<area>_<what>.sql`.

## Files every chat shares
| File | Purpose | When to read it |
|---|---|---|
| `docs/contracts.md` | Tables, function APIs, events, storage keys | Before you use or change an interface |
| `docs/handoffs.md` | Requests from one area to another | At the start of a chat; look for your area |
| `docs/decisions.md` | Why things are the way they are (append-only) | When you're about to change something fundamental |
| `docs/notion.md` | The Notion board "Drippy Work": features, stories, bugs, roadmap (`DRP-n`) | When you're picking work; an area chat can start with "Task: DRP-n" |

## Ending a chat
1. Add one line at the top of `docs/changes.md`: what changed, and what other areas may notice.
2. Typecheck and build. Commit, or merge your branch.
3. Update the **State** section of your brief, in 1–5 lines.
4. Update `contracts.md` if you changed an interface.
5. Add a line to `handoffs.md` if another area needs to act.
6. Add a line to `decisions.md` if you made a lasting choice.

## Area agents as sub-agents
Each area also exists as a sub-agent, `area-<name>` in `.claude/agents/`. It's a thin wrapper that reads this brief and follows the rules above. The lead chat starts these agents in their own worktrees for defects and small tasks. Use a separate area chat (above) for big features you want to steer yourself.

## Bugs, reviews, approvals and status
A chat with no area is the **lead** (see `CLAUDE.md`). It doesn't write area code; it dispatches:
- `/bug <what you saw>`: logs and triages a Bug on the Notion board. `/fix DRP-n` sends it to its `area-*` agent.
- `/review [branch]`: `pr-reviewer` and, if UI changed, `design-reviewer`. The verdicts go on the Notion item, now In review.
- `notion-pm`: plans new work into epics, features and stories ("plan the feed"), and keeps statuses in sync.
- `/status`: `tracker` writes `docs/status/<year>-W<week>.md`.
- CI runs `scripts/check.sh`, typecheck/build, gitleaks and CodeQL on every PR and every push to `main` or `area/**`.

An area chat that finishes on an `area/*` branch ends with `/review`. Nothing merges until the user says "approve".

## Later: a shared MCP
The files above are the shared memory for now. They cost no tokens until a chat reads them, and git keeps their history. Once several chats run every day, the same content can sit behind a small **drippy-hub MCP**, so chats query it instead of reading files:

| Tool | Replaces |
|---|---|
| `brief(area)` | Reading `docs/agents/<area>.md` |
| `contract(name)` | Reading one section of `contracts.md`, not the whole file |
| `handoffs(area)` / `handoff(to, text)` | `handoffs.md` |
| `claim(task)` / `release(task)` | Stops two chats picking up the same task |
| `db_read(sql)` | A read-only, project-scoped Supabase query |

Build it only when the files start to hurt, for example when two chats keep conflicting on `handoffs.md`. Until then, files are simpler. The official Supabase MCP, set read-only and scoped to this project, can stand in for `db_read` sooner.
