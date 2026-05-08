import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/app_settings.dart';
import '../data/database_helper.dart';

abstract class SettingsEvent {}
class LoadSettings extends SettingsEvent {}
class UpdateSettings extends SettingsEvent {
  final AppSettings settings;
  UpdateSettings(this.settings);
}

class SettingsState {
  final AppSettings? settings;
  final bool isLoading;

  SettingsState({this.settings, this.isLoading = false});
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final DatabaseHelper dbHelper;

  SettingsBloc(this.dbHelper) : super(SettingsState(isLoading: true)) {
    on<LoadSettings>((event, emit) async {
      emit(SettingsState(isLoading: true));
      final settings = await dbHelper.getSettings();
      emit(SettingsState(settings: settings, isLoading: false));
    });

    on<UpdateSettings>((event, emit) async {
      await dbHelper.saveSettings(event.settings);
      emit(SettingsState(settings: event.settings, isLoading: false));
    });
  }
}
