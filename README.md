# Flutter Take-Home Assignment

A Flutter app using [DummyJSON](https://dummyjson.com/docs) with authentication, product pagination, search, product details and optimistic deletion.

## Getting started

```bash
flutter pub get
flutter run
```

The app uses `https://dummyjson.com` by default, even when both env files are absent. To use a different API URL, copy `assets/config/.env.default` to `assets/config/.env` and edit `API_BASE_URL`. If you already have a project-root `.env` override, move it to `assets/config/.env`.

Test credentials: `emilys` / `emilyspass`

Run tests:

```bash
flutter test
```

The three main test scenarios are token refresh, search race conditions and failed deletion.

## Technical decisions

- **Architecture:** simplified layered architecture with a feature-first folder structure. Familiar, easy to navigate and suitable for a small application.
- **Dependencies:** kept to a minimum — `dio` for networking, `provider` for state management, `get_it` for centralized dependency registration, `flutter_secure_storage` for tokens and `flutter_dotenv` for configuration.
- **Navigation:** Flutter's built-in Navigator is sufficient for the app's simple navigation flow.
- **Deletion:** removed products are tracked in memory because DummyJSON only simulates deletion. Failed deletions restore the product.
- **UI:** prioritized functionality and clear loading, empty and error states over visual polish.

## AI-assisted development

1. Installed Flutter, Dart and relevant dependency-specific agent skills where available.
2. Defined project constraints in `AGENTS.md` and architecture rules in `ARCHITECTURE.md`.
3. Planned and revised each feature with ChatGPT, breaking it into smaller tasks.
4. Used Codex to implement tasks individually in separate sessions to keep context focused.
5. Reviewed the generated code after each task, questioned decisions and made corrections where needed.
6. Manually tested functionality on a simulator.

### What I changed during review

- Improved the data-layer folder structure and updated `ARCHITECTURE.md`.
- Introduced a dedicated environment service instead of accessing dotenv directly in the interceptor.
- Added an explicit registration key to distinguish the two Dio instances.
- Removed the misleading error shown when there was no saved session to restore, while retaining actual login errors.
- Added the missing domain layer for the products feature.
- Removed redundant `top: true` from SafeArea where the AppBar already handles the top inset.

## What I would do next

- Expand automated test coverage, particularly for concurrent token refresh, session restoration and pagination.
- Add widget and integration tests.
- Improve UI design and accessibility.
- Set up CI for formatting, static analysis and tests.
