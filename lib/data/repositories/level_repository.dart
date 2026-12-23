import '../../domain/levels/level_catalog.dart';
import '../../domain/levels/level_def.dart';

/// Level access for the UI. Levels are generated deterministically by
/// [LevelCatalog] (and cached there), so there are no files to load.
class LevelRepository {
  int get levelCount => LevelCatalog.levelCount;

  Future<LevelDef> load(int id) async => LevelCatalog.level(id);

  LevelTier tierOf(int id) => LevelCatalog.tierOf(id);
}
