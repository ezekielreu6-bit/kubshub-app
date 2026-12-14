# KubsHub Flutter App

Modern Flutter client for **KubsHub** — anime community social platform.

## Screens (complete UI skeleton)

- Splash (Assemble logo animation)
- Auth
- Main bottom nav (Home / Wallpapers / Upload / Inbox / Profile)
- Feed + Stories row
- Shorts viewer
- Wallpapers grid
- Upload / Create
- Inbox → Chat detail
- Profile (with Edit Profile, Following, Pro)
- View Profile
- Search
- Shop
- Settings (with 2FA/TOTP section)
- Premium / KUBS Pro
- Story viewer
- Edit Profile

All screens match the dark purple aesthetic from the web samples and are structured like the existing Kotlin Android app.

## Loading animation

`lib/widgets/kubs_hub_loader.dart`

- Full (with wordmark) → splash & general loading
- Compact (`showWordmark: false`) → pull-to-refresh & inline

## GitHub Workflows

- **Build APK** (`.github/workflows/build-apk.yml`) — builds a release APK on push to `main` or manual dispatch. Artifact uploaded.
- **Scaffold Notification Files** (`.github/workflows/scaffold-notifications.yml`) — manually trigger to generate the notification model, service, and screen stubs (ready for the next step).

## Backend

Point `ApiService.baseUrl` at your hosted backend when ready. TOTP and most endpoints are already prepared.

## Next

Notifications (in-app + push) once screens are confirmed complete.
