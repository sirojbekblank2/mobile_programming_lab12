import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/favourites_state.dart';
import '../cubit/people_cubit.dart';
import '../cubit/people_state.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'person_details_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People Book'),
        actions: [
          IconButton(
            icon: const Icon(Icons.star),
            tooltip: 'Favourites',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavouritesScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          if (state is PeopleLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is PeopleError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<PeopleCubit>().load();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is PeopleLoaded) {
            return RefreshIndicator(
              onRefresh: () {
                return context.read<PeopleCubit>().refresh();
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: state.people.length + 1,
                itemBuilder: (context, index) {
                  if (index == state.people.length) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          if (state.loadingMore)
                            const CircularProgressIndicator()
                          else
                            ElevatedButton(
                              onPressed: () {
                                context.read<PeopleCubit>().loadMore();
                              },
                              child: Text(
                                'Load more (${state.people.length} shown)',
                              ),
                            ),
                        ],
                      ),
                    );
                  }

                  final person = state.people[index];

                  return BlocBuilder<FavouritesCubit, FavouritesState>(
                    builder: (context, favouriteState) {
                      final isFavourite =
                          favouriteState is FavouritesLoaded &&
                          favouriteState.uuids.contains(person.uuid);

                      return PersonTile(
                        person: person,
                        isFavourite: isFavourite,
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
                      );
                    },
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
