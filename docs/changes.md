# Changes

What every area changed, newest first, so each chat knows what the others did. Every new chat starts with the top of this file in context.

**Add one line at the top of the list in the same commit as any change to `web/`, `supabase/` or `ios/`.** CI fails without it. Git merges this file with `merge=union`, so lines from parallel branches never conflict.
Format: `- YYYY-MM-DD [area] what changed, in user terms. Touches: <interfaces, shared files or screens others may notice>`

<!-- newest first, below this line -->
- 2026-11-29 [auth] Keep-your-fits: a guest who said "Not now" before sees a quiet "Never ask again"; after it, no automatic offers (the save icon still works). Touches: `KeepFitsSheet.tsx` (`onNever`), `globals.css` (`.quiet-link`), `keep_fits_never`, `drippy.keepFitsDismissed`/`drippy.keepFitsNever` (localStorage).
- 2026-11-29 [auth] Keep-your-fits no longer covers a fresh score: it shows when a guest leaves the result or closes the share sheet, once per visit (so asked again next visit), plus a small save icon on the result. Touches: `DrippyApp.tsx`, `Result.tsx` (optional `onSave`), `keep_fits_shown {source}`, `drippy.scoredCount` removed, `drippy.keepFitsOffered` (sessionStorage).
- 2026-11-29 [agents] Work tracking moved to the Notion board "Drippy Work" (`docs/notion.md`): features, stories, bugs and the roadmap, with IDs `DRP-n`. New `notion-pm` agent; `/bug`, `/fix`, `/review` and `/status` use the board.
- 2026-11-29 [all] Shared change log (this file), loaded into every new chat; CI requires a line for app changes.
- 2026-11-28 [all] Area builder agents, `/bug` and `/fix`, and CI checks (rules, typecheck/build, gitleaks, CodeQL) on every PR and push.
- 2026-11-28 [all] Lead chat with pr-reviewer, design-reviewer and tracker; `/review`, `/status`, approvals queue.
- 2026-11-28 [all] Steering docs: `CLAUDE.md`, area briefs, contracts, roadmap, decisions, handoffs.
- 2026-11-11 [auth] Try-first landing, email sign up with a 6-digit code, keep-your-fits sheet, welcome email. Touches: `Welcome.tsx`, `backend.ts` accounts section, result → keep-your-fits sheet for guests.
- 2026-11-08 [platform] PostHog funnel events and Vercel Web Analytics, web and iOS on the same event names. Touches: `analytics.ts`.
- 2026-11-07 [scan] Diwali occasion, featured next to Anywhere. Touches: `occasions.ts`.
- 2026-11-06 [scan] Result: thought bubble removed; tapping the verdict opens the insights. `SAVE_PHOTOS` keeps scored photos.
- 2026-11-05 [scan] Big score follows the picked occasion; Instagram and Android in-app browser sharing fixes.
