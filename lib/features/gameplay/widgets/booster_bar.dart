import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/puzzle/booster.dart';

/// Bottom booster row. Counts come from player progress.
class BoosterBar extends StatelessWidget {
  const BoosterBar({super.key, required this.counts, required this.onUse});

  final Map<Booster, int> counts;
  final void Function(Booster booster) onUse;

  static const _items = [
    (Booster.hint, Icons.lightbulb_outline, 'Hint'),
    (Booster.undo, Icons.undo, 'Undo'),
    (Booster.extraSlots, Icons.add_box_outlined, '+4 Slots'),
    (Booster.hammer, Icons.gavel, 'Hammer'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          for (final (booster, icon, label) in _items)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _BoosterButton(
                  icon: icon,
                  label: label,
                  count: counts[booster] ?? 0,
                  onTap: () => onUse(booster),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BoosterButton extends StatelessWidget {
  const _BoosterButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Badge(
                label: Text('$count'),
                backgroundColor: AppColors.gold,
                textColor: AppColors.background,
                child: Icon(icon, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
