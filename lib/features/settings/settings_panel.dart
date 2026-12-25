import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models/game_settings.dart';

/// "Paused & Settings" from the design. Outside a level the game buttons
/// (Resume / Restart / Quit) are hidden.
Future<void> showSettingsPanel(
  BuildContext context, {
  VoidCallback? onResume,
  VoidCallback? onRestart,
  VoidCallback? onQuit,
}) {
  return showGamePanel<void>(
    context,
    _SettingsPanel(onResume: onResume, onRestart: onRestart, onQuit: onQuit),
    dismissible: onResume == null,
  );
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({this.onResume, this.onRestart, this.onQuit});

  final VoidCallback? onResume;
  final VoidCallback? onRestart;
  final VoidCallback? onQuit;

  bool get inGame => onResume != null;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final progress = services.progress;
    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final s = progress.settings;
        Future<void> update(GameSettings next) async {
          await progress.updateSettings(next);
          services.applySettings();
        }

        return GoldPanel(
          highlight: true,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 40),
                    Expanded(child: GoldTitle(inGame ? 'PAUSED & SETTINGS' : 'SETTINGS', size: 22)),
                    CloseBadge(
                      onTap: () {
                        Navigator.of(context).pop();
                        onResume?.call();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _Toggle(
                  icon: Icons.music_note_rounded,
                  label: 'Music',
                  value: s.music,
                  onChanged: (v) => update(s.copyWith(music: v)),
                ),
                _Toggle(
                  icon: Icons.volume_up_rounded,
                  label: 'Sound Effects',
                  value: s.sound,
                  onChanged: (v) => update(s.copyWith(sound: v)),
                ),
                _Toggle(
                  icon: Icons.record_voice_over_rounded,
                  label: 'Voice Callouts',
                  value: s.voice,
                  onChanged: (v) => update(s.copyWith(voice: v)),
                ),
                _Toggle(
                  icon: Icons.vibration_rounded,
                  label: 'Vibration',
                  value: s.haptics,
                  onChanged: (v) => update(s.copyWith(haptics: v)),
                ),
                _Toggle(
                  icon: Icons.visibility_rounded,
                  label: 'Colorblind Symbols',
                  trailing: '● ▲ ◆',
                  value: s.colorblind,
                  onChanged: (v) => update(s.copyWith(colorblind: v)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _SmallButton(
                      label: 'Language: EN',
                      onTap: () => showToast(context, 'More languages are coming soon'),
                    ),
                    const SizedBox(width: 10),
                    _SmallButton(
                      label: 'Replay Tutorial',
                      onTap: () async {
                        await progress.setTutorialDone(false);
                        if (context.mounted) showToast(context, 'The tutorial will play on level 1');
                      },
                    ),
                  ],
                ),
                FutureBuilder<bool>(
                  future: services.ads.privacyOptionsRequired(),
                  builder: (context, snap) => snap.data != true
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Row(
                            children: [
                              _SmallButton(
                                label: 'Ad privacy choices',
                                onTap: services.ads.showPrivacyOptions,
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _SmallButton(
                      label: 'Support',
                      onTap: () => _info(
                        context,
                        'Support',
                        'Stuck or found a bug? Write to the developer from the Play Store '
                            'listing page under "App support".',
                      ),
                    ),
                    const SizedBox(width: 10),
                    _SmallButton(
                      label: 'Privacy Policy',
                      onTap: () => _info(
                        context,
                        'Privacy Policy',
                        'Jewelwise keeps your progress on this device only. Ads are '
                            'served by Google AdMob, which may use your device\'s '
                            'advertising ID. We never sell personal data.\n\nFull policy: '
                            'shahzaibyy.github.io/jewelwise/privacy-policy',
                      ),
                    ),
                  ],
                ),
                if (inGame) ...[
                  const SizedBox(height: 16),
                  GameButton(
                    label: 'RESUME',
                    onPressed: () {
                      Navigator.of(context).pop();
                      onResume!();
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: GameButton(
                          label: 'RESTART',
                          style: GameButtonStyle.gold,
                          height: 50,
                          fontSize: 16,
                          onPressed: () {
                            Navigator.of(context).pop();
                            onRestart?.call();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GameButton(
                          label: 'QUIT TO MAP',
                          style: GameButtonStyle.red,
                          height: 50,
                          fontSize: 16,
                          onPressed: () {
                            Navigator.of(context).pop();
                            onQuit?.call();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _confirmDelete(context),
                  child: const Text(
                    'Delete My Data',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void _info(BuildContext context, String title, String body) {
    showGamePanel<void>(
      context,
      GoldPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GoldTitle(title, size: 22),
            const SizedBox(height: 12),
            Text(body, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15)),
            const SizedBox(height: 16),
            GameButton(label: 'OK', height: 48, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }

  static Future<void> _confirmDelete(BuildContext context) async {
    final services = AppScope.of(context);
    final ok = await showGamePanel<bool>(
      context,
      GoldPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GoldTitle('DELETE MY DATA?', size: 22),
            const SizedBox(height: 12),
            const Text(
              'All levels, stars, coins, gems and boosters on this device will be erased. '
              'This cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (ctx) => GameButton(
                label: 'DELETE',
                style: GameButtonStyle.red,
                height: 48,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ),
            const SizedBox(height: 10),
            Builder(
              builder: (ctx) => GameButton(
                label: 'CANCEL',
                style: GameButtonStyle.dark,
                height: 48,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await services.progress.reset();
    services.applySettings();
    if (context.mounted) showToast(context, 'Your data was deleted');
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF141226),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          if (trailing != null)
            Text(trailing!, style: const TextStyle(color: AppColors.gold, fontSize: 12)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF141226),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF3A3560)),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    ),
  );
}
