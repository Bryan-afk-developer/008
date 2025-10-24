part of 'pokemon_card_bloc.dart';

sealed class PokemonCardEvent extends Equatable {
  const PokemonCardEvent();

  @override
  List<Object> get props => [];
}

final class CardsFetched extends PokemonCardEvent {}

final class CardsRefreshed extends PokemonCardEvent {}

final class SearchQueryChanged extends PokemonCardEvent {
  const SearchQueryChanged(this.query);
  final String query;

  @override
  List<Object> get props => [query];
}

final class FilterToggled extends PokemonCardEvent {
  const FilterToggled(this.filter);
  final String filter;

  @override
  List<Object> get props => [filter];
}

final class FiltersApplied extends PokemonCardEvent {}
