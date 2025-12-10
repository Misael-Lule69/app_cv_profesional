import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cv_provider.dart';

class SkillAutocompleteField extends StatefulWidget {
  const SkillAutocompleteField({super.key});

  @override
  State<SkillAutocompleteField> createState() => _SkillAutocompleteFieldState();
}

class _SkillAutocompleteFieldState extends State<SkillAutocompleteField> {
  final _skillController = TextEditingController();
  final _focusNode = FocusNode();
  bool _showSuggestions = false;

  @override
  void dispose() {
    _skillController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSkillChanged(String value) {
    final provider = Provider.of<CVProvider>(context, listen: false);

    if (value.isNotEmpty) {
      provider.getSkillSuggestions(value);
      setState(() {
        _showSuggestions = true;
      });
    } else {
      setState(() {
        _showSuggestions = false;
      });
    }
  }

  void _addSkill(String skill) {
    final provider = Provider.of<CVProvider>(context, listen: false);
    provider.addHabilidad(skill);
    _skillController.clear();
    setState(() {
      _showSuggestions = false;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Habilidad "$skill" agregada')));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Habilidades',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // Campo de entrada de habilidades
          TextField(
            controller: _skillController,
            focusNode: _focusNode,
            decoration: InputDecoration(
              labelText: 'Buscar habilidades',
              border: const OutlineInputBorder(),
              hintText: 'Ej: Flutter, Dart, React...',
              suffixIcon: IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  if (_skillController.text.isNotEmpty) {
                    _addSkill(_skillController.text);
                  }
                },
              ),
            ),
            onChanged: _onSkillChanged,
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                _addSkill(value);
              }
            },
          ),

          const SizedBox(height: 10),

          // Sugerencias de habilidades
          Consumer<CVProvider>(
            builder: (context, provider, child) {
              if (!_showSuggestions || provider.skillSuggestions.isEmpty) {
                return const SizedBox.shrink();
              }

              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: provider.skillSuggestions.map((skill) {
                    return ListTile(
                      title: Text(skill),
                      trailing: const Icon(Icons.add_circle_outline),
                      onTap: () => _addSkill(skill),
                    );
                  }).toList(),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // Lista de habilidades agregadas
          Consumer<CVProvider>(
            builder: (context, provider, child) {
              if (provider.user.habilidades.isEmpty) {
                return const Center(
                  child: Text(
                    'No hay habilidades agregadas',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Habilidades Agregadas:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: provider.user.habilidades.map((skill) {
                      return Chip(
                        label: Text(skill),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () {
                          provider.removeHabilidad(skill);
                        },
                        backgroundColor: Colors.blue[100],
                        deleteIconColor: Colors.red,
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Información sobre validación
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              border: Border.all(color: Colors.blue[200]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Las habilidades son validadas automáticamente. Solo se pueden agregar habilidades de la lista sugerida.',
                    style: TextStyle(color: Colors.blue[800]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
