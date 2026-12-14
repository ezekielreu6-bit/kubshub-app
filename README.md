# KubsHub Flutter App

Modern Flutter client for **KubsHub** — anime community social platform.

Matches the visual language of the web samples and is inspired by the existing Kotlin Android app (shorts, wallpapers, shop, premium, TOTP, etc.).

## Logo & Loading

- Custom **Assemble** loading animation (`lib/widgets/kubs_hub_loader.dart`)
- Full version (with wordmark) for splash / general loading
- Small version (`showWordmark: false`) for pull-to-refresh and inline loaders

## Features (current + planned)

- Dark theme matching web (`#0a0a0f` / `#a78bfa`)
- Splash with animated logo
- Auth UI
- Bottom nav: Home · Wallpapers · Upload · Inbox · Profile
- Feed with stories row + post cards
- Shorts-style viewer
- Wallpapers grid
- Shop
- Settings with 2FA (TOTP) section ready for backend
- Search, Premium, Chat, Admin screens (scaffolded)

## Backend

Uses the existing **kubshub-backend** (Node/Express + Firebase).

Update the base URL in `lib/services/api_service.dart` when your host is ready:

```dart
static String baseUrl = 'https://YOUR-HOST/api';
```

TOTP endpoints are already wired:

- `GET /2fa/status`
- `POST /2fa/setup`
- `POST /2fa/enable`
- `POST /2fa/verify`
- `POST /2fa/disable`

## Getting started

```bash
flutter pub get
flutter run
```

## Next

- Notifications (push + in-app)
- Full Firebase Auth integration
- Real media upload (Cloudinary)
- Complete chat, stories, shop checkout, premium flows
