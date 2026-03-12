import 'package:flutter/material.dart';
import '../models/character.dart';
import '../services/graphql_service.dart';
import '../widgets/character_card.dart';

class GraphQLScreen extends StatefulWidget {
  const GraphQLScreen({super.key});

  @override
  State<GraphQLScreen> createState() => _GraphQLScreenState();
}

class _GraphQLScreenState extends State<GraphQLScreen> {
  final GraphQLService _graphqlService = GraphQLService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Character> _characters = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadCharacters();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        !_isSearching) {
      _loadMore();
    }
  }

  Future<void> _loadCharacters({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _currentPage = 1;
        _characters = [];
        _isSearching = false;
      });
    }
    setState(() => _isLoading = true);
    try {
      final result = await _graphqlService.getCharacters(page: _currentPage);
      setState(() {
        _characters.addAll(result);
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
    setState(() {
      _isLoadingMore = true;
      _currentPage++;
    });
    try {
      final result = await _graphqlService.getCharacters(page: _currentPage);
      setState(() => _characters.addAll(result));
    } catch (_) {
      setState(() => _currentPage--);
    } finally {
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _search(String name) async {
    if (name.isEmpty) {
      _loadCharacters(refresh: true);
      return;
    }
    setState(() {
      _isLoading = true;
      _isSearching = true;
    });
    try {
      final result = await _graphqlService.searchCharacters(name);
      setState(() {
        _characters = result;
        _error = result.isEmpty ? 'No se encontraron resultados' : null;
      });
    } catch (e) {
      setState(() => _error = 'No se encontraron resultados');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Encabezado
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.hub, color: Colors.white, size: 26),
                  const SizedBox(width: 8),
                  const Text(
                    'Rick & Morty — GraphQL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_characters.length} chars',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'https://rickandmortyapi.com/graphql',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
              const SizedBox(height: 10),
              // Buscador
              TextField(
                controller: _searchController,
                onSubmitted: _search,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar personaje...',
                  hintStyle: const TextStyle(color: Colors.white60),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white70),
                          onPressed: () {
                            _searchController.clear();
                            _loadCharacters(refresh: true);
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

        // Badge de query GraphQL
        Container(
          width: double.infinity,
          color: const Color(0xFFE8F5E9),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF43A047),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'GraphQL Query',
                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'query { characters { results { id name status species image origin { name } } } }',
                  style: TextStyle(fontSize: 10, color: Colors.black54, fontFamily: 'monospace'),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),

        // Lista de personajes
        Expanded(
          child: _isLoading && _characters.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _error != null && _characters.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 60, color: Colors.red),
                          const SizedBox(height: 12),
                          Text(_error!),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => _loadCharacters(refresh: true),
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => _loadCharacters(refresh: true),
                      child: ListView.builder(
                        controller: _scrollController,
                        itemCount: _characters.length + (_isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _characters.length) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          return CharacterCard(character: _characters[index]);
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}