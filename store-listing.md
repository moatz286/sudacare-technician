# SudaCare Technician — store listing (paste-ready)

Android package / iOS bundle: `io.sudacare.technician` · Default language: Arabic (ar) · Translation: English (en-US)
Category: Medical · Content rating: Everyone / 4+ (no user-generated public content) · Price: Free

## Arabic (default)

### App name (max 30)
```
سودا كير للفنيين
```

### Short description (max 80)
```
استقبل طلبات الزيارات المنزلية للأشعة وأدِرها من هاتفك
```

### Full description (max 4000)
```
سودا كير للفنيين هو تطبيق فنيي الأشعة المستقلين لاستقبال طلبات الزيارات المنزلية (الأشعة المحمولة بالموجات فوق الصوتية وغيرها) وإدارتها من هاتفك.

ماذا يمكنك أن تفعل؟

• سجّل وتوثّق
أنشئ حسابك وارفع رخصتك وشهاداتك للتحقق، وتابع حالة المراجعة.

• تحكّم في توفرك
فعّل أو أوقف توفرك للعمل، وحدّد ما إذا كان لديك جهاز أشعة محمول.

• استقبل العروض
تصلك إشعارات فورية بطلبات الزيارة القريبة منك، ويمكنك قبولها أو رفضها.

• أدِر زيارتك خطوة بخطوة
من "في الطريق" إلى "قيد التنفيذ" ثم "مكتملة"، مع فتح الوجهة في خرائط جوجل.

• ارفع نتائج الفحص
أرفق ملف النتائج الناتج عن جهاز الأشعة مباشرة بالزيارة.

• سجل زياراتك
راجع زياراتك السابقة وتقييمك.

الخصوصية
تتم مشاركة موقعك مع المريض فقط أثناء توجهك إلى زيارة نشطة. لا يلتقط التطبيق صوراً للمرضى؛ ترفع فقط ملفات نتائج جهاز الأشعة. التطبيق متاح بالعربية والإنجليزية.

هذا التطبيق مخصص للفنيين المسجلين لدى منصة سودا كير. لا يقدّم التطبيق تشخيصاً طبياً.
```

## English (en-US translation)

### App name
```
SudaCare Technician
```

### Short description
```
Accept and manage home-visit imaging jobs from your phone
```

### Full description
```
SudaCare Technician is the app for independent imaging technicians to receive and manage home-visit jobs (portable ultrasound and more) from their phone.

What you can do

• Sign up and get verified
Create your account, upload your license and certificates for verification, and track the review status.

• Control your availability
Switch availability on or off and tell us whether you carry a portable scanner.

• Receive job offers
Get instant notifications for nearby visit requests and accept or decline them.

• Run each visit step by step
Move from "en route" to "in progress" to "completed", and open the destination in Google Maps.

• Upload scan results
Attach the export file from your scanning device directly to the visit.

• Keep a history
Review your past visits and your rating.

Privacy
Your location is shared with the patient only while you are en route to an active visit. The app never captures photos of patients; you only upload result files exported from your device. Available in Arabic and English.

This app is for technicians registered with the SudaCare platform. The app does not provide medical diagnosis.
```

## Reviewer notes (paste into Play "App access" and App Store "Review notes")

```
Login is by phone number + one-time code, and new accounts must be approved by an admin before they can receive jobs.
Demo account (pre-activated): phone 0905924389 (the app normalises it to 249905924389). Login code: <PASTE THE FIXED CODE HERE in the store console only — it lives in /home/mutaz/demo-accounts/sudacare-technician.txt and the TECHNICIAN_DEMO_OTP secret; never commit it>.
Backend: staging patient-registry (the demo login only works on staging). To see a job offer, an admin dispatches a test visit to this technician — contact <FILL IN>.
Location is only requested while the technician is en route to a visit. Camera/photos are used only to upload verification documents and scan result files.
```

## Release notes (v1.0.0)

- ar: `الإصدار الأول: سجّل، استقبل طلبات الزيارات المنزلية، وأدِرها.`
- en: `First release: sign up, receive home-visit jobs and manage them.`

## Assets still needed (not in repo)

- App icon 512×512 and feature graphic 1024×500 (Play). Source art: `assets/branding/`.
- Phone screenshots (4–8), plus iPhone 6.7"/6.9" screenshots for App Store. Take them from a real build with the demo account.
- Privacy policy URL and support URL/email — see `store-privacy-and-data-safety.md`.
