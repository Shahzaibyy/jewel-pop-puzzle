import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/game_background.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Levels'), backgroundColor: Colors.transparent),
      extendBodyBehindAppBar: true,
      body: GameBackground(
        child: ListenableBuilder(
          listenable: services.progress,
          builder: (context, _) {
            final p = services.progress.progress;
            return GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: services.levels.levelCount,
              itemBuilder: (context, i) {
                final id = i + 1;
                final unlocked = id <= p.highestUnlocked;
                return _LevelTile(
                  id: id,
                  stars: p.starsFor(id),
                  unlocked: unlocked,
                  onTap: unlocked
                      ? () => Navigator.of(context).pushNamed(AppRoutes.play, arguments: id)
                      : null,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.id,
    required this.stars,
    required this.unlocked,
    this.onTap,
  });

  final int id;
  final int stars;
  final bool unlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: unlocked ? AppColors.surface : AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: unlocked ? AppColors.outline : AppColors.textMuted,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            unlocked
                ? Text('$id', style: Theme.of(context).textTheme.titleMedium)
                : const Icon(Icons.lock, color: AppColors.textMuted),
            const SizedBox(height: 4),
            Text(
              '★' * stars + '☆' * (3 - stars),
              style: const TextStyle(color: AppColors.gold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
