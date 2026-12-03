
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/people_api.dart';
import 'cubit/people_cubit.dart';
import 'screens/people_screen.dart';

void main() {
  runApp(
    RepositoryProvider(
      create: (_) => PeopleApi(),
      child: BlocProvider(
        create: (context) =>
            PeopleCubit(context.read<PeopleApi>())..load(),
        child: const PeopleBookApp(),
      ),
    ),
  );
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'People Book',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const PeopleScreen(),
    );
  }
}
