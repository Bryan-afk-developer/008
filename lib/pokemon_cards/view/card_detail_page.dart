import 'package:flutter/material.dart';
import 'package:pokecard_dex/pokemon_cards/data/repositories/pokemon_card_repository_impl.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';

class CardDetailPage extends StatefulWidget {
  const CardDetailPage({required this.cardId, super.key});
  final String cardId;
  @override
  State<CardDetailPage> createState() => _CardDetailPageState();
}

class _CardDetailPageState extends State<CardDetailPage> {
  late final Future<PokemonCard?> _cardFuture;
  @override
  void initState() {
    super.initState();
    final repository = PokemonCardRepositoryImpl();
    _cardFuture = repository.getCardById(widget.cardId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Card Detail')),
      body: FutureBuilder<PokemonCard?>(
        future: _cardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('Card not found or failed to load.'),
            );
          }
          final card = snapshot.data!;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Hero(
                tag: card.id,
                child: Image.network(card.imageUrl),
              ),
            ),
          );
        },
      ),
    );
  }
}
