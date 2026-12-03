import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';
import 'favourites_state.dart';

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;

  Future<void> load() async {
    emit(const FavouritesLoading());

    try {
      final people = await _db.all();
      final notes = await _db.getNotes();

      if (isClosed) return;

      emit(
        FavouritesLoaded(
          people: people,
          uuids: people.map((person) => person.uuid).toSet(),
          notes: notes,
        ),
      );
    } catch (e) {
      if (!isClosed) {
        emit(FavouritesError(e.toString()));
      }
    }
  }

  Future<void> toggle(Person person) async {
    try {
      final exists = await _db.isFavourite(person.uuid);

      if (exists) {
        await _db.remove(person.uuid);
      } else {
        await _db.add(person);
      }

      await load();
    } catch (e) {
      if (!isClosed) {
        emit(FavouritesError(e.toString()));
      }
    }
  }

  Future<void> updateNote(String uuid, String note) async {
    try {
      await _db.updateNote(uuid, note);
      await load();
    } catch (e) {
      if (!isClosed) {
        emit(FavouritesError(e.toString()));
      }
    }
  }
}
