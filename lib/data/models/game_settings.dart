class GameSettings {
  const GameSettings({
    this.sound = true,
    this.voice = true,
    this.music = true,
    this.haptics = true,
    this.colorblind = false,
  });

  final bool sound;

  /// Spoken callouts on great moves, wins and losses.
  final bool voice;
  final bool music;
  final bool haptics;

  /// Draws a shape on every gem so colors never have to be told apart.
  final bool colorblind;

  GameSettings copyWith({bool? sound, bool? voice, bool? music, bool? haptics, bool? colorblind}) =>
      GameSettings(
        sound: sound ?? this.sound,
        voice: voice ?? this.voice,
        music: music ?? this.music,
        haptics: haptics ?? this.haptics,
        colorblind: colorblind ?? this.colorblind,
      );

  Map<String, dynamic> toJson() => {
    'sound': sound,
    'voice': voice,
    'music': music,
    'haptics': haptics,
    'colorblind': colorblind,
  };

  factory GameSettings.fromJson(Map<String, dynamic> json) => GameSettings(
    sound: json['sound'] as bool? ?? true,
    voice: json['voice'] as bool? ?? true,
    music: json['music'] as bool? ?? true,
    haptics: json['haptics'] as bool? ?? true,
    colorblind: json['colorblind'] as bool? ?? false,
  );
}
