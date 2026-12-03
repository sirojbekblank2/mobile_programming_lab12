
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_store.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store)
      : super(
          Settings(
            darkMode: _store.darkMode,
            pageSize: _store.pageSize,
            nationalities: List.unmodifiable(_store.nationalities),
          ),
        );

  final SettingsStore _store;

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(state.copyWith(darkMode: value));
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    emit(state.copyWith(pageSize: value));
  }

  Future<void> setNationalities(List<String> value) async {
    await _store.setNationalities(value);
    emit(state.copyWith(
      nationalities: List.unmodifiable(value),
    ));
  }

  Future<void> reset() async {
    await _store.reset();

    emit(const Settings(
      darkMode: false,
      pageSize: 20,
      nationalities: [],
    ));
  }
}

