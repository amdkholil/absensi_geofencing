import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:absensi_geofencing/data/database_helper.dart';
import 'package:absensi_geofencing/logic/settings_bloc.dart';
import 'package:absensi_geofencing/models/app_settings.dart';

class MockDatabaseHelper extends Mock implements DatabaseHelper {}

class FakeAppSettings extends Fake implements AppSettings {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeAppSettings());
  });

  late MockDatabaseHelper mockDb;

  final defaultSettings = AppSettings(
    latTarget: -6.2000,
    lngTarget: 106.8166,
    radiusM: 100.0,
    userName: '',
  );

  final updatedSettings = AppSettings(
    latTarget: -6.1750,
    lngTarget: 106.8270,
    radiusM: 200.0,
    userName: 'Ahmad',
  );

  setUp(() {
    mockDb = MockDatabaseHelper();
  });

  group('SettingsBloc', () {
    test('initial state: isLoading=true, settings=null', () {
      when(() => mockDb.getSettings())
          .thenAnswer((_) async => defaultSettings);
      final bloc = SettingsBloc(mockDb);
      expect(bloc.state.isLoading, isTrue);
      expect(bloc.state.settings, isNull);
      bloc.close();
    });

    group('LoadSettings', () {
      blocTest<SettingsBloc, SettingsState>(
        'emits [loading=true, loading=false+settings] from DB',
        build: () {
          when(() => mockDb.getSettings())
              .thenAnswer((_) async => defaultSettings);
          return SettingsBloc(mockDb);
        },
        act: (bloc) => bloc.add(LoadSettings()),
        expect: () => [
          predicate<SettingsState>((s) => s.isLoading == true, 'loading'),
          predicate<SettingsState>(
              (s) =>
                  s.isLoading == false &&
                  s.settings != null &&
                  s.settings!.radiusM == 100.0 &&
                  s.settings!.userName == '',
              'loaded'),
        ],
      );
    });

    group('UpdateSettings', () {
      blocTest<SettingsBloc, SettingsState>(
        'saves to DB and emits new settings (no loading state)',
        build: () {
          when(() => mockDb.saveSettings(any())).thenAnswer((_) async {});
          return SettingsBloc(mockDb);
        },
        act: (bloc) => bloc.add(UpdateSettings(updatedSettings)),
        expect: () => [
          predicate<SettingsState>(
              (s) =>
                  s.isLoading == false &&
                  s.settings != null &&
                  s.settings!.userName == 'Ahmad' &&
                  s.settings!.radiusM == 200.0 &&
                  s.settings!.latTarget == -6.1750,
              'updated settings state'),
        ],
        verify: (_) {
          verify(() => mockDb.saveSettings(any())).called(1);
        },
      );

      blocTest<SettingsBloc, SettingsState>(
        'UpdateSettings does NOT call getSettings (uses event value directly)',
        build: () {
          when(() => mockDb.saveSettings(any())).thenAnswer((_) async {});
          return SettingsBloc(mockDb);
        },
        act: (bloc) => bloc.add(UpdateSettings(updatedSettings)),
        verify: (_) {
          verifyNever(() => mockDb.getSettings());
        },
      );
    });
  });
}
