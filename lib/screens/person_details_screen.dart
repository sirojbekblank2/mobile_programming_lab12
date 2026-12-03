import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/favourites_state.dart';
import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              final isFavourite =
                  state is FavouritesLoaded &&
                  state.uuids.contains(person.uuid);

              return IconButton(
                tooltip: isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                onPressed: () {
                  context.read<FavouritesCubit>().toggle(person);
                },
                icon: Icon(
                  isFavourite ? Icons.star : Icons.star_border,
                  color: isFavourite ? Colors.amber : null,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipOval(
              child: Image.network(
                person.picture,
                width: 150,
                height: 150,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.person, size: 120),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              person.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            _detail(Icons.email, person.email),
            _detail(Icons.phone, person.phone),
            _detail(
              Icons.location_on,
              '${person.city}, ${person.country}, ${person.postcode}',
            ),
            _detail(
              Icons.cake,
              '${person.birthday.toLocal().toString().split(' ').first} '
              '(${person.age} years old)',
            ),
            _detail(Icons.public, '${person.latitude}, ${person.longitude}'),
          ],
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String value) {
    return ListTile(leading: Icon(icon), title: Text(value));
  }
}
