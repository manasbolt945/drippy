# Area: social (posts, feed, community ratings, comments)

**Scope:** Phase 2, turning Drippy into a social platform. Planned, not started. Wait until the user asks.

## Plan
- **Tables:**
  - `posts`: a published scan; references `scans`, adds a caption and visibility.
  - `ratings`: one per user per post, 1–10, **outfit only**.
  - `comments`, `follows`, `reports`, `blocks`.
  - RLS on every table.
- **Feeds:**
  - **Following**: newest first.
  - **Trending**: a "hot" score combining recency, the AI score and the community score, from a Postgres function or materialized view.
- Every post shows the **AI score next to the community score**.
- Deep links so a shared story opens the post. Notifications later.
- **Moderation, required by App Store guideline 1.2:**
  - An image safety check before a post goes public; `score-fit` already refuses explicit and under-16 photos.
  - Report, block and hide.
  - A comment filter.
  - An admin review queue.
  - An age gate.

## Rules
- Only real accounts can post, not guests. Posting is a good moment to prompt sign up.
- Public images need a separate public or signed-URL path. Never make the `scans` bucket public.
- Ratings must judge the outfit; the UI copy and the report reasons should say so.

## State (2026-11-28)
Not started.

## Depends on
- profile: usernames and avatars.
- platform: storage/CDN for public images.
