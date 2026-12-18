# Releasing SudaCare Technician

Both store pipelines run in GitHub Actions. Secrets are listed in the table below; setup steps for the accounts behind them are in the release plan.

## Android → Play internal testing
1. Bump `version:` in `pubspec.yaml` for a new user-visible version (e.g. `1.0.1+1`). The build number is overridden by CI (`github.run_number`), so versionCode always increases.
2. `git tag v1.0.1 && git push origin v1.0.1` → `Deploy to Google Play` builds against **staging** and uploads to the internal track.
3. Production backend build: Actions → *Deploy to Google Play* → Run workflow → environment `prod` (needs repo variable `REGISTRY_PROD_URL`).
4. **The very first AAB must be uploaded by hand** in Play Console (internal testing → Create release); the API only works after that.

## iOS → TestFlight
- Push to branch `ios-testflight` (staging) or run *iOS TestFlight* manually (staging/prod). Build number = `github.run_number`.
- Processing in App Store Connect takes ~15–30 min; then add the build to an internal TestFlight group.

## Local builds
```
flutter run --dart-define=REGISTRY_BASE_URL=https://patient-registry-api-staging-c6i2jks5ca-ww.a.run.app
```
Local signed release: create `android/key.properties` (gitignored) with `storePassword`, `keyPassword`, `keyAlias`, `storeFile`. Without it, release builds fall back to the debug key (fine for local testing, rejected by Play).

## Secrets / variables
| Name | Used by |
|---|---|
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS` | Play |
| `PLAY_SERVICE_ACCOUNT_JSON` | Play |
| `FIREBASE_GOOGLE_SERVICES_JSON_BASE64` | Play |
| `FIREBASE_GOOGLE_SERVICE_INFO_PLIST_BASE64` | TestFlight |
| `IOS_DIST_CERT_P12_BASE64`, `IOS_DIST_CERT_PASSWORD`, `IOS_PROVISIONING_PROFILE_BASE64`, `APPLE_TEAM_ID` | TestFlight |
| `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_KEY_BASE64` | TestFlight |
| variable `REGISTRY_PROD_URL` | prod builds |

iOS signing: Release is manual-signed with the profile named **SudaCare Technician AppStore** (team `UHD7R7499W`). The profile name must match exactly.

## Before widening beyond internal testing
- Push proven on real devices; backend `FCM_*` secrets set on patient-registry; APNs key uploaded to Firebase.
- Account deletion + hosted privacy policy URL (both stores require them).
- Store listing, data-safety/privacy answers and demo credentials (see `store-listing.md`, `store-privacy-and-data-safety.md`).
