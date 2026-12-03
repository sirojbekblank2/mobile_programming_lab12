import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'cubit/settings_state.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final settingsStore = SettingsStore(prefs);
  final favouritesDb = await FavouritesDb.open();

  runApp(
    RepositoryProvider.value(
      value: favouritesDb,
      child: RepositoryProvider(
        create: (_) => PeopleApi(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => SettingsCubit(settingsStore)),
            BlocProvider(
              create: (context) =>
                  FavouritesCubit(context.read<FavouritesDb>())..load(),
            ),
            BlocProvider(
              create: (context) =>
                  PeopleCubit(context.read<PeopleApi>(), settingsStore)..load(),
            ),
          ],
          child: const PeopleBookApp(),
        ),
      ),
    ),
  );
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, Settings>(
      builder: (context, settings) {
        return BlocListener<SettingsCubit, Settings>(
          listener: (context, state) {
            context.read<PeopleCubit>().load();
          },
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'People Book',
            theme: ThemeData(
              colorSchemeSeed: Colors.blue,
              brightness: Brightness.light,
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.blue,
              brightness: Brightness.dark,
              useMaterial3: true,
            ),
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PeopleScreen(),
          ),
        );
      },
    );
  }
}
