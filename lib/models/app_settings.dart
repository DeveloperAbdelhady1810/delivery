class AppSettings {
  final bool isDark;
  final bool appSounds;
  final bool vibrations;
  final bool trackLocation;
  final bool autoAcceptOrders;
  final bool offlineMode;
  final bool dataSaver;

  const AppSettings({
    required this.isDark,
    required this.appSounds,
    required this.vibrations,
    required this.trackLocation,
    required this.autoAcceptOrders,
    required this.offlineMode,
    required this.dataSaver,
  });

  factory AppSettings.initial() => const AppSettings(
        isDark: false,
        appSounds: true,
        vibrations: true,
        trackLocation: true,
        autoAcceptOrders: false,
        offlineMode: false,
        dataSaver: false,
      );

  AppSettings copyWith({
    bool? isDark,
    bool? appSounds,
    bool? vibrations,
    bool? trackLocation,
    bool? autoAcceptOrders,
    bool? offlineMode,
    bool? dataSaver,
  }) {
    return AppSettings(
      isDark: isDark ?? this.isDark,
      appSounds: appSounds ?? this.appSounds,
      vibrations: vibrations ?? this.vibrations,
      trackLocation: trackLocation ?? this.trackLocation,
      autoAcceptOrders: autoAcceptOrders ?? this.autoAcceptOrders,
      offlineMode: offlineMode ?? this.offlineMode,
      dataSaver: dataSaver ?? this.dataSaver,
    );
  }

  Map<String, dynamic> toJson() => {
        'isDark': isDark,
        'appSounds': appSounds,
        'vibrations': vibrations,
        'trackLocation': trackLocation,
        'autoAcceptOrders': autoAcceptOrders,
        'offlineMode': offlineMode,
        'dataSaver': dataSaver,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        isDark: json['isDark'] ?? false,
        appSounds: json['appSounds'] ?? true,
        vibrations: json['vibrations'] ?? true,
        trackLocation: json['trackLocation'] ?? true,
        autoAcceptOrders: json['autoAcceptOrders'] ?? false,
        offlineMode: json['offlineMode'] ?? false,
        dataSaver: json['dataSaver'] ?? false,
      );
}

