# Area: profile (your profile + your Drippy avatar)

**Scope:** the profile screen, stats, the Drippy avatar (mascot looks) with unlocks, and the guest profile hint. Designed, not built yet.

## Design
On the "Drippy Login UX" canvas (claude.ai/artifact/N3jSayWuhKnPkuv6CWeFCQ), boards 6–8:
- **6 · Profile:**
  - Top: the avatar in a gold ring with a ✦ edit button, the first name, and a "Drip level N" chip.
  - Three stat tiles: Fits / Best / Average.
  - A next-unlock progress row, for example "Headphones unlock in 3 fits".
  - A Fits | Best for toggle: a 3-column grid of fits with score badges, or a list of best occasions.
- **7 · Style your Drippy:**
  - A big preview, then a 4×2 grid: None, Shades, Specs, Hearts, Beanie, Bow, Crown, Phones.
  - Locked looks are dimmed and show a lock plus a hint ("Share 3 fits to unlock").
  - Buttons: "Wear it" when unlocked, "Rate a fit to unlock" when locked.
- **8 · Guest taps profile:**
  - A blurred profile with a card: "Every fit, on every device", "Style your own Drippy", "Unlock looks as you rate".
  - Buttons: Sign up / Log in.
- The mascot art for each look is uploaded to the canvas. Export it to `web/public/drippy/` when building.

## Files (to create)
- `web/components/Profile.tsx`, `StyleDrippy.tsx`, `ProfileGuest.tsx`.
- `web/lib/profile.ts`: stats, unlock rules and avatar calls.
- A migration adding `profiles.avatar` (look id), and maybe `profiles.region` for leaderboards.
- Reuse `StyledMascot` from `KeepFitsSheet.tsx`, and the account button in `Camera.tsx` as the way in.

## Rules to decide
- **Unlocks:** for example, Shades free on sign up; Crown for a 90+ score; Hearts for 3 shares; Phones for 10 fits. Compute them from `scans` on the server, or in a view, so clients can't fake them.
- **Drip level:** based on the number of fits and the average score. Write the formula into `contracts.md`.

## State (2026-11-28)
- Not started.
- The `profiles` table exists (`username`, `display_name`, `avatar_path`) and is read/update own.

## Depends on
- auth: guest-fit merge on log in.
- platform: migration review.
