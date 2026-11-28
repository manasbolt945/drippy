# Area: scan (camera → score → result → share → history)

**Scope:** the core loop. Taking or choosing a photo, the `score-fit` function and its prompt, the scanning animation, the result screen, the share card and sheet, history, and occasions.

## Files
- **Web components:** `Camera.tsx`, `Preview.tsx`, `Scanning.tsx`, `Result.tsx`, `ReportContent.tsx`, `ShareSheet.tsx`, `History.tsx`, `Notice.tsx`.
- **Web lib:** `shareCard.ts` (canvas 9:16), `image.ts` (resize to 1280px JPEG), `hero.ts`, `mood.ts`, `occasions.ts`, `inApp.ts` (Instagram and Android in-app browsers), `sample.ts`.
- **`backend.ts`:** `scoreFit`, `listScans`, thumbnails.
- **Function:** `supabase/functions/score-fit/`: `index.ts`, `prompt.ts` (rubric), `schema.ts`.

## How it works
1. The photo is resized to a JPEG of 1280px or less and POSTed as `{image_base64, occasion_hint}` with the user's JWT.
2. `score-fit`:
   1. Checks limits: 10 scored a day (`FREE_DAILY_SCANS`), 30 attempts a day (`MAX_DAILY_ATTEMPTS`).
   2. Calls `claude-haiku-5-5` with forced tool output.
   3. Validates the result and inserts a `scans` row (status `scored`, `not_scorable` or `refused`).
   4. Saves the photo only if it was scored and `SAVE_PHOTOS` is on.
3. The result's big score follows the occasion you picked. The tiles show the next best occasions, and the full report sits behind an icon.
4. The share card matches the liquid-glass result screen. It shares with the Web Share API, a download, or press-and-hold to save inside Instagram's browser.
5. History thumbnails live only in the browser (`drippy.thumbs`). Rows come from `scans`.

## State (2026-11-28)
- Live and stable.
- Occasions: Diwali (featured, seasonal), Work, Interview, Wedding, Party, Date night, Brunch, Festive, Gym.

## Next
- Retire or rotate the seasonal "Diwali" occasion after the festival.
- Place-based scoring is on hold; it's an idea only.
- Decide whether to keep `SAVE_PHOTOS` on. 22 old photos are waiting on a decision; don't delete them.
- Posts (social area) will reuse `scans` rows and the share card. Keep `Result` and `shareCard` reusable.

## Gotchas
- Errors come back as `{error}` with a status code: 429 `daily_limit_reached`, 503 `ai_busy`, 502 `ai_failed`, 400 `invalid_image`. The client maps them in `ScoreError.kind`.
- The rubric must judge clothes only. If a person looks under 16 or the photo is explicit, the answer is `refused` or `not_scorable` and the photo is never stored.
- PNG test images are rejected. Convert with `sips -s format jpeg`.
