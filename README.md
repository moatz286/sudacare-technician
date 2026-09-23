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

- **Firebase is registered but push hasn't been proven end-to-end.**
  `io.sudacare.technician` (Android + iOS) is registered under the shared
  `sudarad-6cc9f` Firebase project (same one `sudacare-app` uses), and
  `google-services.json`/`GoogleService-Info.plist` are committed. Verified
  with a real `flutter build apk --debug` (builds clean). Not yet verified:
  a token actually registering and a push actually arriving on a device —
  and separately, patient-registry's own backend has no `FCM_PROJECT_ID`
  /`FCM_CLIENT_EMAIL`/`FCM_PRIVATE_KEY` configured on either Cloud Run
  service yet (checked directly — `FcmService` is running in its graceful
  no-op mode there), so no push will actually send until a Firebase Admin
  SDK service-account credential for `sudarad-6cc9f` is provisioned and set
  as a secret on `patient-registry-api`/`patient-registry-api-staging`.
  That's a server-side deploy/secrets change, deliberately not done as
  part of this app's own setup.
- **iOS's `GoogleService-Info.plist` isn't registered as an Xcode resource
  build phase** — it's present in `ios/Runner/` but not added to
  `project.pbxproj`'s Copy Bundle Resources phase, so it may not actually
  end up inside the built `.ipa`. `sudacare-app` has this same gap; fixing
  it (in both apps) needs Xcode itself, not something safely done by
  hand-editing the pbxproj.
- **Not yet run on a real device** — verified via `flutter analyze` +
  `flutter test` + a debug APK build, not an on-device end-to-end pass.

## Running

```
flutter pub get
flutter run --dart-define=REGISTRY_BASE_URL=https://patient-registry-api-staging-c6i2jks5ca-ww.a.run.app
```
