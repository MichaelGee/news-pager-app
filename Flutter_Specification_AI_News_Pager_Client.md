# Flutter Specification: AI News Pager Client

## 1. Core Tech Stack
- **Framework:** Flutter (Latest Stable)
- **State Management:** `flutter_riverpod` (for reactive dependency injection)
- **Backend:** `supabase_flutter` (Auth, Database, Edge Functions)
- **Messaging:** `firebase_messaging` (FCM) & `flutter_local_notifications`
- **Storage:** `shared_preferences` (for low-level app state)
----------
## 2. Directory Structure

Plaintext

    lib/
    ├── core/                # Global constants, themes, and sound assets
    ├── data/
    │   ├── models/          # Data classes (NewsItem, UserPreferences)
    │   ├── repositories/    # Logic for Supabase and FCM token syncing
    │   └── services/        # Wrapper for Firebase and Supabase SDKs
    ├── ui/
    │   ├── views/           # Screens (Login, PagerFeed, Settings)
    │   ├── widgets/         # Reusable UI components (NewsCard, CustomToggle)
    │   └── viewmodels/      # Business logic and state for each view
    └── main.dart            # Entry point & Background Message Handler
----------
## 3. High-Level Architecture

The app is divided into a **UI Layer** (Dumb Widgets) and a **Data Layer** (Logic & API).

----------
## 4. Technical Requirements for AI Agent

**4.1. Background Notification Handler**
Implement a top-level function in `main.dart` to handle "pager" alerts even when the app is terminated.

- **Logic:** When a message is received, trigger `flutter_local_notifications`.
- **Custom Sound:** Must reference `pager_beep` (located in `android/app/src/main/res/raw/` and iOS resources).

**4.2. Token Synchronization**

- **Requirement:** On successful login, the app must call `FirebaseMessaging.instance.getToken()`.
- **Action:** Upsert this token into the `user_preferences` table in Supabase under the current `auth.uid()`.

**4.3. The "Pager" UI (Minimalist)**

- **Theme:** Dark Background (#000000), "Matrix" Green Text (#00FF41).
- **Font:** Monospaced (e.g., `Roboto Mono`).
- **Components:**
    - **Feed View:** A `ListView` listening to a Supabase Stream on the `processed_news` table.
    - **Settings View:** Multi-select chips for categories; text field for comma-separated keywords.
----------
## 5. Implementation Roadmap for Agent
1. **Phase 1 (Config):** Initialize Firebase Core and Supabase Client. Configure Android `AndroidManifest.xml` and iOS `AppDelegate` for high-priority notifications.
2. **Phase 2 (Auth):** Build a simple Auth Repository using `supabase.auth`.
3. **Phase 3 (Preferences):** Build a ViewModel that writes `categories` and `keywords` arrays to the `user_preferences` table.
4. **Phase 4 (Feed):** Implement the `processed_news` list with "Pull to Refresh" and deep-linking to the original article URL.
----------
## 6. Security Specs
- **Keys:** Do not hardcode API keys. Use `--dart-define` or an `.env` file.
- **RLS:** Ensure the app handles Supabase **Row Level Security** errors gracefully (e.g., if a user tries to edit another user's preferences).

