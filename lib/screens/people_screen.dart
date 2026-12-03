
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/people_state.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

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
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Favourites coming in Part 5'),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings coming in Part 4'),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          if (state is PeopleLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is PeopleError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<PeopleCubit>().load(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is PeopleLoaded) {
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<PeopleCubit>().refresh(),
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
                              onPressed: () => context
                                  .read<PeopleCubit>()
                                  .loadMore(),
                              child: Text(
                                'Load more (${state.people.length} shown)',
                              ),
                            ),
                        ],
                      ),
                    );
                  }

                  final person = state.people[index];

                  return PersonTile(
                    person: person,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PersonDetailsScreen(
                            person: person,
                          ),
                        ),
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
