import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/widgets/game_background.dart';
import '../../data/models/game_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Future<void> _save(AppServices services, GameSettings next) async {
    await services.progress.updateSettings(next);
    services.applySettings();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), backgroundColor: Colors.transparent),
      extendBodyBehindAppBar: true,
      body: GameBackground(
        child: ListenableBuilder(
          listenable: services.progress,
          builder: (context, _) {
            final s = services.progress.settings;
            return ListView(
              children: [
                SwitchListTile(
                  title: const Text('Sound effects'),
                  value: s.sound,
                  onChanged: (v) => _save(services, s.copyWith(sound: v)),
                ),
                SwitchListTile(
                  title: const Text('Music'),
                  value: s.music,
                  onChanged: (v) => _save(services, s.copyWith(music: v)),
                ),
                SwitchListTile(
                  title: const Text('Vibration'),
                  value: s.haptics,
                  onChanged: (v) => _save(services, s.copyWith(haptics: v)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
