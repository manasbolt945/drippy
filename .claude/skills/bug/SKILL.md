---
name: bug
description: Log and triage a Drippy defect the user found (e.g. a rating looks wrong, the create-account prompt shows on the result page). Talks it through, finds the likely cause and the owning area, and logs it as a Bug on the Notion board (DRP-n). Use whenever the user reports something broken or odd in the app.
argument-hint: "<what you saw>"
---

The user saw: `$ARGUMENTS`

1. **Understand it.** If it's unclear, ask at most two short questions in one message: which screen, guest or signed in, phone browser or desktop. Skip what you can work out.
2. **Find it.** Locate the code path with `grep -n` and line-range reads (the screen flow lives in `web/components/DrippyApp.tsx`). If it's visual, reproduce it in the `drippy-demo` preview (port 3100). Never the real backend, never sign up. Stop once you have a likely cause; don't fix it here.
3. **Pick the owner.** Match the files to the "Files" list in `docs/agents/<area>.md`. Rating or scoring → `scan`. Account prompts, sign-up, the keep-your-fits sheet → `auth`. If the cause sits in two areas, pick the one whose file needs the fix; the other gets a line in `docs/handoffs.md`.
4. **Log it.** Run the `notion-pm` agent: "Log a bug" with the title, area, severity, Seen / Steps / Expected / Actual and the likely cause. Several bugs in one message: one call, one Bug each.
5. **Tell the user** in two or three lines: DRP ID, owner, severity, and the likely cause. End with one question: fix it now?
6. On a yes, follow `/fix` with the ID(s).
