import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/rest_service.dart';
import '../widgets/pokemon_card.dart';

class RestScreen extends StatefulWidget {
  const RestScreen({super.key});

  @override
  State<RestScreen> createState() => _RestScreenState();
}

class _RestScreenState extends State<RestScreen> {
  final RestService _restService = RestService();
  final TextEditingController _searchController = TextEditingController();

  List<Pokemon> _pokemons = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _offset = 0;
  static const int _limit = 20;

  @override
  void initState() {
    super.initState();
    _loadPokemons();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPokemons({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _offset = 0;
        _pokemons = [];
      });
    }
    setState(() => _isLoading = true);
    try {
      final result = await _restService.getPokemons(
        limit: _limit,
        offset: _offset,
      );
      setState(() {
        _pokemons.addAll(result);
        _offset += _limit;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    try {
      final result = await _restService.getPokemons(
        limit: _limit,
        offset: _offset,
      );
      setState(() {
        _pokemons.addAll(result);
        _offset += _limit;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar más: $e')),
        );
      }
    } finally {
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _searchPokemon(String query) async {
    if (query.isEmpty) {
      _loadPokemons(refresh: true);
      return;
    }
    setState(() => _isLoading = true);
    try {
      final pokemon =
          await _restService.getPokemonById(query.toLowerCase().trim());
      setState(() {
        _pokemons = [pokemon];
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Pokémon no encontrado');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFEF5350), Color(0xFFFF8A80)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.catching_pokemon,
                      color: Colors.white, size: 28),
                  const SizedBox(width: 8),
                  const Text(
                    'PokéAPI — REST',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_pokemons.length} Pokémon',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'https://pokeapi.co/api/v2/pokemon',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchController,
                onSubmitted: _searchPokemon,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre o número...',
                  hintStyle: const TextStyle(color: Colors.white60),
                  prefixIcon:
                      const Icon(Icons.search, color: Colors.white70),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon:
                              const Icon(Icons.clear, color: Colors.white70),
                          onPressed: () {
                            _searchController.clear();
                            _loadPokemons(refresh: true);
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white24,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading && _pokemons.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _error != null && _pokemons.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 60, color: Colors.red),
                          const SizedBox(height: 12),
                          Text(_error!),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => _loadPokemons(refresh: true),
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    )
                  : NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is ScrollEndNotification &&
                            notification.metrics.extentAfter < 100 &&
                            _searchController.text.isEmpty) {
                          _loadMore();
                        }
                        return false;
                      },
                      child: GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.8,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount:
                            _pokemons.length + (_isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _pokemons.length) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          return PokemonCard(pokemon: _pokemons[index]);
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}