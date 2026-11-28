---
name: fix
description: Send logged Drippy defects (D-###) to their area agents to fix, each in its own worktree, then review the fixes and queue them for the user's approval. Use after /bug, or when the user says "fix D-###".
argument-hint: "D-### [D-### ...]"
---

Defects: `$ARGUMENTS`

1. **Read the entries** in `docs/defects.md`. Group them by area; one area's defects go to one agent.
2. **Dispatch, in parallel, in one message.** For each area, start the `area-<area>` agent with `isolation: "worktree"` and a prompt that holds:
   - the full defect entries (copy them in; the agent won't open `defects.md`),
   - "Branch name: `area/<area>-d<id>`",
   - anything the user said in this chat that isn't in the entry.
   Set each defect's Status to `fixing (area/<area>-d<id>)`.
3. **When an agent reports back:**
   - If it couldn't reproduce or got stuck, add its finding to the defect's Cause line, set Status back to `open`, and tell the user.
   - Otherwise run `/review area/<area>-d<id>`, write the agent's one-line cause into the entry, and set Status to `in review`.
4. **Report** in a few lines per defect: what was wrong, what changed, the review verdicts, and anything it needs (function deploy, migration). End with one question: approve which ones?
5. **On "approve":** follow the Lead section in `CLAUDE.md`. After the merge, move the defect to **Closed** with `fixed <date> (<commit>)`. Never merge without the user's approve.
