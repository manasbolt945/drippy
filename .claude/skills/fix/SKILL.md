---
name: fix
description: Send Drippy work items (DRP-n bugs or small stories) to their area agents, each in its own worktree, then review the result and mark it In review on the Notion board for the user's approval. Use after /bug, or when the user says "fix DRP-n" / "do DRP-n".
argument-hint: "DRP-n [DRP-n ...]"
---

Items: `$ARGUMENTS`

1. **Read the items** from Notion (fetch each page; IDs and fields in `docs/notion.md`). Group them by Area; one area's items go to one agent.
2. **Dispatch, in parallel, in one message.** For each area, start the `area-<area>` agent with `isolation: "worktree"` and a prompt that holds:
   - each item's DRP ID, title and full page text (the agent doesn't read Notion),
   - "Branch name: `area/<area>-drp<n>`",
   - anything the user said in this chat that isn't on the page.
   Then set each item to In progress with its Branch (directly with the Notion tools, or via `notion-pm` for several).
3. **When an agent reports back:**
   - Stuck or couldn't reproduce: write its finding into the page's Cause line, set Status back to Backlog, and tell the user.
   - Otherwise run `/review area/<area>-drp<n>`. It sets the item to In review.
4. **Report** in a few lines per item: what was wrong, what changed, the review verdicts, and anything it needs (function deploy, migration). End with one question: approve which ones?
5. **On "approve":** follow the Lead section in `CLAUDE.md`. Never merge without the user's approve in chat.
