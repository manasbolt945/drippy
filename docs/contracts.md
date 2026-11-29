# Contracts: shared interfaces

The things more than one area depends on. If you change one, update this file in the same commit. Read only the section you need.

## Database (`public`)
| Table / view | Columns | Access (RLS) | Owner |
|---|---|---|---|
| `profiles` | `id` (= auth user), `username` unique, `display_name`, `avatar_path`, `created_at` | Read and update own. A row is made by the `on_auth_user_created` trigger | profile |
| `scans` | `id`, `user_id`, `image_path`, `occasion_hint`, `status` (`scored`/`not_scorable`/`refused`), `message`, `overall` 0–100, `headline`, `breakdown` jsonb `{color_harmony,fit,styling,cohesion}`, `occasions` jsonb `[{occasion,score,reason}]`, `tips` jsonb `[string]`, `model`, `duration_ms`, `input_tokens`, `output_tokens`, `image_bytes`, `created_at` | Read and delete own. **Only `score-fit` (service role) inserts** | scan |
| `daily_stats` (view) | Per day: scans, scored, not_scorable, refused, people, avg_score, avg_ai_seconds, tokens, est_cost_usd | Service role only | platform |

**Storage:** the private `scans` bucket, path `<user_id>/<scan_id>.jpg`, JPEG, 5 MB or less. Owners can read and delete their own.

**Auth user metadata:**
- `user_metadata`: `first_name`, `last_name`, `full_name`.
- `app_metadata.welcomed`: server only.

## Edge functions
| Function | Request | Response |
|---|---|---|
| `score-fit` (JWT) | `POST {image_base64, occasion_hint?}` | `200`: a scan row. Errors as `{error}`: `400 invalid_json/image_required/invalid_image`, `401 unauthorized`, `429 daily_limit_reached {limit}`, `502 ai_failed`, `503 ai_busy`, `500 internal` |
| `welcome-email` (JWT) | `POST {}` | `200 {sent, reason?}` (reason: `guest`, `unverified` or `already`), `503 not_configured`, `502 send_failed` |

**CORS:** the `ALLOWED_ORIGINS` secret.

## Occasion ids
`diwali` (featured, seasonal), `work`, `formal` (label "Interview"), `wedding`, `party`, `date`, `casual` (label "Brunch"), `festive`, `gym`.

The list lives in `web/lib/occasions.ts` and must match `OCCASIONS` in `score-fit/prompt.ts`; `schema.ts` imports its ids from there.

## Analytics events (PostHog, same names on web and iOS)
- `welcome_started {via}`
- `photo_added {source}`
- `scan_requested {occasion}`
- `scan_scored {occasion, overall}`
- `scan_not_scorable {occasion}`
- `scan_failed {kind: limit|busy|failed|network}`
- `share_opened {occasion}`
- `share_completed {method}`
- `history_opened {from}`
- `auth_opened {mode, from}`
- `signed_up {method, from}`
- `logged_in {method, from}`
- `logged_out`
- `keep_fits_shown {source}` (`leave`, `share` or `button`)
- `keep_fits_dismissed`
- `keep_fits_never` (guest tapped "Never ask again", no props)

People are identified by their Supabase user id.

## Browser storage keys (`localStorage`)
| Key | What it holds | Owner |
|---|---|---|
| `drippy.thumbs` | `{scanId: dataURL}` history thumbnails | scan |
| `drippy.welcomed` | The welcome animation has been seen | scan |
| `drippy.keepFitsDismissed` | Guest tapped "Not now" before; later offers add "Never ask again" | auth |
| `drippy.keepFitsNever` | Guest chose "Never ask again": no automatic offers (the save icon still works) | auth |
| `drippy.pendingSignup` | Email waiting for a password after its code | auth |
| `drippy.welcomeSent.<id>` | The welcome email was sent | auth |
| `drippy.openedInChrome` | Android in-app browser hop | scan |
| `drippy.demoScans`, `drippy.demoAccount` | Demo-mode stand-ins | platform |

Session storage (`sessionStorage`): `drippy.keepFitsOffered` (auth): the keep-your-fits sheet was already offered this visit, so a guest is asked at most once per visit.

## Environment
- **Web** (Vercel):
  - `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`. With these empty, the app runs in demo mode.
  - `NEXT_PUBLIC_AUTH_PROVIDERS`.
  - Optional: `NEXT_PUBLIC_POSTHOG_KEY/HOST`.
- **Functions** (secrets): `ANTHROPIC_API_KEY`, `ALLOWED_ORIGINS`, `SAVE_PHOTOS`, `RESEND_API_KEY`, optional `FREE_DAILY_SCANS`, `MAX_DAILY_ATTEMPTS`.
