import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Modal panel shared by pause, win and lose states.
class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.title,
    this.subtitle,
    this.stars,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  final String title;
  final String? subtitle;
  final int? stars;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final starCount = stars;
    return ColoredBox(
      color: const Color(0xAA000000),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outline, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (starCount != null)
                Text(
                  '★' * starCount + '☆' * (3 - starCount),
                  style: const TextStyle(color: AppColors.gold, fontSize: 40),
                ),
              Text(title, style: textTheme.headlineMedium, textAlign: TextAlign.center),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(subtitle!, style: textTheme.bodyMedium),
              ],
              const SizedBox(height: 20),
              FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: onSecondary,
                child: Text(secondaryLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
