import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/pokemon_service.dart';

class PokemonFormScreen extends StatefulWidget {
  final Pokemon? pokemon;

  const PokemonFormScreen({super.key, this.pokemon});

  @override
  State<PokemonFormScreen> createState() => _PokemonFormScreenState();
}

class _PokemonFormScreenState extends State<PokemonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final PokemonService _pokemonService = PokemonService();

  late TextEditingController _nameController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _imageUrlController;

  final List<String> _selectedTypes = [];
  final List<String> _selectedAbilities = [];

  final List<String> _availableTypes = [
    'normal',
    'fire',
    'water',
    'grass',
    'electric',
    'ice',
    'fighting',
    'poison',
    'ground',
    'flying',
    'psychic',
    'bug',
    'rock',
    'ghost',
    'dragon',
    'dark',
    'steel',
    'fairy',
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.pokemon?.name ?? '');
    _heightController = TextEditingController(
      text: widget.pokemon?.height?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.pokemon?.weight?.toString() ?? '',
    );
    _imageUrlController = TextEditingController(
      text: widget.pokemon?.imageUrl ?? '',
    );

    if (widget.pokemon?.types != null) {
      _selectedTypes.addAll(widget.pokemon!.types!);
    }
    if (widget.pokemon?.abilities != null) {
      _selectedAbilities.addAll(widget.pokemon!.abilities!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _savePokemon() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final pokemon = Pokemon(
        id: widget.pokemon?.id ?? 0,
        name: _nameController.text.toLowerCase(),
        url: widget.pokemon?.url ?? '',
        height: int.tryParse(_heightController.text),
        weight: int.tryParse(_weightController.text),
        types: _selectedTypes.isEmpty ? null : _selectedTypes,
        abilities: _selectedAbilities.isEmpty ? null : _selectedAbilities,
        imageUrl: _imageUrlController.text.isEmpty
            ? null
            : _imageUrlController.text,
      );

      if (widget.pokemon == null) {
        // Create new
        await _pokemonService.createPokemon(pokemon);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pokémon creado exitosamente')),
          );
        }
      } else {
        // Update existing
        await _pokemonService.updatePokemon(widget.pokemon!.id, pokemon);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pokémon actualizado exitosamente')),
          );
        }
      }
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

  void _addAbility() {
    showDialog(
      context: context,
      builder: (context) {
        String newAbility = '';
        return AlertDialog(
          title: const Text('Agregar Habilidad'),
          content: TextField(
            onChanged: (value) => newAbility = value,
            decoration: const InputDecoration(
              labelText: 'Nombre de la habilidad',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.none,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                if (newAbility.isNotEmpty) {
                  setState(() {
                    _selectedAbilities.add(newAbility.toLowerCase());
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.pokemon != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Pokémon' : 'Crear Pokémon'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.catching_pokemon),
                      ),
                      textCapitalization: TextCapitalization.none,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese un nombre';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _heightController,
                      decoration: const InputDecoration(
                        labelText: 'Altura (decímetros)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.height),
                        helperText: 'Ejemplo: 10 = 1.0 metro',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _weightController,
                      decoration: const InputDecoration(
                        labelText: 'Peso (hectogramos)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.fitness_center),
                        helperText: 'Ejemplo: 100 = 10.0 kg',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _imageUrlController,
                      decoration: const InputDecoration(
                        labelText: 'URL de Imagen',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.image),
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Tipos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableTypes.map((type) {
                        final isSelected = _selectedTypes.contains(type);
                        return FilterChip(
                          label: Text(type.toUpperCase()),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                if (_selectedTypes.length < 2) {
                                  _selectedTypes.add(type);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Máximo 2 tipos permitidos',
                                      ),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              } else {
                                _selectedTypes.remove(type);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Habilidades',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _addAbility,
                          icon: const Icon(Icons.add),
                          label: const Text('Agregar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_selectedAbilities.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No hay habilidades agregadas',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ..._selectedAbilities.asMap().entries.map((entry) {
                        final index = entry.key;
                        final ability = entry.value;
                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                            title: Text(ability.toUpperCase()),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _selectedAbilities.removeAt(index);
                                });
                              },
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _savePokemon,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                      child: Text(
                        isEditing ? 'ACTUALIZAR POKÉMON' : 'CREAR POKÉMON',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
