import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:absensi_geofencing/data/database_helper.dart';
import 'package:absensi_geofencing/logic/attendance_bloc.dart';
import 'package:absensi_geofencing/models/attendance.dart';

class MockDatabaseHelper extends Mock implements DatabaseHelper {}

class FakeAttendance extends Fake implements Attendance {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeAttendance());
  });

  late MockDatabaseHelper mockDb;

  final testTime = DateTime(2024, 6, 15, 8, 0, 0);

  final attendance1 = Attendance(
    id: 1,
    name: 'Budi',
    timestamp: testTime,
    latitude: -6.2,
    longitude: 106.8,
    photoPath: '/photos/budi.jpg',
    distanceM: 30.0,
  );

  setUp(() {
    mockDb = MockDatabaseHelper();
  });

  group('AttendanceBloc', () {
    test('initial state: isLoading=true, attendances empty', () {
      when(() => mockDb.getAttendances()).thenAnswer((_) async => []);
      final bloc = AttendanceBloc(mockDb);
      expect(bloc.state.isLoading, isTrue);
      expect(bloc.state.attendances, isEmpty);
      bloc.close();
    });

    group('LoadAttendances', () {
      blocTest<AttendanceBloc, AttendanceState>(
        'emits [loading=true, loading=false+data] when records exist',
        build: () {
          when(() => mockDb.getAttendances())
              .thenAnswer((_) async => [attendance1]);
          return AttendanceBloc(mockDb);
        },
        act: (bloc) => bloc.add(LoadAttendances()),
        expect: () => [
          predicate<AttendanceState>(
              (s) => s.isLoading == true && s.attendances.isEmpty,
              'loading state'),
          predicate<AttendanceState>(
              (s) =>
                  s.isLoading == false &&
                  s.attendances.length == 1 &&
                  s.attendances.first.name == 'Budi',
              'loaded state'),
        ],
      );

      blocTest<AttendanceBloc, AttendanceState>(
        'emits [loading=true, loading=false+empty] when no records',
        build: () {
          when(() => mockDb.getAttendances()).thenAnswer((_) async => []);
          return AttendanceBloc(mockDb);
        },
        act: (bloc) => bloc.add(LoadAttendances()),
        expect: () => [
          predicate<AttendanceState>((s) => s.isLoading == true, 'loading'),
          predicate<AttendanceState>(
              (s) => s.isLoading == false && s.attendances.isEmpty, 'empty'),
        ],
      );
    });

    group('AddAttendance', () {
      blocTest<AttendanceBloc, AttendanceState>(
        'inserts record then emits loaded list',
        build: () {
          when(() => mockDb.insertAttendance(any()))
              .thenAnswer((_) async => 1);
          when(() => mockDb.getAttendances())
              .thenAnswer((_) async => [attendance1]);
          return AttendanceBloc(mockDb);
        },
        act: (bloc) => bloc.add(AddAttendance(attendance1)),
        expect: () => [
          predicate<AttendanceState>((s) => s.isLoading == true, 'loading'),
          predicate<AttendanceState>(
              (s) => s.isLoading == false && s.attendances.length == 1,
              'loaded after add'),
        ],
        verify: (_) {
          verify(() => mockDb.insertAttendance(any())).called(1);
          verify(() => mockDb.getAttendances()).called(1);
        },
      );
    });
  });
}
