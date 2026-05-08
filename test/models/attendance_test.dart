import 'package:flutter_test/flutter_test.dart';
import 'package:absensi_geofencing/models/attendance.dart';

void main() {
  group('Attendance Model', () {
    final testTime = DateTime(2024, 6, 15, 8, 30, 0);

    final attendance = Attendance(
      id: 1,
      name: 'Budi Santoso',
      timestamp: testTime,
      latitude: -6.2000,
      longitude: 106.8166,
      photoPath: '/data/photos/test.jpg',
      distanceM: 45.5,
    );

    test('toMap() returns correct map', () {
      final map = attendance.toMap();

      expect(map['id'], 1);
      expect(map['name'], 'Budi Santoso');
      expect(map['timestamp'], testTime.toIso8601String());
      expect(map['latitude'], -6.2000);
      expect(map['longitude'], 106.8166);
      expect(map['photo_path'], '/data/photos/test.jpg');
      expect(map['distance_m'], 45.5);
    });

    test('fromMap() parses map correctly', () {
      final map = {
        'id': 2,
        'name': 'Siti Rahayu',
        'timestamp': '2024-06-15T09:00:00.000',
        'latitude': -6.1750,
        'longitude': 106.8270,
        'photo_path': '/data/photos/siti.jpg',
        'distance_m': 30.0,
      };

      final result = Attendance.fromMap(map);

      expect(result.id, 2);
      expect(result.name, 'Siti Rahayu');
      expect(result.timestamp, DateTime.parse('2024-06-15T09:00:00.000'));
      expect(result.latitude, -6.1750);
      expect(result.longitude, 106.8270);
      expect(result.photoPath, '/data/photos/siti.jpg');
      expect(result.distanceM, 30.0);
    });

    test('toMap() → fromMap() round-trip preserves all fields', () {
      final map = attendance.toMap();
      final restored = Attendance.fromMap(map);

      expect(restored.id, attendance.id);
      expect(restored.name, attendance.name);
      expect(restored.timestamp.toIso8601String(),
          attendance.timestamp.toIso8601String());
      expect(restored.latitude, attendance.latitude);
      expect(restored.longitude, attendance.longitude);
      expect(restored.photoPath, attendance.photoPath);
      expect(restored.distanceM, attendance.distanceM);
    });

    test('id is optional (nullable)', () {
      final noId = Attendance(
        name: 'Test',
        timestamp: testTime,
        latitude: 0,
        longitude: 0,
        photoPath: '',
        distanceM: 0,
      );
      expect(noId.id, isNull);
    });
  });
}
