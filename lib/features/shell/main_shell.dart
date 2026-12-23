import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/game_background.dart';
import '../home/home_screen.dart';
import '../levels/levels_screen.dart';
import '../shop/shop_screen.dart';

enum ShellTab { home, levels, shop }

/// Home / Levels / Shop with the gold bottom bar from the design.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = ShellTab.home});

  final ShellTab initialTab;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late ShellTab _tab = widget.initialTab;

  void _select(ShellTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _tab.index,
                children: [
                  HomeScreen(onSelectTab: _select),
                  LevelsScreen(visible: _tab == ShellTab.levels),
                  const ShopScreen(),
                ],
              ),
            ),
            _BottomBar(tab: _tab, onSelect: _select),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.tab, required this.onSelect});

  final ShellTab tab;
  final ValueChanged<ShellTab> onSelect;

  static const _items = [
    (ShellTab.home, Icons.home_rounded, 'Home'),
    (ShellTab.levels, Icons.grid_view_rounded, 'Levels'),
    (ShellTab.shop, Icons.storefront_rounded, 'Shop'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: const BoxDecoration(
        color: Color(0xFF141226),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Row(
        children: [
          for (final (t, icon, label) in _items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: t == tab ? AppColors.goldDeep : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: t == tab ? const Color(0xFF3A2A00) : AppColors.textMuted,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: TextStyle(
                          color: t == tab ? const Color(0xFF3A2A00) : AppColors.textMuted,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
