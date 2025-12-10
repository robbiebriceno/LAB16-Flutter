import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon.dart';
import '../services/pokemon_service.dart';
import 'pokemon_form_screen.dart';

class PokemonDetailScreen extends StatefulWidget {
  final int pokemonId;

  const PokemonDetailScreen({super.key, required this.pokemonId});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  final PokemonService _pokemonService = PokemonService();
  Pokemon? _pokemon;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPokemonDetails();
  }

  Future<void> _loadPokemonDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final pokemon = await _pokemonService.getPokemonDetail(widget.pokemonId);
      setState(() {
        _pokemon = pokemon;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _deletePokemon() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Eliminar a ${_pokemon?.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && _pokemon != null) {
      try {
        await _pokemonService.deletePokemon(_pokemon!.id);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${_pokemon!.name} eliminado')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
        }
      }
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
        return Colors.orange;
      case 'water':
        return Colors.blue;
      case 'grass':
        return Colors.green;
      case 'electric':
        return Colors.yellow.shade700;
      case 'psychic':
        return Colors.pink;
      case 'ice':
        return Colors.cyan;
      case 'dragon':
        return Colors.indigo;
      case 'dark':
        return Colors.brown;
      case 'fairy':
        return Colors.pink.shade200;
      case 'normal':
        return Colors.grey;
      case 'fighting':
        return Colors.red.shade900;
      case 'flying':
        return Colors.lightBlue.shade200;
      case 'poison':
        return Colors.purple;
      case 'ground':
        return Colors.brown.shade300;
      case 'rock':
        return Colors.grey.shade700;
      case 'bug':
        return Colors.lightGreen;
      case 'ghost':
        return Colors.deepPurple;
      case 'steel':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCustom =
        _pokemon != null && _pokemonService.isLocalPokemon(_pokemon!.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(_pokemon?.name.toUpperCase() ?? 'Cargando...'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          if (isCustom)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PokemonFormScreen(pokemon: _pokemon),
                  ),
                );
                _loadPokemonDetails();
              },
              tooltip: 'Editar',
            ),
          if (isCustom)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deletePokemon,
              tooltip: 'Eliminar',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pokemon == null
          ? const Center(child: Text('No se encontró el Pokémon'))
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.red.shade400, Colors.red.shade100],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Hero(
                            tag: 'pokemon-${_pokemon!.id}',
                            child: CachedNetworkImage(
                              imageUrl: _pokemon!.imageUrl ?? '',
                              height: 200,
                              placeholder: (context, url) =>
                                  const CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.catching_pokemon, size: 120),
                            ),
                          ),
                        ),
                        if (isCustom)
                          Positioned(
                            top: 16,
                            right: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'CUSTOM POKÉMON',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            '#${_pokemon!.id.toString().padLeft(3, '0')}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            _pokemon!.name.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (_pokemon!.types != null &&
                            _pokemon!.types!.isNotEmpty) ...[
                          const Text(
                            'Tipo',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: _pokemon!.types!.map((type) {
                              return Chip(
                                label: Text(
                                  type.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: _getTypeColor(type),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 24),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Card(
                                color: Colors.blue.shade50,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.height,
                                        size: 32,
                                        color: Colors.blue,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Altura',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _pokemon!.height != null
                                            ? '${(_pokemon!.height! / 10).toStringAsFixed(1)} m'
                                            : 'N/A',
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Card(
                                color: Colors.orange.shade50,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.fitness_center,
                                        size: 32,
                                        color: Colors.orange,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Peso',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _pokemon!.weight != null
                                            ? '${(_pokemon!.weight! / 10).toStringAsFixed(1)} kg'
                                            : 'N/A',
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_pokemon!.abilities != null &&
                            _pokemon!.abilities!.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          const Text(
                            'Habilidades',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...(_pokemon!.abilities!.map((ability) {
                            return Card(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                ),
                                title: Text(
                                  ability.toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          })),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
