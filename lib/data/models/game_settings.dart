class GameSettings {
  const GameSettings({
    this.sound = true,
    this.music = true,
    this.haptics = true,
  });

  final bool sound;
  final bool music;
  final bool haptics;

  GameSettings copyWith({bool? sound, bool? music, bool? haptics}) =>
      GameSettings(
        sound: sound ?? this.sound,
        music: music ?? this.music,
        haptics: haptics ?? this.haptics,
      );

  Map<String, dynamic> toJson() => {
    'sound': sound,
    'music': music,
    'haptics': haptics,
  };

  factory GameSettings.fromJson(Map<String, dynamic> json) => GameSettings(
    sound: json['sound'] as bool? ?? true,
    music: json['music'] as bool? ?? true,
    haptics: json['haptics'] as bool? ?? true,
  );
}
