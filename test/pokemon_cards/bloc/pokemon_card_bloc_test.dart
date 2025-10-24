import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

class MockPokemonCardRepository extends Mock implements PokemonCardRepository {}

void main() {
  late PokemonCardRepository mockRepository;

  const mockCard = PokemonCard(id: '1', name: 'Pikachu', imageUrl: 'url');

  setUpAll(() {
    registerFallbackValue(const <String>{});
  });

  setUp(() {
    mockRepository = MockPokemonCardRepository();
  });

  group('PokemonCardBloc', () {
    test('initial state is correct', () {
      expect(
        PokemonCardBloc(pokemonCardRepository: mockRepository).state,
        const PokemonCardState(),
      );
    });

    blocTest<PokemonCardBloc, PokemonCardState>(
      'emits [loading, success] when CardsRefreshed is added.',
      setUp: () {
        when(
          () => mockRepository.getCards(
            page: 1,
            searchQuery: '',
            types: any(named: 'types'),
          ),
        ).thenAnswer((_) async => [mockCard]);
      },
      build: () => PokemonCardBloc(pokemonCardRepository: mockRepository),
      act: (bloc) => bloc.add(CardsRefreshed()),
      expect: () => <PokemonCardState>[
        const PokemonCardState(
          status: PokemonCardStatus.loading,
          hasReachedMax: false,
          cards: [],
        ),
        const PokemonCardState(
          status: PokemonCardStatus.success,
          cards: [mockCard],
        ),
      ],
    );

    blocTest<PokemonCardBloc, PokemonCardState>(
      'emits [failure] when getCards throws an exception',
      setUp: () {
        when(
          () => mockRepository.getCards(
            page: 1,
            searchQuery: '',
            types: any(named: 'types'),
          ),
        ).thenThrow(Exception('API error'));
      },
      build: () => PokemonCardBloc(pokemonCardRepository: mockRepository),
      act: (bloc) => bloc.add(CardsRefreshed()),
      expect: () => <PokemonCardState>[
        const PokemonCardState(
          status: PokemonCardStatus.loading,
          hasReachedMax: false,
          cards: [],
        ),
        const PokemonCardState(
          status: PokemonCardStatus.failure,
          hasReachedMax: false,
          cards: [],
        ),
      ],
    );

    blocTest<PokemonCardBloc, PokemonCardState>(
      'emits hasReachedMax: true when getCards returns an empty list on scroll',
      build: () => PokemonCardBloc(pokemonCardRepository: mockRepository),
      seed: () => const PokemonCardState(
        status: PokemonCardStatus.success,
        cards: [mockCard],
      ),
      setUp: () {
        when(
          () => mockRepository.getCards(
            page: 2,
            searchQuery: '',
            types: any(named: 'types'),
          ),
        ).thenAnswer((_) async => []);
      },
      act: (bloc) => bloc.add(CardsFetched()),
      expect: () => <PokemonCardState>[
        const PokemonCardState(
          status: PokemonCardStatus.success,
          cards: [mockCard],
          hasReachedMax: true,
        ),
      ],
    );
  });
}
