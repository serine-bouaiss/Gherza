# Local database (sqflite)

Packages: `sqflite` and `path` (already in pubspec.yaml).

## Files in this folder (lib/data/local/)
| File | What it does |
|------|--------------|
| gherza_database.dart | Opens `gherza.db`, creates tables projects / pins / yarns / tools |
| project_dao.dart | getProjects(), getProject(id), saveProject(project), deleteProject(id) |
| pin_dao.dart     | getPins(), isPinned(id), savePin(id), deletePin(id) |
| yarn_dao.dart    | getYarns(), saveYarn(yarn), deleteYarn(id) |
| tool_dao.dart    | getTools(), saveTool(tool), deleteTool(id) |

Projects use `Project` from `lib/models.dart`. Yarns and tools use the
Stash page's `YarnItem` / `ToolItem` from `lib/screens/stash/stash_models.dart`.

## How the app uses it

    screens  ->  cubits (lib/cubits)  ->  repositories (lib/data/repositories)  ->  DAOs (here)

Screens never call the DAOs. A Cubit changes its state and asks its
repository to save; the repository calls the DAO. For example, pinning a
pattern: `PinsCubit.toggle(id)` -> `PinsRepository.pin(id)` -> `PinDao.savePin(id)`.

## Versions
- **1**: first version (Hind).
- **2**: `yarns` and `tools` store what the Stash page shows (color name and
  color, weight like "Medium (4)", quantity + unit, tool notes and count, and
  `added_at` so the list stays newest first and Undo puts an item back in
  place). Phones with version 1 are upgraded automatically; the version 1
  yarns / tools tables were never used by the app, so nothing is lost.

To change the tables later: raise `_version` in gherza_database.dart and add an
`if (oldVersion < N)` block in `_onUpgrade`.

Projects and pins saved by older versions of the app (SharedPreferences) are
copied into the database once, the first time the new version starts.

`sqflite` does not run on Flutter web: on web the app works but saves nothing.
Use Android or iOS to test.
