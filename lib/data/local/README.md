# Local database (sqflite) – new files only

## 1. Packages (the only existing file you edit: pubspec.yaml)
    flutter pub add sqflite path
(or add `sqflite: ^2.4.1` and `path: ^1.9.0` under `dependencies:`)

## 2. Files in this folder (lib/data/local/)
| File | What it does |
|------|--------------|
| gherza_database.dart | Opens `gherza.db`, creates tables projects / pins / yarns / tools |
| project_dao.dart | getProjects(), getProject(id), saveProject(project), deleteProject(id) |
| pin_dao.dart     | getPins(), isPinned(id), savePin(id), deletePin(id) |
| yarn_dao.dart    | getYarns(), saveYarn(yarn), deleteYarn(id) |
| tool_dao.dart    | getTools(), saveTool(name), deleteTool(name) |

They use the existing `Project` and `Yarn` classes from `lib/models.dart` as they are.
`main.dart`, `app_state.dart` and the screens are NOT touched, so nothing changes
until someone calls these classes.

## 3. How AppState can use them later (example, not applied)
    final _projects = ProjectDao();  final _pins = PinDao();
    final _yarns = YarnDao();        final _tools = ToolDao();

    // load():
    projects.addAll(await _projects.getProjects());
    pins.addAll(await _pins.getPins());
    yarns.addAll(await _yarns.getYarns());
    tools.addAll(await _tools.getTools());

    // startProject():  _projects.saveProject(newProject);
    // incRow(p):       _projects.saveProject(p);
    // deleteProject(p):_projects.deleteProject(p.id);
    // togglePin(id):   pinned ? _pins.savePin(id) : _pins.deletePin(id);
    // addYarn(...):    _yarns.saveYarn(yarn);   deleteYarn(y): _yarns.deleteYarn(y.id);
    // addTool(n):      _tools.saveTool(n);      removeTool(n): _tools.deleteTool(n);

Note: AppState currently saves the same data with SharedPreferences. Switching
to the database needs a one-time copy of old data (or a fresh start), and
`sqflite` does not run on Flutter web (use Android/iOS/desktop for testing).
