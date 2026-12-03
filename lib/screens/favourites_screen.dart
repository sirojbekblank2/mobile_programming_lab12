import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/favourites_state.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editNote(
    BuildContext context,
    String uuid,
    String currentNote,
  ) async {
    final controller = TextEditingController(text: currentNote);

    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Favourite note'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            maxLength: 200,
            decoration: const InputDecoration(
              hintText: 'Write a short note...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, controller.text.trim());
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (note != null && context.mounted) {
      await context.read<FavouritesCubit>().updateNote(uuid, note);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        actions: [
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              final count = state is FavouritesLoaded ? state.count : 0;

              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('$count saved'),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by first or last name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                    });
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _query = value;
                });
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) {
                if (state is FavouritesLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is FavouritesError) {
                  return Center(child: Text(state.message));
                }

                if (state is FavouritesLoaded) {
                  final query = _query.trim().toLowerCase();

                  final people = state.people.where((person) {
                    return person.firstName.toLowerCase().contains(query) ||
                        person.lastName.toLowerCase().contains(query);
                  }).toList();

                  if (people.isEmpty) {
                    return Center(
                      child: Text(
                        query.isEmpty
                            ? 'No favourites yet.'
                            : 'No matching favourites found.',
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: people.length,
                    itemBuilder: (context, index) {
                      final person = people[index];
                      final note = state.notes[person.uuid] ?? '';

                      return Dismissible(
                        key: ValueKey(person.uuid),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.red,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          context.read<FavouritesCubit>().toggle(person);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${person.fullName} removed'),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PersonTile(
                              person: person,
                              isFavourite: true,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PersonDetailsScreen(person: person),
                                  ),
                                );
                              },
                              onFavouritePressed: () {
                                context.read<FavouritesCubit>().toggle(person);
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 72,
                                right: 12,
                                bottom: 8,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      note.isEmpty ? 'No note' : note,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      _editNote(context, person.uuid, note);
                                    },
                                    icon: const Icon(Icons.edit, size: 16),
                                    label: Text(
                                      note.isEmpty ? 'Add note' : 'Edit note',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                          ],
                        ),
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
