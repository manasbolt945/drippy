---
name: review
description: Review Drippy work before it merges or ships. Runs the pr-reviewer sub-agent, plus design-reviewer when UI files changed, then queues the result in docs/approvals.md for the user's OK. Use before merging any area/* branch or shipping to main.
argument-hint: "[branch | commit range]  (default: unpushed and uncommitted work)"
---

Review target: `$ARGUMENTS` (empty means uncommitted work plus commits not yet on `origin/main`).

1. **Scope it.** Run `git diff --stat` for the target (`main...<branch>` for a branch). If there's nothing to review, say so and stop.
2. **Send it out, in parallel, in one message:**
   - `pr-reviewer` with the target.
   - `design-reviewer` with the target and the changed UI files, but only if the diff touches `web/components/`, `web/app/` or any `.css` file.
3. **Queue it.** Add one line under **Pending** in `docs/approvals.md`:
   `- [ ] <today> <target>: <one-line summary of the change> — code <APPROVE|CHANGES NEEDED>, design <APPROVE|CHANGES NEEDED|YOUR CALL|n/a>`
   If the target is already pending, update its line instead of adding another.
4. **Report.** Show both verdicts and only the blockers and "your call" items, in a few lines. Don't paste the full reports unless asked.
5. **Stop.** Never merge, push or deploy from this skill. End with one question: approve, or fix the blockers first. When the user approves, follow the Lead section in `CLAUDE.md`.
