
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import 'people_state.dart';

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api) : super(const PeopleLoading());

  final PeopleApi _api;

  Future<void> load({String seed = 'lab12'}) async {
    emit(const PeopleLoading());

    try {
      final page = await _api.getPeople(seed: seed);

      if (isClosed) return;

      emit(PeopleLoaded(
        page.people,
        seed: page.seed,
        page: page.page,
      ));
    } on ApiException catch (e) {
      if (!isClosed) {
        emit(PeopleError(e.message));
      }
    }
  }

  Future<void> loadMore() async {
    final current = state;

    if (current is! PeopleLoaded || current.loadingMore) {
      return;
    }

    emit(PeopleLoaded(
      current.people,
      seed: current.seed,
      page: current.page,
      loadingMore: true,
    ));

    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
      );

      if (isClosed) return;

      emit(PeopleLoaded(
        [...current.people, ...next.people],
        seed: current.seed,
        page: next.page,
      ));
    } on ApiException {
      if (!isClosed) {
        emit(PeopleLoaded(
          current.people,
          seed: current.seed,
          page: current.page,
        ));
      }
    }
  }

  Future<void> refresh() async {
    final newSeed =
        DateTime.now().millisecondsSinceEpoch.toString();

    await load(seed: newSeed);
  }
}
