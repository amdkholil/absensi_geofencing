class AppSettings {
  final double latTarget;
  final double lngTarget;
  final double radiusM;
  final String userName;

  AppSettings({
    required this.latTarget,
    required this.lngTarget,
    required this.radiusM,
    this.userName = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'lat_target': latTarget,
      'lng_target': lngTarget,
      'radius_m': radiusM,
      'user_name': userName,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      latTarget: double.tryParse(map['lat_target']?.toString() ?? '0.0') ?? 0.0,
      lngTarget: double.tryParse(map['lng_target']?.toString() ?? '0.0') ?? 0.0,
      radiusM: double.tryParse(map['radius_m']?.toString() ?? '100.0') ?? 100.0,
      userName: map['user_name']?.toString() ?? '',
    );
  }

  AppSettings copyWith({
    double? latTarget,
    double? lngTarget,
    double? radiusM,
    String? userName,
  }) {
    return AppSettings(
      latTarget: latTarget ?? this.latTarget,
      lngTarget: lngTarget ?? this.lngTarget,
      radiusM: radiusM ?? this.radiusM,
      userName: userName ?? this.userName,
    );
  }
}
