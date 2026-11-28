# Area: leaderboard

**Scope:** rankings of fits and people. Planned, not started. Wait until the user asks.

## Plan
- Boards: **global**, **region** (for example "Top in India"), **occasion** (for example "Best Wedding fit"), and **weekly challenges**.
- Rank only public posts (from the social area), scored by AI score, community score, or a blend. Write the formula into `contracts.md`.
- Region: a `profiles.region` the user picks, or a country from the request. Store only the country, never a precise location.
- Compute with a SQL view or materialized view, refreshed on a schedule. Clients only read it.

## State (2026-11-28)
Not started.

## Depends on
- social: posts and ratings.
- profile: region and avatar.
