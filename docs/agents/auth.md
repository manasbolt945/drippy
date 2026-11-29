# Area: auth

**Scope:** guests, sign up, log in, log out, passwords, social providers, auth emails and the welcome email.

## Files
- `web/components/AuthScreen.tsx`: login, signup, code, setPassword and resetSent stages.
- `web/components/KeepFitsSheet.tsx`: the sheet after a guest's score, with `StyledMascot`.
- `web/components/AccountSheet.tsx`, `ProviderIcon.tsx`.
- `web/components/Welcome.tsx`: the "Have an account?" row.
- `web/lib/backend.ts`: the account section, from `Provider` to `logOut`.
- `supabase/functions/welcome-email/`, `supabase/templates/*.html`.

## How it works
- **Guests:** everyone starts as a Supabase **anonymous** user, created by `ensureSession`.
- **Sign up as a guest:** the guest becomes a real account with the **same id**, so its fits stay.
  1. `updateUser({email, data:{first_name,last_name,full_name}})` sends a 6-digit code.
  2. `verifyOtp` with type `email_change`.
  3. `updateUser({password})`.
- **Sign up when not a guest:** `signUp`, then `verifyOtp` with type `email`.
- **Social:** guests use `linkIdentity`; everyone else uses `signInWithOAuth`. Manual linking is on.
  - Buttons show only for providers listed in `NEXT_PUBLIC_AUTH_PROVIDERS`, for example `google,facebook`.
- **Welcome email:** after the first real account, the app calls `welcome-email` once.
  - The server marks `app_metadata.welcomed` and sends through the Resend API.
  - If the send fails, it clears the mark so the app retries next time.
- **Keep your fits sheet:** never over a fresh score. Guests get it when they leave the result or close the share sheet, once per visit (`drippy.keepFitsOffered` in sessionStorage), or any time from the bookmark icon on the result. From the second offer on, "Never ask again" (`drippy.keepFitsNever`) stops the automatic offers; the bookmark never shows it.
- **Supabase settings:** OTP length 6, one email a minute, confirmations on, SMTP through Resend.

## State (2026-11-29)
- DRP-141/142 fixed on `area/auth-drp141`: sheet moved off the score, re-offered each visit, save icon on result.
- Email sign up, the code step, log in, forgot password (link) and log out are all live and tested by the user.
- The welcome email works: 2 of 2 accounts got it.
- No social provider is configured yet.

## Next
1. **Google:**
   - Create an OAuth web client in Google Cloud. Redirect: `https://lqoocllzxcbmkoxigzmm.supabase.co/auth/v1/callback`.
   - Turn Google on in Supabase.
   - Add `google` to `NEXT_PUBLIC_AUTH_PROVIDERS`, or default it in `PROVIDERS`.
2. **Merge guest fits on log in:** a guest who logs in to an existing account loses their fits. Needs an edge function that moves their `scans` and storage to the account (see `handoffs.md`).
3. **Facebook:** after the Privacy page exists. Supabase has no Instagram login.
4. **Apple:** with the iOS launch. The App Store requires it once other social logins are offered. Costs $99/yr; the secret has to be renewed every 6 months.

## Gotchas
- Never test sign up on production yourself; the user does it.
- `onAccountChange` defers its callback with `setTimeout`, so auth calls never run inside Supabase's own callback.
