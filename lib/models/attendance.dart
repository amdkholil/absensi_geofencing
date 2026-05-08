class Attendance {
  final int? id;
  final String name;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final String photoPath;
  final double distanceM;

  Attendance({
    this.id,
    required this.name,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.photoPath,
    required this.distanceM,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'photo_path': photoPath,
      'distance_m': distanceM,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'],
      name: map['name'],
      timestamp: DateTime.parse(map['timestamp']),
      latitude: map['latitude'],
      longitude: map['longitude'],
      photoPath: map['photo_path'],
      distanceM: map['distance_m'],
    );
  }
}
