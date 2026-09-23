/// Base URL of patient-registry — the only backend this app talks to (a
/// technician has no Sudarad account/session at all, unlike the patient
/// app's dual-backend federation). Injectable via
/// `--dart-define=REGISTRY_BASE_URL=https://...` so dev/staging builds
/// never accidentally hit production without being told to.
const String registryBaseUrl = String.fromEnvironment(
  'REGISTRY_BASE_URL',
  defaultValue: 'https://patient-registry-api-staging-c6i2jks5ca-ww.a.run.app',
);
