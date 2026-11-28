# Area: ios

**Scope:** the native SwiftUI app in `ios/`, and later the App Store and TestFlight. An Android app is also planned; how to build it (native, or wrapping the web app) isn't decided.

## Files
- `ios/project.yml`: XcodeGen. Never hand-edit the `.xcodeproj`.
- `ios/FitScore/`: `App/` (config, Backend), `Camera/`, `Scoring/`, `Result/`, `Share/` (Instagram Stories pasteboard), `History/`, `Models/`.
- `ios/Config/Secrets.example.xcconfig`: the Supabase URL and anon key.

## State (2026-11-28)
- The MVP is written: camera, scoring, result, Instagram Stories share, history and PostHog. It uses the same event names as the web app.
- **Never built:** this Mac has no full Xcode or xcodegen yet.
- No accounts, profile or new result design yet. The web app is ahead.

## Next
1. Install Xcode and xcodegen, then build in the simulator.
2. Bring it up to the web app: the liquid-glass result, the keep-your-fits sheet, email auth, Sign in with Apple (required).
3. Apple Developer account ($99/yr), a Meta App ID for Instagram Stories (`source_application`), then TestFlight.

## Gotchas
- The camera and the Instagram handoff only work on a real device, not in the simulator.
- Keep analytics event names identical to `docs/contracts.md`.
