# SudaCare Technician — privacy policy + store data declarations (DRAFT)

Operator/contact follow the existing SudaCare policy (T2h2Soft, support@sudarad.io). Items marked **CONFIRM** can't be verified from code — decide before publishing. Not legal advice; have it reviewed before relying on it for health data.

**Publishing:** the policy must be hosted at a public URL (the patient app serves `/sudacare/privacy`). Either add a technician section to that page or host this text separately, then use the URL in Play Console, App Store Connect and the in-app link.

---

## Part 1 — Privacy policy (technician app)

**SudaCare Technician Privacy Policy** — Effective date: <FILL IN>

SudaCare Technician ("the App") is for independent imaging technicians on the SudaCare platform, operated by T2h2Soft, Sudan. Contact: support@sudarad.io.

**1. Information we collect**
- **Account and professional details:** full name, email, phone number (verified by one-time code) and license number.
- **Verification documents:** photos/scans of your license, diploma or experience certificates that you choose to upload.
- **Location:** precise device location, only while you are en route to an active visit, sent periodically to the platform so the patient can follow your arrival. No background tracking outside an active visit. You can also update your location manually.
- **Visit data:** visit status, and result files you upload from your scanning device (these can contain patient health information; handle per your professional duties).
- **Device data:** push-notification token (Firebase Cloud Messaging), app version, OS, IP address and diagnostic logs.
- **Camera/photos:** only when you choose to capture or select a document or a results file. The App never captures photos of patients.

**2. How we use it**
To verify and activate your account, dispatch visit offers to you, share your arrival with the patient, store visit results, send notifications, and keep the service secure. We don't sell data or use it for advertising.

**3. Sharing**
With the patient and the imaging center involved in a visit you accept; with administrators who verify technicians; with service providers (Google Cloud hosting/storage, Firebase Cloud Messaging); and where required by law. **CONFIRM:** SMS/WhatsApp provider for one-time codes.

**4. Security** — TLS in transit; role-restricted access; secure on-device token storage.

**5. Retention and deletion** — **CONFIRM and complete:** deletion mechanism (see release plan A4: in-app deletion is not built yet). Until then: email support@sudarad.io; personal data deleted or anonymised within [30] days except records we must keep by law.

**6. Your rights** — access, correct or delete by emailing support@sudarad.io; revoke location/camera/notification permissions in device settings.

**7. Children** — for adult professionals only.

**8. Changes** — updates are posted here with a new effective date.

---

## Part 2 — Google Play "Data safety" answers

Source: AndroidManifest (ACCESS_FINE/COARSE_LOCATION, CAMERA, READ_EXTERNAL_STORAGE ≤ SDK 32) and pubspec (firebase_messaging, geolocator, image_picker, flutter_secure_storage, dio).

Collects data: **Yes** · Shares with third parties: **No** (service providers/patient-facing disclosure inherent to the feature — **CONFIRM** how you want to treat showing location to the patient) · Encrypted in transit: **Yes** · Users can request deletion: **Yes, after A4 / email** (**CONFIRM** before ticking).

| Category → type | Collected | Shared | Purpose | Optional |
|---|---|---|---|---|
| Personal info → Name | Yes | No | App functionality, Account mgmt | Required |
| Personal info → Email | Yes | No | App functionality, Account mgmt | Required |
| Personal info → Phone number | Yes | No | App functionality, Account mgmt | Required |
| Personal info → Other (license number) | Yes | No | App functionality, Account mgmt | Required |
| Location → Precise location | Yes | No (**CONFIRM**) | App functionality | Required while en route |
| Photos and videos → Photos | Yes | No | App functionality (document upload) | Optional |
| Files and docs | Yes | No | App functionality (documents, results files) | Required for activation |
| Health info (visit result files) | Yes | No | App functionality | Required per visit |
| Device or other IDs (FCM token) | Yes | No | App functionality (notifications) | Optional |
| Crash logs / diagnostics | **No today** — change if Crashlytics is added | — | — | — |

Not collected: financial info, contacts, calendar, SMS/call logs, audio, browsing history, biometrics, advertising ID.

## Part 3 — Apple App Privacy labels

Data **linked to the user**, not used for tracking: Contact Info (name, email, phone), Identifiers (user ID, device ID/FCM token), Precise Location, Photos or Videos, Other User Content (documents/result files), Health & Fitness (visit result files — **CONFIRM** classification). Tracking: **No**. Purposes: App Functionality (and Account Management for contact info).

Permission strings are in `ios/Runner/Info.plist` (location when-in-use, camera, photo library).
Export compliance: HTTPS only → exempt (`ITSAppUsesNonExemptEncryption` can be set to `false`).
