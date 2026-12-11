Each feature lives under lib/features/<feature>/ and is split into three layers:
domain/ — pure models, sealed states, value objects, repository interfaces. No Flutter or Riverpod imports.
data/ — concrete services, repositories, and data sources (DB, network, platform). May depend on domain/.
presentation/ — widgets and Riverpod controllers (Notifier, AsyncNotifier, providers). May depend on domain/ and data/.
Shared cross-feature code goes under lib/core/ (e.g. core/theme).

Keep widgets separated into logical files by responsibility. Do not stack a whole feature's unrelated widgets into one large file.
Organize widget files by hierarchy: sibling widgets live in the same folder; a composite widget made of multiple widgets gets its own folder containing only its direct subwidgets, with deeper folders for nested composites and shared/ only for helpers reused within that group.


