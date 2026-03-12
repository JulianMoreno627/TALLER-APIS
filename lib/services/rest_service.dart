import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class RestService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';

  /// Obtiene una lista de Pokémon con sus detalles
  Future<List<Pokemon>> getPokemons({int limit = 20, int offset = 0}) async {
    // 1. Primero obtenemos la lista básica
    final listResponse = await http.get(
      Uri.parse('$_baseUrl/pokemon?limit=$limit&offset=$offset'),
    );

    if (listResponse.statusCode != 200) {
      throw Exception('Error al obtener la lista de Pokémon: ${listResponse.statusCode}');
    }

    final listData = json.decode(listResponse.body) as Map<String, dynamic>;
    final results = listData['results'] as List;

    // 2. Para cada Pokémon, obtenemos sus detalles (imagen, tipos, etc.)
    final pokemons = await Future.wait(
      results.map((p) async {
        final detailResponse = await http.get(Uri.parse(p['url']));
        if (detailResponse.statusCode == 200) {
          final detailData = json.decode(detailResponse.body);
          return Pokemon.fromJson(detailData);
        }
        throw Exception('Error al obtener detalles de ${p['name']}');
      }),
    );

    return pokemons;
  }

  /// Obtiene un Pokémon por nombre o ID
  Future<Pokemon> getPokemonById(String nameOrId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/pokemon/$nameOrId'),
    );

    if (response.statusCode == 200) {
      return Pokemon.fromJson(json.decode(response.body));
    }
    throw Exception('Pokémon "$nameOrId" no encontrado');
  }
}