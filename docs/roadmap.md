# Roadmap

Order of work. Pick from the top of **Now** unless the user says otherwise. Move items as they ship.

## Now (pilot polish)
1. **auth**: Google sign in.
2. **platform**: Privacy, Terms and data-deletion pages, then **auth**: Facebook sign in.
3. **auth**: merge guest fits when a guest logs in to an existing account.
4. **profile**: Profile screen, Style your Drippy, and the guest hint (canvas boards 6–8).

## Next (Phase 2: social)
5. **social**: post a fit, the Following and Trending feeds, community ratings next to the AI score, comments.
6. **social**: moderation (report, block, filter, review queue, age gate). Must be done before any public feed.
7. **leaderboard**: global, region ("Top in India") and occasion boards, then weekly challenges.

## Then (apps and scale)
8. **ios**: build, bring up to the web app, Sign in with Apple, TestFlight, App Store.
9. Android app: approach not decided (native, or a wrapper around the web app).
10. **platform**: image CDN, a scoring queue with retries, feed caching, and premium (StoreKit) when traffic needs it.

## On hold
- Place-based scoring.
- Whether to keep `SAVE_PHOTOS` on, and what to do with the 22 old photos (don't delete them without the user's OK).
