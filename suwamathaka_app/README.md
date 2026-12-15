# SuwaMathaka (සුවමතක) — Senior Citizen Medication Reminder App

An accessibility-first, trilingual (**Sinhala / සිංහල**, **Tamil / தமிழ்**, **English**) Flutter application designed for elderly citizens in Sri Lanka (ages 60–85+) and their family caregivers.

---

## Key Features
- **Accessibility-First Design**: Minimum `20sp` body text, `28sp–34sp` headers, high-contrast Cream (`#FAF9F6`) & Deep Charcoal (`#1A1A1A`) palette, Emerald Green (`#1B7A43`) and Warm Amber (`#D97706`) action buttons, haptic feedback, and zero clutter.
- **Trilingual + Voice Prompts**: Instant top-bar toggle between Sinhala, Tamil, and English with `flutter_tts` voice readout + optional local MP3 voice cues.
- **Visual Pill Identification**: High-prominence pill/packet photos, plain-language visual descriptions (e.g., *"රතු පාට පොඩි පෙත්ත - 1යි"*), and meal timing badges (Before / After / With Meal).
- **Full-Screen Call-Style Alarm**: Incoming-call style reminder with only two giant buttons (**TAKEN / බිව්වා** and **SNOOZE 15 MIN / පස්සේ**), max 2 snoozes before caregiver escalation.
- **Offline-First Storage**: Hive + SharedPreferences caching with automatic `connectivity_plus` sync queue to Supabase.
- **Zero-Password Senior Onboarding**: 6-digit pairing code + QR code via Supabase Anonymous Auth, plus direct local setup mode.
- **Caregiver Escalation & Refill Alerts**: Automatic `stock_count` decrement, `<= 3 days` refill warning with one-tap caregiver notification, missed-dose Edge Function webhook, and next clinic date card.

---

## Setup Instructions

### 1. Option A — Google Project IDX (Cloud IDE, Zero Local Setup)
1. Push this `suwamathaka_app/` folder to a GitHub repository (or open directly in [idx.google.com](https://idx.google.com)).
2. Select **Flutter** workspace template or open the folder in IDX.
3. Run:
   ```bash
   flutter pub get
   flutter run -d web-server   # or Chrome preview
   ```

### 2. Option B — Local Flutter SDK Setup (Windows / macOS / Linux)
1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Flutter `3.24+`, Dart `3.4+`).
2. Verify installation:
   ```bash
   flutter doctor
   ```
3. Navigate to `suwamathaka_app/` and fetch packages:
   ```bash
   cd suwamathaka_app
   flutter pub get
   ```
4. If platform folders (`android/`, `ios/`, `web/`) were not generated yet, initialize them without overwriting `lib/`:
   ```bash
   flutter create . --org lk.suwamathaka
   ```
5. Run in Chrome (for quick UI preview using built-in mock/web alarm fallback):
   ```bash
   flutter run -d chrome
   ```

---

## Supabase Backend Setup
1. Create a free project at [supabase.com](https://supabase.com).
2. Open **SQL Editor** and execute `supabase/schema.sql`.
3. Enable **Anonymous Sign-Ins** under **Authentication → Providers → Anonymous**.
4. Pass your Supabase credentials at build/run time using `--dart-define`:
   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
   ```
   > **Note:** If `--dart-define` values are omitted, the app automatically runs in **Offline Demo Mode** with sample Sri Lankan senior medications so you can preview every screen immediately.

---

## Android Native Permissions & Exact Alarm Setup
When building for physical Android devices (Android 12+ / API 31+), add the following permissions to `android/app/src/main/AndroidManifest.xml` (see detailed notes in `lib/services/alarm_service.dart`):

```xml
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />
<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

Inside `<activity android:name=".MainActivity" ...>`, add:
```xml
android:showWhenLocked="true"
android:turnScreenOn="true"
```

To wire native exact alarms for production Android builds, add `android_alarm_manager_plus` and `flutter_local_notifications` and implement `NativeAndroidAlarmService` against the `AlarmService` interface in `lib/services/alarm_service.dart`.
