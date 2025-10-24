import 'package:dio/dio.dart';
import '../../domain/entities/pokemon_card.dart';
import '../../domain/repositories/pokemon_card_repository.dart';
import '../models/pokemon_card_model.dart';

class PokemonCardRepositoryImpl implements PokemonCardRepository {
  PokemonCardRepositoryImpl({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;
  final String _baseUrl = 'https://api.pokemontcg.io/v2';

  @override
  Future<List<PokemonCard>> getCards({
    required int page,
    int pageSize = 20,
    String searchQuery = '',
    Set<String> types = const {},
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'pageSize': pageSize,
        'orderBy': 'name',
      };

      final q = <String>[];
      if (searchQuery.isNotEmpty) {
        q.add('name:"*$searchQuery*"');
      }
      if (types.isNotEmpty) {
        q.add('types:(${types.join(' OR ')})');
      }
      if (q.isNotEmpty) {
        queryParameters['q'] = q.join(' ');
      }

      final response = await _dio.get(
        '$_baseUrl/cards',
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['data'] as List;
        return results
            .map((cardData) => PokemonCardModel.fromJson(
                    cardData as Map<String, dynamic>) // <--- CASTA AÑADIDO AQUÍ
                .toEntity())
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load Pokémon cards');
    }
  }

  @override
  Future<PokemonCard?> getCardById(String id) async {
    try {
      final response = await _dio.get('$_baseUrl/cards/$id');
      if (response.statusCode == 200 && response.data != null) {
        return PokemonCardModel.fromJson(
                response.data['data'] as Map<String, dynamic>) // <--- Y AQUÍ
            .toEntity();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
