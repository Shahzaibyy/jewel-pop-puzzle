import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/game_background.dart';
import '../../domain/progression/gem_collection.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    return Scaffold(
      appBar: AppBar(title: const Text('Gem Collection'), backgroundColor: Colors.transparent),
      extendBodyBehindAppBar: true,
      body: GameBackground(
        child: ListenableBuilder(
          listenable: progress,
          builder: (context, _) {
            final collection = GemCollection(progress.progress.gemPieces);
            return GridView.count(
              padding: const EdgeInsets.all(20),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (final gem in Gemstone.values)
                  _GemCard(
                    name: gem.name.toUpperCase(),
                    pieces: collection.piecesOf(gem),
                    active: collection.active == gem,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GemCard extends StatelessWidget {
  const _GemCard({required this.name, required this.pieces, required this.active});

  final String name;
  final int pieces;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final unlocked = pieces == GemCollection.piecesPerGem;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active || unlocked ? AppColors.outline : AppColors.textMuted,
          width: active ? 2.5 : 1,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            unlocked ? Icons.diamond : Icons.lock_outline,
            size: 40,
            color: unlocked ? AppColors.gold : AppColors.textMuted,
          ),
          const SizedBox(height: 8),
          Text(name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: pieces / GemCollection.piecesPerGem,
            color: AppColors.gold,
            backgroundColor: AppColors.background,
          ),
          const SizedBox(height: 4),
          Text('$pieces / ${GemCollection.piecesPerGem} pieces'),
        ],
      ),
    );
  }
}
