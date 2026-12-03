
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<String> _codes = [
    'US',
    'GB',
    'FR',
    'DE',
    'UZ',
    'IN',
    'BR',
    'AU',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.darkMode,
                onChanged: cubit.setDarkMode,
              ),
              const Divider(),

              const ListTile(
                title: Text('People per page'),
                subtitle: Text('Choose how many people to load'),
              ),
              RadioGroup<int>(
                groupValue: settings.pageSize,
                onChanged: (value) {
                  if (value != null) {
                    cubit.setPageSize(value);
                  }
                },
                child: const Column(
                  children: [
                    RadioListTile<int>(
                      title: Text('10 people'),
                      value: 10,
                    ),
                    RadioListTile<int>(
                      title: Text('20 people'),
                      value: 20,
                    ),
                    RadioListTile<int>(
                      title: Text('50 people'),
                      value: 50,
                    ),
                  ],
                ),
              ),
              const Divider(),

              const ListTile(
                title: Text('Nationalities'),
                subtitle: Text(
                  'Select none to include all nationalities',
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _codes.map((code) {
                  final selected =
                      settings.nationalities.contains(code);

                  return FilterChip(
                    label: Text(code),
                    selected: selected,
                    onSelected: (value) {
                      final updated =
                          List<String>.from(settings.nationalities);

                      if (value) {
                        updated.add(code);
                      } else {
                        updated.remove(code);
                      }

                      cubit.setNationalities(updated);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              OutlinedButton.icon(
                onPressed: () async {
                  await cubit.reset();

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Settings reset'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset settings'),
              ),
            ],
          );
        },
      ),
    );
  }
}
