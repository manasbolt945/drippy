---
name: status
description: Drippy's weekly status — what shipped, what's in flight, what's stuck, what's waiting on the user. Runs the tracker sub-agent (git, numbers and the Notion board), which writes docs/status/<year>-W<week>.md. Use for "/status", "what's outstanding" or "weekly update".
argument-hint: "[period, e.g. 'last 14 days']  (default: last 7 days)"
---

1. Run the `tracker` sub-agent. Pass the period from `$ARGUMENTS` if there is one.
2. Show the user the file path and the **Waiting on you** section. Nothing more unless they ask.
3. Don't commit the status file. It goes in with the next commit, or the user can say "commit the status".
