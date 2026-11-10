# AF Herbals Mobile (Flutter)

Simplified mobile companion for the AF Herbals CRM. Same Supabase project and `orders` table as the web CRM.

## Features
- Login (Supabase Auth, token auto-refresh: no more "JWT expired")
- Animated dashboard: revenue today, status counters, status breakdown bar, 7-day chart
- Orders: search, status chips, **Today / Yesterday / date range** filters, pull to refresh, live sync
- Long-press to multi-select, **select all shown**, bulk status change, **bulk waybill print**
- Waybill preview (100x150mm, QR + barcode) and print to HiLabel / any printer via the system print dialog
- New order form

## Setup
```bash
cd afh_mobile
flutter create --org lk.afherbals --project-name afh_mobile .
flutter pub get
```
1. Open `lib/config.dart` and paste the anon key (the value of `SUPA_KEY` in the web CRM).
2. Android: add inside `<manifest>` of `android/app/src/main/AndroidManifest.xml`
   `<uses-permission android:name="android.permission.INTERNET"/>`
   and set `minSdkVersion 21` (or higher) in `android/app/build.gradle`.
3. `flutter run`  /  release APK: `flutter build apk --release`

## Notes
- Dates use the UTC date, same as the web CRM, so Today/Yesterday match the web results.
- Printing uses the Open Sans font (downloaded once, needs internet the first time). Tamil/Sinhala text in names or addresses needs a Tamil/Sinhala font added to the PDF theme.
- Roles (owner/staff/editor) are enforced by your Supabase RLS policies; the app does not hide buttons per role yet.
