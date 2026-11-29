# Decisions

Append-only. One line each: date, area, decision, why.

- 2026-10-27, all: Supabase for the backend; Claude vision is called only from an edge function, so the key never ships to the app.
- 2026-10-27, scan: forced tool output with a fixed rubric and a low temperature, so scores have a stable shape. Clothes only, never body or face.
- 2026-11-03, all: renamed to **Drippy**. UX is minimal text, night and gold, with the starfish mascot.
- 2026-11-04, social: keep the schema open for posts and region leaderboards, but don't build them until asked.
- 2026-11-05, scan: `SAVE_PHOTOS` flag keeps scored photos privately. Never keep refused or not-scorable photos.
- 2026-11-09, scan: model is `claude-haiku-5-5`, for cost and speed in the pilot.
- 2026-11-10, platform: Vercel Web Analytics for visits, PostHog for users and funnel. No cookies, no session recording.
- 2026-11-11, auth: "try first" landing. Guests are anonymous users upgraded in place, so their fits stay. Email sign up uses a 6-digit code; first and last name are required.
- 2026-11-11, platform: domain `drippy-ai.org` on Cloudflare DNS, pointing to Vercel. Email through Resend.
- 2026-11-28, all: one chat per area, with `CLAUDE.md` and `docs/` as the shared memory. A shared MCP only once files stop being enough.
- 2026-11-28, all: a lead chat plus read-only sub-agents (`pr-reviewer`, `design-reviewer`, `tracker`) in `.claude/agents/`. They report; only the user approves merges and ships, through `docs/approvals.md`.
- 2026-11-28, all: one `area-*` builder sub-agent per area, working in its own worktree; bugs go through `docs/defects.md` (`/bug`, `/fix`). `scripts/check.sh` encodes the hard rules and runs locally and in GitHub Actions, with gitleaks and CodeQL (free on the public repo).
- 2026-11-29, all: shared context between area chats goes in `docs/changes.md` (one line per change, auto-loaded into new chats, `merge=union`), not in `CLAUDE.md`, which stays small and changes only for structure and rules.
- 2026-11-29, all: features, stories, bugs and the roadmap live in Notion ("Drippy Work", `docs/notion.md`); git keeps the code-side context. `notion-pm` owns the board. Approval still only comes from the user in chat, never from a Notion status.
