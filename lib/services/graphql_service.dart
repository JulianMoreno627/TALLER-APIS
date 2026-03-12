import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/character.dart';

class GraphQLService {
  static const String _endpoint = 'https://rickandmortyapi.com/graphql';

  Future<Map<String, dynamic>> _executeQuery(String query,
      {Map<String, dynamic>? variables}) async {
    final body = <String, dynamic>{'query': query};
    if (variables != null) {
      body['variables'] = variables;
    }

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(body),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      if (data.containsKey('errors')) {
        throw Exception('GraphQL Error: ${data['errors']}');
      }
      return data['data'] as Map<String, dynamic>;
    }
    throw Exception('Error HTTP: ${response.statusCode}');
  }

  Future<List<Character>> getCharacters({int page = 1}) async {
    const String query = r'''
      query GetCharacters($page: Int) {
        characters(page: $page) {
          results {
            id
            name
            status
            species
            image
            origin {
              name
            }
          }
        }
      }
    ''';

    final data = await _executeQuery(query, variables: {'page': page});
    final results = data['characters']['results'] as List;
    return results.map((c) => Character.fromJson(c)).toList();
  }

  Future<List<Character>> searchCharacters(String name) async {
    const String query = r'''
      query SearchCharacters($name: String) {
        characters(filter: { name: $name }) {
          results {
            id
            name
            status
            species
            image
            origin {
              name
            }
          }
        }
      }
    ''';

    final data = await _executeQuery(query, variables: {'name': name});
    final results = data['characters']['results'] as List? ?? [];
    return results.map((c) => Character.fromJson(c)).toList();
  }
}