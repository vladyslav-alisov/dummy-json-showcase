Each feature lives under lib/features/<feature>/ and is split into three layers:
domain/ — pure models, sealed states, value objects, repository interfaces. No Flutter imports.
data/ — concrete services, repositories, and data sources (DB, network, platform). May depend on domain/.
presentation/ — widgets and controllers that manage UI state, such as ChangeNotifier and Riverpod notifiers. May depend on domain/ and data/.
Shared cross-feature code goes under lib/core/ (e.g. core/theme).

Organize each feature's data layer into these folders.

- `data_sources/` contains services that access APIs, databases, or platform facilities.
- `models/` contains request, response, and storage models.
- `repositories/` contains implementations of domain repository interfaces.

Keep widgets separated into logical files by responsibility. Do not stack a whole feature's unrelated widgets into one large file.
Organize widget files by hierarchy: sibling widgets live in the same folder; a composite widget made of multiple widgets gets its own folder containing only its direct subwidgets, with deeper folders for nested composites and shared/ only for helpers reused within that group.

## Dependency injection

Use `get_it` to register and resolve app dependencies. `main()` calls
`configureDependencies()` in `lib/dependencies.dart` before `runApp()`.

- Register app-wide repositories as singletons under their domain interfaces.
  Keep concrete implementations in the feature's `data/` layer and keep
  `get_it` out of the domain layer.
- Register controllers that own screen state as factories. Assemble their
  dependencies in the factory registration.
- Resolve a controller once in the widget state that owns it. That state
  disposes the controller when it unmounts.
- Register app-wide ChangeNotifiers as factories. Resolve them in the owning
  `ChangeNotifierProvider` so Provider manages disposal.
- In widget tests that bypass `main()`, configure dependencies before pumping
  the app and reset the locator during teardown.


