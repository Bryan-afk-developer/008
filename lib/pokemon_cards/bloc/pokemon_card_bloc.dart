import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:stream_transform/stream_transform.dart';

import '../domain/entities/pokemon_card.dart';
import '../domain/repositories/pokemon_card_repository.dart';

part 'pokemon_card_event.dart';
part 'pokemon_card_state.dart';

const _throttleDuration = Duration(milliseconds: 200);
const _debounceDuration = Duration(milliseconds: 500);

EventTransformer<E> throttleDroppable<E>(Duration duration) {
  return (events, mapper) =>
      droppable<E>().call(events.throttle(duration), mapper);
}

class PokemonCardBloc extends Bloc<PokemonCardEvent, PokemonCardState> {
  PokemonCardBloc({required PokemonCardRepository pokemonCardRepository})
      : _pokemonCardRepository = pokemonCardRepository,
        super(const PokemonCardState()) {
    on<CardsFetched>(_onCardsFetched,
        transformer: throttleDroppable(_throttleDuration));
    on<CardsRefreshed>(_onCardsRefreshed);
    on<FilterToggled>(_onFilterToggled);
    on<FiltersApplied>(_onFiltersApplied);
    on<SearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) =>
          events.debounce(_debounceDuration).switchMap(mapper),
    );
  }

  final PokemonCardRepository _pokemonCardRepository;
  int _currentPage = 1;

  Future<void> _fetchAndEmitCards(Emitter<PokemonCardState> emit,
      {bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      emit(state.copyWith(
          status: PokemonCardStatus.loading, hasReachedMax: false, cards: []));
    }

    try {
      final cards = await _pokemonCardRepository.getCards(
        page: _currentPage,
        types: state.activeFilters,
        searchQuery: state.searchQuery,
      );
      _currentPage++;

      final newCards =
          isRefresh ? cards : (List.of(state.cards)..addAll(cards));
      emit(state.copyWith(
        status: PokemonCardStatus.success,
        cards: newCards,
        hasReachedMax: cards.isEmpty && !isRefresh,
      ));
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }

  Future<void> _onCardsFetched(
      CardsFetched event, Emitter<PokemonCardState> emit) async {
    if (state.hasReachedMax) return;
    await _fetchAndEmitCards(emit);
  }

  Future<void> _onCardsRefreshed(
      CardsRefreshed event, Emitter<PokemonCardState> emit) async {
    await _fetchAndEmitCards(emit, isRefresh: true);
  }

  void _onFilterToggled(FilterToggled event, Emitter<PokemonCardState> emit) {
    final currentFilters = Set<String>.from(state.activeFilters);
    if (currentFilters.contains(event.filter)) {
      currentFilters.remove(event.filter);
    } else {
      currentFilters.add(event.filter);
    }
    emit(state.copyWith(activeFilters: currentFilters));
  }

  Future<void> _onFiltersApplied(
      FiltersApplied event, Emitter<PokemonCardState> emit) async {
    await _fetchAndEmitCards(emit, isRefresh: true);
  }

  Future<void> _onSearchQueryChanged(
      SearchQueryChanged event, Emitter<PokemonCardState> emit) async {
    emit(state.copyWith(searchQuery: event.query));
    await _fetchAndEmitCards(emit, isRefresh: true);
  }
}
