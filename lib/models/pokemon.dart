class Pokemon {
  final int id;
  final String name;
  final String url;
  final int? height;
  final int? weight;
  final List<String>? types;
  final List<String>? abilities;
  final String? imageUrl;

  Pokemon({
    required this.id,
    required this.name,
    required this.url,
    this.height,
    this.weight,
    this.types,
    this.abilities,
    this.imageUrl,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    // Basic Pokemon from list endpoint
    if (json.containsKey('url') && !json.containsKey('height')) {
      final urlParts = (json['url'] as String).split('/');
      final id = int.parse(urlParts[urlParts.length - 2]);

      return Pokemon(
        id: id,
        name: json['name'] as String,
        url: json['url'] as String,
        imageUrl:
            'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png',
      );
    }

    // Detailed Pokemon from detail endpoint
    final types = (json['types'] as List?)
        ?.map((t) => t['type']['name'] as String)
        .toList();

    final abilities = (json['abilities'] as List?)
        ?.map((a) => a['ability']['name'] as String)
        .toList();

    return Pokemon(
      id: json['id'] as int,
      name: json['name'] as String,
      url: 'https://pokeapi.co/api/v2/pokemon/${json['id']}',
      height: json['height'] as int?,
      weight: json['weight'] as int?,
      types: types,
      abilities: abilities,
      imageUrl: json['sprites']?['front_default'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'height': height,
      'weight': weight,
      'types': types,
      'abilities': abilities,
      'sprites': {'front_default': imageUrl},
    };
  }

  Pokemon copyWith({
    int? id,
    String? name,
    String? url,
    int? height,
    int? weight,
    List<String>? types,
    List<String>? abilities,
    String? imageUrl,
  }) {
    return Pokemon(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      types: types ?? this.types,
      abilities: abilities ?? this.abilities,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
