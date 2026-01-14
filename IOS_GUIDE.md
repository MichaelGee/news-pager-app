# 🍎 iOS Development & Deployment Guide

## 1. Deploying to Physical iPhone

### Code Signing Setup (Free Apple ID)

Apple requires code signing to deploy to physical devices.

1.  **Open Project**: `open ios/Runner.xcworkspace`
2.  **Add Account**: Xcode -> Settings -> Accounts -> + -> Apple ID
3.  **Configure Signing**:
    *   Select **Runner** target in Xcode
    *   Go to **Signing & Capabilities** tab
    *   Check **Automatically manage signing**
    *   Select your **Team** (Personal Team)
    *   **IMPORTANT**: Change **Bundle Identifier** to something unique (e.g., `com.yourname.newspager`)
4.  **Trust Certificate**:
    *   On iPhone: Settings -> General -> VPN & Device Management
    *   Trust your Apple ID

### Pairing Device

1.  Connect iPhone via USB
2.  Xcode -> Window -> Devices and Simulators
3.  Right-click device -> **Pair** (Trust on iPhone popup)
4.  (Optional) Check "Connect via network" for wireless debugging

### Running the App

```bash
flutter run -d <your-device-id> \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=...
```

---

## 2. Troubleshooting Notorious iOS Issues

### ❌ "Push Notifications" Capability Missing

If you can't find "Push Notifications" in Xcode:
1.  **Select the TARGET, not Project**: Click "Runner" icon under TARGETS list on the left.
2.  **Check Account**: Ensure you are signed in and have a Team selected.
3.  **Scroll Down**: Click "+ Capability" and scroll manually; the search filters can be buggy.

### ❌ Build Error: "Non-modular header inside framework module"

If the build fails with firebase_messaging headers:
*   **Fix Applied**: We added `CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES = YES` to `ios/Flutter/Debug.xcconfig` and `Release.xcconfig`.
*   This allows the build to proceed despite the strict modular headers check.

### ❌ "Device not registered" / "Provisioning Profile" Errors

*   **Change Bundle ID**: The default `com.example` ID is often restricted. Change it to something unique.
*   **Re-login**: Remove and re-add your Apple ID in Xcode settings.

---

## 3. Simulator Limitations

*   **No Push Notifications**: Simulators generally cannot receive remote APNs notifications. You must use a physical device to test the full notification flow.
