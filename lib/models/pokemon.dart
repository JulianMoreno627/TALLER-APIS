class Pokemon {
  final int id;
  final String name;
  final String imageUrl;
  final List<String> types;
  final int height;
  final int weight;

  Pokemon({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.height,
    required this.weight,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    final sprites = json['sprites'] as Map<String, dynamic>;
    final types = (json['types'] as List)
        .map((t) => t['type']['name'] as String)
        .toList();

    String imageUrl = '';
    final other = sprites['other'];
    if (other != null && other['official-artwork'] != null) {
      imageUrl = other['official-artwork']['front_default'] ?? '';
    }
    if (imageUrl.isEmpty) {
      imageUrl = sprites['front_default'] ?? '';
    }

    return Pokemon(
      id: json['id'],
      name: json['name'],
      imageUrl: imageUrl,
      types: types,
      height: json['height'],
      weight: json['weight'],
    );
  }
}