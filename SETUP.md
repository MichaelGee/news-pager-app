# AI News Pager - Setup Guide

## ✅ Completed Steps

- [x] Flutter dependencies installed
- [x] Main.dart and notification service implemented
- [x] Supabase credentials configured
- [x] Run script created (`run.sh`)

---

## 🗄️ Database Setup (Supabase)

### 1. Run Migration
1.  Go to [Supabase SQL Editor](https://supabase.com/dashboard/project/injcwqbdnslntjzvvoki/sql)
2.  Copy content from `supabase_migrations/001_create_user_preferences.sql`
3.  Run the query to create `user_preferences` table

### 2. Verify Table
*   Check Table Editor for `user_preferences`.
*   Ensure RLS is enabled.

---

## 🔧 Required Setup Steps

### 1. Firebase Configuration Files

You need to add Firebase configuration files for both Android and iOS.

#### Option A: Download from Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project (or create a new one)
3. Add Android app:
   - Package name: `com.example.news_pager_app` (or your custom package)
   - Download `google-services.json`
   - Place at: `android/app/google-services.json`
4. Add iOS app:
   - Bundle ID: `com.example.newsPagerApp` (or your custom bundle)
   - Download `GoogleService-Info.plist`
   - Place at: `ios/Runner/GoogleService-Info.plist`

#### Option B: Use FCM Server Key (Web Push)

If you only have the FCM server key, you can use Firebase Web configuration:

1. Go to Firebase Console → Project Settings
2. Add a Web app
3. Copy the Firebase config object
4. We can configure it programmatically

---

### 2. Custom Sound Files

Add the `pager_beep` sound file for notifications.

#### Android

1. Create the raw resources directory:
   ```bash
   mkdir -p android/app/src/main/res/raw
   ```

2. Add your sound file:
   - File: `pager_beep.mp3` or `pager_beep.wav`
   - Location: `android/app/src/main/res/raw/pager_beep.mp3`

#### iOS

1. Convert sound to AIFF format (required for iOS):
   ```bash
   # If you have ffmpeg installed
   ffmpeg -i pager_beep.mp3 -acodec pcm_s16le pager_beep.aiff
   ```

2. Add to Xcode project:
   - Open: `ios/Runner.xcworkspace` in Xcode
   - Drag `pager_beep.aiff` into the project
   - Check "Copy items if needed"
   - Add to target: Runner

---

### 3. Android Permissions

Update `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Add these permissions -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
    
    <application
        android:label="AI News Pager"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        
        <!-- Add this meta-data for default notification channel -->
        <meta-data
            android:name="com.google.firebase.messaging.default_notification_channel_id"
            android:value="pager_alerts" />
        
        <!-- Existing activity and other content -->
    </application>
</manifest>
```

---

### 4. iOS Permissions

Update `ios/Runner/Info.plist`:

```xml
<dict>
    <!-- Existing keys -->
    
    <!-- Add background modes for notifications -->
    <key>UIBackgroundModes</key>
    <array>
        <string>remote-notification</string>
    </array>
</dict>
```

---

## 🚀 Running the App

### Quick Start (Using the run script)

```bash
./run.sh
```

This will run the app with your Supabase credentials automatically configured.

### Manual Run (With all options)

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://injcwqbdnslntjzvvoki.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImluamN3cWJkbnNsbnRqenZ2b2tpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgzMTIzOTYsImV4cCI6MjA4Mzg4ODM5Nn0.g0dv_-K_1F3z6mm_7DTHJVuksK9n6wDMRqCE0TpWol4
```

---

## 🧪 Testing Notifications

### 1. Get FCM Token

When you run the app, the FCM token will be displayed on the home screen. Copy it.

### 2. Send Test Notification

#### Option A: Firebase Console
1. Go to Firebase Console → Cloud Messaging
2. Click "Send your first message"
3. Enter title and body
4. Select "Single device"
5. Paste the FCM token
6. Send

#### Option B: Using curl (with your FCM Server Key)

```bash
curl -X POST https://fcm.googleapis.com/fcm/send \
  -H "Authorization: key=BNx8MBOyIA8LOkq86Uv5psLGIxWXjG4XvA6gJDGwPX1YJHoFpdiSnvbuY_rLTMBIxNRUBQ-GzHbjlHZjcoPCh3E" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "YOUR_FCM_TOKEN_HERE",
    "notification": {
      "title": "🚨 PAGER ALERT",
      "body": "Breaking: AI discovers new vulnerability",
      "sound": "pager_beep"
    },
    "data": {
      "url": "https://example.com/article/123"
    }
  }'
```

Replace `YOUR_FCM_TOKEN_HERE` with the token from the app.

---

## 📊 Verify Supabase Integration

### Check Token Sync

After running the app and logging in, check your Supabase database:

```sql
SELECT user_id, fcm_token, updated_at 
FROM user_preferences 
ORDER BY updated_at DESC;
```

The FCM token should be automatically synced to this table.

---

## 🐛 Troubleshooting

### Issue: "No Firebase App '[DEFAULT]' has been created"

**Solution**: Make sure you have added the Firebase configuration files:
- Android: `android/app/google-services.json`
- iOS: `ios/Runner/GoogleService-Info.plist`

### Issue: Custom sound not playing

**Solution**: 
- Android: Verify `pager_beep.mp3` is in `android/app/src/main/res/raw/`
- iOS: Verify `pager_beep.aiff` is added to Xcode project
- iOS: Sound must be in AIFF, WAV, or CAF format (not MP3)

### Issue: Notifications not appearing

**Solution**:
- Check notification permissions are granted
- For Android 13+, ensure POST_NOTIFICATIONS permission is granted
- For iOS, check notification settings in device Settings app

---

## 📝 Next Steps

1. **Add Firebase config files** (see step 1 above)
2. **Add custom sound files** (see step 2 above)
3. **Update platform permissions** (see steps 3 & 4 above)
4. **Run the app**: `./run.sh`
5. **Test notifications** using Firebase Console or curl

---

## 🔑 Your Credentials (Reference)

```
SUPABASE_URL=https://injcwqbdnslntjzvvoki.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
FCM_SERVER_KEY=BNx8MBOyIA8LOkq86Uv5psLGIxWXjG4XvA6gJDGwPX1YJHoFpdiSnvbuY_rLTMBIxNRUBQ-GzHbjlHZjcoPCh3E
```

These are already configured in `run.sh` for easy access.
