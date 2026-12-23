import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Shared building blocks from the Figma design: gold pills, chunky 3D
/// buttons, gold-framed panels, square icon buttons and the coin icon.

const _label = TextStyle(
  color: AppColors.textPrimary,
  fontWeight: FontWeight.w800,
  letterSpacing: 0.6,
);

/// Dark pill with a gold border (coins, level, stars).
class GoldPill extends StatelessWidget {
  const GoldPill({super.key, required this.child, this.onTap, this.padding});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.outline, width: 1.6),
        ),
        child: DefaultTextStyle.merge(
          style: _label.copyWith(fontSize: 16),
          child: child,
        ),
      ),
    );
  }
}

class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gold, AppColors.goldDark],
        ),
        border: Border.all(color: const Color(0xFFFFE9A6), width: size * 0.06),
      ),
      child: Text(
        r'$',
        style: TextStyle(
          color: const Color(0xFF5A3D00),
          fontSize: size * 0.62,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}

class CoinPill extends StatelessWidget {
  const CoinPill({super.key, required this.coins, this.onTap});
  final int coins;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GoldPill(
    onTap: onTap,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CoinIcon(),
        const SizedBox(width: 7),
        Text(formatCount(coins)),
      ],
    ),
  );
}

class GemPill extends StatelessWidget {
  const GemPill({super.key, required this.gems});
  final int gems;

  @override
  Widget build(BuildContext context) => GoldPill(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.diamond, size: 18, color: Color(0xFF4FC3F7)),
        const SizedBox(width: 6),
        Text('$gems'),
      ],
    ),
  );
}

String formatCount(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

enum GameButtonStyle { green, gold, blue, red, dark, lilac }

/// Chunky button with a darker bottom lip and a press-down animation.
class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = GameButtonStyle.green,
    this.icon,
    this.height = 56,
    this.fontSize = 18,
  });

  final String label;
  final VoidCallback? onPressed;
  final GameButtonStyle style;
  final IconData? icon;
  final double height;
  final double fontSize;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _down = false;

  (Color, Color, Color) get _colors => switch (widget.style) {
    GameButtonStyle.green => (AppColors.success, AppColors.successDark, AppColors.textPrimary),
    GameButtonStyle.gold => (AppColors.goldDeep, const Color(0xFFB98A16), const Color(0xFF3A2A00)),
    GameButtonStyle.blue => (AppColors.blue, AppColors.blueDark, AppColors.textPrimary),
    GameButtonStyle.red => (AppColors.danger, AppColors.dangerDark, AppColors.textPrimary),
    GameButtonStyle.dark => (AppColors.surface, AppColors.outline, AppColors.textPrimary),
    GameButtonStyle.lilac => (AppColors.lilac, const Color(0xFFA49CD0), AppColors.surface),
  };

  @override
  Widget build(BuildContext context) {
    final (face, lip, text) = _colors;
    final enabled = widget.onPressed != null;
    const lipHeight = 4.0;
    final outlined = widget.style == GameButtonStyle.dark;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled
            ? (_) {
                setState(() => _down = false);
                widget.onPressed!();
              }
            : null,
        child: SizedBox(
          height: widget.height,
          child: Stack(
            children: [
              if (!outlined)
                Positioned.fill(
                  top: lipHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: lip,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 60),
                left: 0,
                right: 0,
                top: _down || outlined ? lipHeight : 0,
                bottom: _down || outlined ? 0 : lipHeight,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: outlined
                        ? null
                        : LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color.lerp(face, Colors.white, 0.12)!, face],
                          ),
                    color: outlined ? face : null,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: outlined ? AppColors.outline : Colors.white.withValues(alpha: 0.18),
                      width: outlined ? 1.6 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: text, size: widget.fontSize + 4),
                        const SizedBox(width: 10),
                      ],
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.label,
                            style: _label.copyWith(color: text, fontSize: widget.fontSize),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rounded square with a gold border (pause, back, settings).
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({super.key, required this.icon, required this.onTap, this.size = 48});
  final IconData icon;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(size * 0.28),
          border: Border.all(color: AppColors.outline, width: 1.6),
        ),
        child: Icon(icon, color: AppColors.gold, size: size * 0.5),
      ),
    );
  }
}

/// Gold-framed dark panel used by dialogs and cards.
class GoldPanel extends StatelessWidget {
  const GoldPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.highlight = false,
    this.color = AppColors.surface,
    this.radius = 26,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool highlight;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: highlight ? AppColors.gold : AppColors.outline.withValues(alpha: 0.85),
          width: highlight ? 2.4 : 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: highlight ? 0.25 : 0.08),
            blurRadius: highlight ? 24 : 14,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Gold display title ("SHOP", "LEVEL 4 COMPLETE!").
class GoldTitle extends StatelessWidget {
  const GoldTitle(this.text, {super.key, this.size = 30, this.align = TextAlign.center});
  final String text;
  final double size;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE9A6), AppColors.goldDeep],
      ).createShader(r),
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          color: Colors.white,
          fontSize: size,
          fontWeight: FontWeight.w900,
          height: 1.15,
          letterSpacing: 0.4,
          shadows: const [Shadow(color: Color(0x88000000), offset: Offset(0, 3), blurRadius: 6)],
        ),
      ),
    );
  }
}

/// Row of 3 stars, earned ones gold.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 22, this.big = false});
  final int stars;
  final double size;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.08),
            child: i < stars
                ? Image.asset(
                    'assets/images/ui/star_gold.png',
                    width: big && i == 1 ? size * 1.3 : size,
                  )
                : Icon(
                    Icons.star_border_rounded,
                    size: big && i == 1 ? size * 1.3 : size,
                    color: AppColors.gold,
                  ),
          ),
      ],
    );
  }
}

/// Shows [child] as a centered modal over a dimmed, blurred backdrop.
Future<T?> showGamePanel<T>(BuildContext context, Widget child, {bool dismissible = true}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'Close',
    barrierColor: const Color(0xCC0B0A18),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    ),
    transitionBuilder: (_, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween(begin: 0.92, end: 1.0).animate(
          CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        ),
        child: child,
      ),
    ),
  );
}

/// Round gold "x" in the corner of a dialog.
class CloseBadge extends StatelessWidget {
  const CloseBadge({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.gold, width: 1.6),
      ),
      child: const Icon(Icons.close_rounded, color: AppColors.gold),
    ),
  );
}

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
}
