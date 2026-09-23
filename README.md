# SudaCare Technician

Flutter app for independent home-visit technicians (portable ultrasound /
catheter placement) to sign up, get vetted, and manage dispatch jobs against
[patient-registry](../patient-registry). See that repo's
`prisma/schema.prisma` (Technician/HomeVisitRequest/HomeVisitOffer models)
and `src/modules/home-visits` for the backend this app talks to — it's the
only backend this app has a relationship with (no Sudarad account/session,
unlike `sudacare-app`).

## Status

Functionally complete MVP: signup, phone-OTP login, document upload/status,
availability toggle, equipment (portable scanner) toggle, job offer
accept/decline, visit status progression (EN_ROUTE → IN_PROGRESS →
COMPLETED), results upload (gallery/file only — no camera capture, see
patient-registry's `docs/PRIVACY_HOME_VISIT.md`), location ping while
EN_ROUTE, cancel.

## Known follow-ups (not yet done)

- **No Firebase app registered yet** for `io.sudacare.technician` — no
  `google-services.json` / `GoogleService-Info.plist` exist in this repo.
  `PushNotificationService.initFirebase()` fails gracefully until one is
  registered (run `flutterfire configure` or add the files manually via the
  Firebase console), so the rest of the app works without push in the
  meantime; job-offer push notifications just won't arrive.
- **No app icon / launcher branding configured** — this repo has no
  SudaCare-technician-specific icon assets. Add them and wire up
  `flutter_launcher_icons`/`flutter_native_splash` the way `sudacare-app`
  does once real assets exist.
- **No GitHub remote yet** — this repo is `git init`-only, not pushed
  anywhere. Create the remote and push when ready.
- **Not yet run on a real device** — verified via `flutter analyze` +
  `flutter test`, not an on-device end-to-end pass.

## Running

```
flutter pub get
flutter run --dart-define=REGISTRY_BASE_URL=https://patient-registry-api-staging-c6i2jks5ca-ww.a.run.app
```
