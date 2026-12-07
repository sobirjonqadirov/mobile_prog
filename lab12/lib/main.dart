import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/favourites_screen.dart';
import 'screens/people_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final favourites = await FavouritesDb.open();
  runApp(
    RepositoryProvider<PeopleApi>(
      create: (_) => PeopleApi(),
      dispose: (api) => api.close(),
      child: RepositoryProvider<FavouritesDb>(
        create: (_) => favourites,
        dispose: (db) => db.close(),
        child: BlocProvider<FavouritesCubit>(
          create: (context) =>
              FavouritesCubit(context.read<FavouritesDb>())..reload(),
          child: PeopleBookApp(settings: SettingsStore(prefs)),
        ),
      ),
    ),
  );
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.settings});

  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(settings)),
        BlocProvider<PeopleCubit>(
          create: (context) =>
              PeopleCubit(context.read<PeopleApi>(), settings)..load(),
        ),
      ],
      child: BlocListener<SettingsCubit, Settings>(
        listener: (context, _) => context.read<PeopleCubit>().load(),
        child: BlocSelector<SettingsCubit, Settings, bool>(
          selector: (settings) => settings.darkMode,
          builder: (context, darkMode) => MaterialApp(
            title: 'People Book',
            theme: ThemeData(colorSchemeSeed: Colors.teal),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              colorSchemeSeed: Colors.teal,
            ),
            themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PeopleScreen(),
            routes: {
              '/settings': (_) => const SettingsScreen(),
              '/favourites': (_) => const FavouritesScreen(),
            },
          ),
        ),
      ),
    );
  }
}
