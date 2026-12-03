import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.notes,
  });

  final List<Person> people;
  final Set<String> uuids;
  final Map<String, String> notes;

  int get count => people.length;
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);

  final String message;
}
