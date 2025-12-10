import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class PokemonService {
  static const String baseUrl = 'https://pokeapi.co/api/v2';

  // Local storage for simulating CRUD operations
  // PokeAPI is read-only, so we'll maintain a local list for Create, Update, Delete
  // Static para que persista entre instancias
  static final List<Pokemon> _localPokemon = [];

  // GET - Fetch list of Pokemon
  Future<List<Pokemon>> getPokemonList({int limit = 50, int offset = 0}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pokemon?limit=$limit&offset=$offset'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;

        final pokemonList = results
            .map((json) => Pokemon.fromJson(json as Map<String, dynamic>))
            .toList();

        return [...pokemonList, ..._localPokemon];
      } else {
        throw Exception('Failed to load Pokemon list');
      }
    } catch (e) {
      throw Exception('Error fetching Pokemon: $e');
    }
  }

  // GET - Fetch single Pokemon details
  Future<Pokemon> getPokemonDetail(int id) async {
    // Check if it's a local Pokemon first
    final localPokemon = _localPokemon.where((p) => p.id == id).firstOrNull;
    if (localPokemon != null) {
      return localPokemon;
    }

    try {
      final response = await http.get(Uri.parse('$baseUrl/pokemon/$id'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Pokemon.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to load Pokemon details');
      }
    } catch (e) {
      throw Exception('Error fetching Pokemon details: $e');
    }
  }

  // GET - Fetch Pokemon by name
  Future<Pokemon> getPokemonByName(String name) async {
    // Check local first
    final localPokemon = _localPokemon
        .where((p) => p.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    if (localPokemon != null) {
      return localPokemon;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pokemon/${name.toLowerCase()}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Pokemon.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to load Pokemon');
      }
    } catch (e) {
      throw Exception('Error fetching Pokemon: $e');
    }
  }

  // CREATE - Add a custom Pokemon (simulated locally)
  Future<Pokemon> createPokemon(Pokemon pokemon) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Generate ID for new Pokemon (starting from 10000 to avoid conflicts)
    final newId = _localPokemon.isEmpty
        ? 10000
        : _localPokemon.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1;

    final newPokemon = pokemon.copyWith(
      id: newId,
      url: '$baseUrl/pokemon/$newId',
    );

    _localPokemon.add(newPokemon);
    return newPokemon;
  }

  // UPDATE - Update a custom Pokemon (simulated locally)
  Future<Pokemon> updatePokemon(int id, Pokemon pokemon) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _localPokemon.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw Exception('Pokemon not found in local storage');
    }

    final updatedPokemon = pokemon.copyWith(id: id);
    _localPokemon[index] = updatedPokemon;
    return updatedPokemon;
  }

  // DELETE - Delete a custom Pokemon (simulated locally)
  Future<void> deletePokemon(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _localPokemon.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw Exception('Pokemon not found in local storage');
    }

    _localPokemon.removeAt(index);
  }

  // Get all local (custom) Pokemon
  List<Pokemon> getLocalPokemon() {
    return List.unmodifiable(_localPokemon);
  }

  // Check if Pokemon is custom (local)
  bool isLocalPokemon(int id) {
    return id >= 10000;
  }
}
