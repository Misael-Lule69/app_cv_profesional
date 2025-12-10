import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cv_provider.dart';

class HobbiesForm extends StatefulWidget {
  const HobbiesForm({super.key});

  @override
  State<HobbiesForm> createState() => _HobbiesFormState();
}

class _HobbiesFormState extends State<HobbiesForm> {
  final TextEditingController _hobbyController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _hobbyFocusNode = FocusNode();

  // Lista de hobbies sugeridos
  final List<String> _suggestedHobbies = [
    'Lectura',
    'Escritura',
    'Fotografía',
    'Pintura',
    'Dibujo',
    'Música',
    'Tocar instrumentos',
    'Canto',
    'Baile',
    'Deportes',
    'Fútbol',
    'Baloncesto',
    'Natación',
    'Ciclismo',
    'Running',
    'Yoga',
    'Meditación',
    'Cocina',
    'Repostería',
    'Jardinería',
    'Viajar',
    'Senderismo',
    'Acampar',
    'Videojuegos',
    'Programación',
    'Robótica',
    'Astronomía',
    'Observación de aves',
    'Coleccionismo',
    'Cine',
    'Teatro',
    'Series',
    'Podcasts',
    'Idiomas',
    'Voluntariado',
    'Enseñanza',
    'Mentoring',
    'Blogging',
    'Vlogging',
    'Redes sociales',
    'Diseño gráfico',
    'Edición de video',
    'Producción musical',
    'Artes marciales',
    'Boxeo',
    'Gimnasio',
    'CrossFit',
    'Pilates',
    'Escalada',
    'Surf',
    'Snowboard',
    'Esquí',
    'Tenis',
    'Golf',
    'Ajedrez',
    'Puzzles',
    'Manualidades',
    'Costura',
    'Bordado',
    'Carpintería',
    'Cerámica',
    'Origami',
    'Modelado 3D',
  ];

  List<String> _filteredSuggestions = [];

  @override
  void initState() {
    super.initState();
    _filteredSuggestions = _suggestedHobbies;
    _hobbyController.addListener(_onHobbyChanged);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _hobbyController.dispose();
    _searchController.dispose();
    _hobbyFocusNode.dispose();
    super.dispose();
  }

  void _onHobbyChanged() {
    // Solo para el campo principal de agregar hobby
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _filteredSuggestions = _suggestedHobbies;
      });
    } else {
      setState(() {
        _filteredSuggestions = _suggestedHobbies
            .where((hobby) => hobby.toLowerCase().contains(query))
            .toList();
      });
    }
  }

  void _addHobby() {
    final hobby = _hobbyController.text.trim();
    if (hobby.isNotEmpty) {
      final provider = Provider.of<CVProvider>(context, listen: false);
      provider.addHobby(hobby);
      _hobbyController.clear();
      _hobbyFocusNode.unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"$hobby" agregado a tus intereses'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _addSuggestedHobby(String hobby) {
    final provider = Provider.of<CVProvider>(context, listen: false);
    provider.addHobby(hobby);
    _searchController.clear();
    _hobbyFocusNode.unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$hobby" agregado a tus intereses'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeHobby(int index) {
    final provider = Provider.of<CVProvider>(context, listen: false);
    provider.removeHobbyAtIndex(index);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Interés eliminado'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearAllHobbies() {
    final provider = Provider.of<CVProvider>(context, listen: false);
    if (provider.user.hobbies.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Eliminar todos los hobbies'),
          content: const Text(
              '¿Estás seguro de que quieres eliminar todos tus hobbies e intereses?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                provider.updateHobbies([]);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Todos los hobbies han sido eliminados'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text(
                'Eliminar',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hobbies e Intereses'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Información descriptiva
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '💡 Agrega tus hobbies e intereses',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Comparte tus pasatiempos y actividades que disfrutas fuera del ámbito profesional para mostrar tu personalidad.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Formulario para agregar hobbies
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _hobbyController,
                        focusNode: _hobbyFocusNode,
                        decoration: InputDecoration(
                          labelText: 'Agregar hobby o interés',
                          hintText: 'Ej: Fotografía, Lectura, Deportes...',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.add_circle,
                                color: Colors.blue),
                            onPressed: _addHobby,
                          ),
                        ),
                        onSubmitted: (_) => _addHobby(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Presiona Enter o el botón + para agregar',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Hobbies agregados - CON CONSUMER PARA ACTUALIZACIÓN EN TIEMPO REAL
              Consumer<CVProvider>(
                builder: (context, provider, child) {
                  final hobbies = provider.user.hobbies;

                  return Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tus Hobbies e Intereses (${hobbies.length})',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (hobbies.isNotEmpty)
                                IconButton(
                                  onPressed: _clearAllHobbies,
                                  icon: const Icon(Icons.delete_sweep,
                                      color: Colors.red),
                                  tooltip: 'Eliminar todos',
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (hobbies.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.emoji_objects_outlined,
                                    size: 48,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Aún no has agregado hobbies',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Agrega algunos intereses usando el campo de arriba o selecciona de las sugerencias',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Column(
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children:
                                      hobbies.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final hobby = entry.value;

                                    return Chip(
                                      label: Text(hobby),
                                      deleteIcon:
                                          const Icon(Icons.close, size: 16),
                                      onDeleted: () => _removeHobby(index),
                                      backgroundColor: Colors.green[50],
                                      labelStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '💡 Estos intereses ayudan a mostrar tu personalidad y pasiones fuera del trabajo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Hobbies sugeridos - CON ALTURA FIJA Y SCROLL INTERNO
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sugerencias populares',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Selecciona de esta lista o escribe tus propios intereses',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Campo de búsqueda para sugerencias
                      TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Buscar hobbies...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // CONTENEDOR CON ALTURA FIJA Y SCROLL INTERNO
                      Container(
                        height: 200, // ALTURA FIJA PARA EVITAR OVERFLOW
                        child: _filteredSuggestions.isNotEmpty
                            ? SingleChildScrollView(
                                // SCROLL INTERNO
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _filteredSuggestions.map((hobby) {
                                    return FilterChip(
                                      label: Text(hobby),
                                      onSelected: (selected) {
                                        _addSuggestedHobby(hobby);
                                      },
                                      backgroundColor: Colors.blue[50],
                                      selectedColor: Colors.blue[100],
                                      checkmarkColor: Colors.blue[800],
                                      labelStyle: const TextStyle(fontSize: 12),
                                    );
                                  }).toList(),
                                ),
                              )
                            : const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Text(
                                    'No se encontraron hobbies con esa búsqueda',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),

              // Espacio final para evitar que el contenido quede pegado al borde
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
