import 'package:flutter_test/flutter_test.dart';
import 'package:absensi_geofencing/models/app_settings.dart';

void main() {
  group('AppSettings Model', () {
    final settings = AppSettings(
      latTarget: -6.2000,
      lngTarget: 106.8166,
      radiusM: 100.0,
      userName: 'Ahmad',
    );

    test('toMap() returns correct map', () {
      final map = settings.toMap();

      expect(map['lat_target'], -6.2000);
      expect(map['lng_target'], 106.8166);
      expect(map['radius_m'], 100.0);
      expect(map['user_name'], 'Ahmad');
    });

    test('fromMap() parses double values stored as String (SQLite key-value pattern)', () {
      final map = {
        'lat_target': '-6.2000',
        'lng_target': '106.8166',
        'radius_m': '150.0',
        'user_name': 'Sari',
      };

      final result = AppSettings.fromMap(map);

      expect(result.latTarget, -6.2000);
      expect(result.lngTarget, 106.8166);
      expect(result.radiusM, 150.0);
      expect(result.userName, 'Sari');
    });

    test('fromMap() uses fallback defaults for null/missing values', () {
      final result = AppSettings.fromMap({});

      expect(result.latTarget, 0.0);
      expect(result.lngTarget, 0.0);
      expect(result.radiusM, 100.0);
      expect(result.userName, '');
    });

    test('fromMap() uses fallback for invalid numeric strings', () {
      final map = {
        'lat_target': 'invalid',
        'lng_target': null,
        'radius_m': '',
        'user_name': null,
      };

      final result = AppSettings.fromMap(map);

      expect(result.latTarget, 0.0);
      expect(result.lngTarget, 0.0);
      expect(result.radiusM, 100.0);
      expect(result.userName, '');
    });

    test('copyWith() overrides only specified fields', () {
      final updated = settings.copyWith(radiusM: 200.0, userName: 'Budi');

      expect(updated.latTarget, settings.latTarget);
      expect(updated.lngTarget, settings.lngTarget);
      expect(updated.radiusM, 200.0);
      expect(updated.userName, 'Budi');
    });

    test('copyWith() with no args returns identical values', () {
      final copy = settings.copyWith();

      expect(copy.latTarget, settings.latTarget);
      expect(copy.lngTarget, settings.lngTarget);
      expect(copy.radiusM, settings.radiusM);
      expect(copy.userName, settings.userName);
    });

    test('userName defaults to empty string', () {
      final s = AppSettings(latTarget: 0, lngTarget: 0, radiusM: 50);
      expect(s.userName, '');
    });
  });
}
