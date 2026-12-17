# Campus Medresa

Flutter foundation for the Campus Medresa student app. The current scope is app setup, onboarding, navigation, shared infrastructure, and feature-layer directories; feature data and backend behavior are intentionally not implemented.

## Architecture

Code is organized by feature under `lib/features`. Each feature owns its `presentation`, `domain`, and `data` layers. Presentation depends on domain contracts; data implements those contracts. Shared networking, routing, theme, errors, constants, and reusable widgets live under `lib/core`. Avoid importing another feature's data layer; share stable contracts through domain only when a real cross-feature need exists.

Riverpod is used for dependency injection and reactive state. Add providers only when a feature or dependency needs them. GoRouter owns app navigation. There are no authentication routes, guards, or assumed student data.

## Dependencies

- `flutter_riverpod`: dependency injection and reactive state.
- `go_router`: declarative routes and navigation.
- `dio`: configurable REST client.
- `freezed_annotation` and `freezed`: immutable model annotations and generation.
- `json_annotation` and `json_serializable`: JSON model annotations and generation.
- `build_runner`: runs the model code generators.
- Flutter `flutter_localizations` with ARB: localization without another runtime package.

PDF, audio, and file-storage packages are deferred until those features are implemented. `pdfrx` is a cross-platform PDF option to evaluate; `just_audio` supports streaming and local playback; `path_provider` supplies app-private file locations. Downloads can initially use Dio with path_provider, avoiding a dedicated downloader until background/resume requirements are known.

## Localization

English and Amharic translations live in `lib/l10n/arb`. Flutter generates the typed API into `lib/l10n/generated` using `l10n.yaml`. The system locale is used when supported, with English as the fallback. Add a locale by adding an ARB file with the same message keys.

## API configuration

The Dio client reads `API_BASE_URL` at build time. When it is not provided the app
falls back to the local API: `http://10.0.2.2:5000` on the Android emulator and
`http://localhost:5000` elsewhere. Point it at a real host with:

```powershell
flutter run --dart-define=API_BASE_URL=https://your-api-host
```

The app registers itself as a device installation on first launch and stores the
returned installation secret in `shared_preferences`. That secret authorizes
profile and notification requests. `ApiErrorInterceptor` attaches a user-safe
`AppException` to Dio errors, which the feature providers surface as
loading/error/data states.

## Development commands

```powershell
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```

Run code generation again after adding Freezed or JSON-serializable models. Generated localization and model files should be checked in with the source that requires them.

## Backend integration

The mobile app is wired to the Express/Prisma API in `../api`:

- Home uses `GET /api/dashboard`.
- Qirat uses the kitab, material-file and announcement endpoints.
- Events use the events endpoints; schedules use the weekly/date endpoints.
- Notifications use the installation-authorized notification endpoints.
- Profile settings use `GET`/`PATCH /api/profiles`.

Start the API first (`api/.env` from `api/.env.example`, then `npm install`,
`npm run db:deploy`, `npm run db:seed`, `npm run dev`).

## Getting Started




