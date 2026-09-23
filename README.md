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
  `google-services.json` / `GoogleService-Info.plist` exist in this repo,
  and this environment has no `firebase`/`flutterfire` CLI or an
  authenticated Firebase login, so it can't be done from here. Needs a
  human with Firebase console access to either run `flutterfire configure`
  or register the app manually and drop the config files in.
  `PushNotificationService.initFirebase()` fails gracefully until then, so
  the rest of the app works without push in the meantime; job-offer push
  notifications just won't arrive.
- **Not yet run on a real device** — verified via `flutter analyze` +
  `flutter test`, not an on-device end-to-end pass.

## Running

```
flutter pub get
flutter run --dart-define=REGISTRY_BASE_URL=https://patient-registry-api-staging-c6i2jks5ca-ww.a.run.app
```
