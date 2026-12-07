import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_store.dart';

class Settings {
  Settings.fromStore(SettingsStore store)
    : darkMode = store.darkMode,
      pageSize = store.pageSize,
      nationalities = List<String>.unmodifiable(store.nationalities);

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;
}

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store) : super(Settings.fromStore(_store));

  final SettingsStore _store;
  Future<void> _pending = Future<void>.value();

  Future<void> _save(Future<void> Function() write) {
    final result = _pending.then((_) async {
      await write();
      if (!isClosed) {
        emit(Settings.fromStore(_store));
      }
    });
    // A failed write is reported to its caller. Later edits can still run.
    _pending = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace trace) {},
    );
    return result;
  }

  Future<void> setDarkMode(bool enabled) =>
      _save(() => _store.setDarkMode(enabled));

  Future<void> setPageSize(int size) => _save(() => _store.setPageSize(size));

  Future<void> selectNationality(String code, bool selected) {
    return _save(() {
      final next = _store.nationalities.toSet();
      if (selected) {
        next.add(code);
      } else {
        next.remove(code);
      }
      return _store.setNationalities(next.toList()..sort());
    });
  }

  Future<void> reset() => _save(_store.reset);
}
