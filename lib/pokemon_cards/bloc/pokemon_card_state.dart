part of 'pokemon_card_bloc.dart';

enum PokemonCardStatus { initial, loading, success, failure }

final class PokemonCardState extends Equatable {
  const PokemonCardState({
    this.status = PokemonCardStatus.initial,
    this.cards = const <PokemonCard>[],
    this.hasReachedMax = false,
    this.activeFilters = const {},
    this.searchQuery = '',
  });

  final PokemonCardStatus status;
  final List<PokemonCard> cards;
  final bool hasReachedMax;
  final Set<String> activeFilters;
  final String searchQuery;

  PokemonCardState copyWith({
    PokemonCardStatus? status,
    List<PokemonCard>? cards,
    bool? hasReachedMax,
    Set<String>? activeFilters,
    String? searchQuery,
  }) {
    return PokemonCardState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      activeFilters: activeFilters ?? this.activeFilters,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object> get props => [
    status,
    cards,
    hasReachedMax,
    activeFilters,
    searchQuery,
  ];
}
