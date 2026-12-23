import 'package:material_ui/material_ui.dart';

import '../../core/widgets/game_background.dart';
import '../../core/widgets/ui_kit.dart';

/// Back button, gold title and a right-hand pill: the header used by
/// Achievements, Collection, Lucky Boosts and Mystery Boosts.
class SubScreenScaffold extends StatelessWidget {
  const SubScreenScaffold({
    super.key,
    required this.title,
    required this.trailing,
    required this.child,
  });

  final String title;
  final Widget trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  SquareIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.of(context).pop()),
                  Expanded(child: GoldTitle(title, size: 22)),
                  trailing,
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
