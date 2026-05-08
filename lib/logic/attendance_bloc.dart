import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/attendance.dart';
import '../data/database_helper.dart';

abstract class AttendanceEvent {}
class LoadAttendances extends AttendanceEvent {}
class AddAttendance extends AttendanceEvent {
  final Attendance attendance;
  AddAttendance(this.attendance);
}

class AttendanceState {
  final List<Attendance> attendances;
  final bool isLoading;

  AttendanceState({this.attendances = const [], this.isLoading = false});
}

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final DatabaseHelper dbHelper;

  AttendanceBloc(this.dbHelper) : super(AttendanceState(isLoading: true)) {
    on<LoadAttendances>((event, emit) async {
      emit(AttendanceState(isLoading: true));
      final attendances = await dbHelper.getAttendances();
      emit(AttendanceState(attendances: attendances, isLoading: false));
    });

    on<AddAttendance>((event, emit) async {
      await dbHelper.insertAttendance(event.attendance);
      add(LoadAttendances());
    });
  }
}
