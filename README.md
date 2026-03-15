# Nexxus App

Flutter clean-architecture starter configured with:

- `flutter_bloc`
- `equatable`
- `get_it`
- `drift`
- `dio`
- `talker` (via reusable `app_logger` package)

## Documentation

Detailed team docs are in [`docs/`](docs/README.md):

- onboarding
- architecture
- auth/access strategy
- workspace automation scripts
- feature development playbook
- testing/release checklist
- team collaboration guide
- firebase and signing setup

## Automation Scripts

Workspace automation scripts are under `scripts/` (see [`docs/workspace-automation.md`](docs/workspace-automation.md)).

Common commands:

```bash
make pub-get
make analyze
make test
make check
make install-hooks
make env-init ENV=development
make setup-dev
make secret-scan
make deps-outdated
make deps-upgrade
make prepare-firebase FLAVOR=development
```

First-time contributor setup:

```bash
make setup-dev
```

Scaffolding commands:

```bash
make create-package NAME=app_analytics
make create-feature NAME=campaigns ENTITY=Campaign
make create-feature NAME=campaigns ENTITY=Campaign PRINT_DI=1
make create-feature NAME=campaigns ENTITY=Campaign PRINT_ROUTER=1
```

## Workspace setup

This repository uses **Dart pub workspace** (no melos).

```text
workspace members:
- packages/app_core
- packages/app_logger
- packages/app_network
- packages/app_storage
- packages/app_ui_kit
```

Run dependency resolution from workspace root:

```bash
flutter pub get
```

## Project structure

```text
lib/
  app/
    bootstrap/
      bootstrap.dart
      startup_logger.dart
      startup_runner.dart
      startup_task.dart
    app.dart
    config/
      app_config.dart
      app_environment.dart
    di/
      modules/
    router/
  core/
    database/
  features/
    campaigns/
      data/
      di/
      domain/
      presentation/
    coupons/
    loyalty/
    notifications/
    more/
packages/
  app_core/
    lib/
      app_core.dart
  app_logger/
    lib/
      app_logger.dart
  app_network/
    lib/
      app_network.dart
  app_storage/
    lib/
      app_storage.dart
  app_ui_kit/
    lib/
      app_ui_kit.dart
```

## Generate Drift files

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Remote API base URL

Use compile-time variables (`--dart-define`) for environment and backend URL:

```bash
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=https://your-api.example.com/v1
```

Defaults:

- `APP_ENV=production`
- `API_BASE_URL`:
  - `development`: `https://dev-api.nexxus.app/v1`
  - `staging`: `https://staging-api.nexxus.app/v1`
  - `production`: `https://api.nexxus.app/v1`
- `ENABLE_SAMPLE_SEED_DATA=true` for non-production, `false` for production
- `ENABLE_VERBOSE_STARTUP_LOGS=true` for non-production, `false` for production
- `AUTH_GATE_MODE=rewards_only` (legacy alias of optional login)

## Optional `.env` support (Envied)

You can optionally provide a local `.env` file (via `envied`) in addition to `--dart-define`.

Resolution order:

1. `--dart-define`
2. `.env` value
3. built-in default

Example:

```bash
make env-init ENV=development
make codegen
flutter run
```

Notes:

- `.env` is ignored by git.
- `.env.example` is committed as template.
- After changing `.env`, run `make codegen` (or `dart run build_runner build --delete-conflicting-outputs`).
- run `make secret-scan` before pushing code to catch accidentally committed secrets.
- `make secret-scan STAGED=1` needs local `gitleaks` installed.
- husky-managed pre-push hook runs staged secret scan automatically when `gitleaks` is installed locally.
- commit-msg hook enforces `commitlint.yaml` (commitlint_cli).

Auth gate modes:

- `optional`: no global redirects; protected screens use `LoginRequiredWrapper`
- `rewards_only`: legacy alias of optional login
- `required`: every non-auth route requires authentication

## Local-first sync strategy

- Repositories read from local Drift cache first.
- Repositories then try to sync from remote API (`dio`) and update local cache.
- If remote fails, cached local data is returned.

## Run app

```bash
flutter pub get
flutter run
```

### Run by flavor entrypoint

```bash
flutter run --flavor development -t lib/main_development.dart
flutter run --flavor staging -t lib/main_staging.dart
flutter run --flavor production -t lib/main_production.dart
```

Native flavor mapping:

- Android product flavors: `development`, `staging`, `production`
- iOS shared schemes: `development`, `staging`, `production`
- Android app id (development): `com.nexxus.app.dev`
- Android app id (staging): `com.nexxus.app.staging`
- Android app id (production): `com.nexxus.app`
- iOS bundle id (development): `com.nexxus.app.dev`
- iOS bundle id (staging): `com.nexxus.app.staging`
- iOS bundle id (production): `com.nexxus.app`

Firebase per flavor (git-ignored):

- Android source: `android/firebase/<flavor>/google-services.json`
- iOS source: `ios/firebase/<flavor>/GoogleService-Info.plist`
- Prepare command: `make prepare-firebase FLAVOR=development`
- iOS plist is copied by Xcode build phase: `[Nexxus] Copy Firebase plist`

CI release build workflow:

- `.github/workflows/release_build.yml` (manual trigger)
- supports Android/iOS per flavor
- supports optional signed iOS IPA (`sign_ios=true`)
- supports iOS export method selection (`ios_export_method`)
- setup details: `docs/firebase-and-signing.md`

Default `lib/main.dart` behavior:

- Debug/Profile: uses `development`
- Release: uses `production`

## Logging

- Reusable logger package: [`app_logger`](packages/app_logger)
- Registered as singleton in DI (`getIt<AppLogger>()`)
- Startup logs are routed through `AppLogger` + `talker`
- Scoped logging via `LoggerMixin` + `LogContext` (for tags like `[CampaignRepo]`)
- Development-only Talker DevTools screen: `More -> Open Log DevTools` (`/devtools/logs`)

## Shared packages

- Core abstractions package: [`app_core`](packages/app_core)
  - `Result`, `Either`, `Failures`, `Exceptions`, `UseCase`, `ResultBloc`
- Network package: [`app_network`](packages/app_network)
  - `ApiClient`, `DioFactory`, `NetworkConfig`, auth-ready `AuthInterceptor`
  - `AuthTokenStore` abstraction + `SecureAuthTokenStore`
  - refresh delegate hook and session-expired callback for upcoming auth feature
- Storage package: [`app_storage`](packages/app_storage)
  - `SharedPreferencesService` and `SecureStorageService`
  - `FlutterSecureStorageService` implementation for secure auth token storage
- UI kit package: [`app_ui_kit`](packages/app_ui_kit)
  - `AppTheme` + design tokens for shared styling

## Auth architecture

- `AuthBloc` is app-scoped and bootstrapped on startup with `AppStarted`.
- Session lifecycle events are supported: `AppStarted`, `LoggedIn`, `LoggedOut`, `SessionExpired`.
- `SessionExpired` is triggered by network interceptor callback when token refresh fails.
- Supported auth flows:
  - Phone OTP login/registration (`request OTP` + `verify OTP`)
  - Email/password login
  - Extensible method login (Google/Apple/Facebook/custom payload)
- Route gating:
  - `AppRouter` uses `AuthConfig` + `AuthService` to enforce optional vs mandatory login
  - Optional login uses `LoginRequiredWrapper` to show in-place login for protected screens
