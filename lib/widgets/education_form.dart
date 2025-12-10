import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cv_provider.dart';
import '../models/user_model.dart';

class EducationForm extends StatefulWidget {
  const EducationForm({super.key});

  @override
  State<EducationForm> createState() => _EducationFormState();
}

class _EducationFormState extends State<EducationForm> {
  final _formKey = GlobalKey<FormState>();
  final _institucionController = TextEditingController();
  final _tituloController = TextEditingController();
  final _campoEstudioController = TextEditingController();

  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  bool _esActual = false;
  final FocusNode _institucionFocusNode = FocusNode();
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
    _institucionFocusNode.addListener(() {
      if (!_institucionFocusNode.hasFocus) {
        _removeOverlay();
      }
    });
  }

  @override
  void dispose() {
    _institucionController.dispose();
    _tituloController.dispose();
    _campoEstudioController.dispose();
    _institucionFocusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showSuggestions(List<String> suggestions) {
    _removeOverlay();

    if (suggestions.isEmpty) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width - 32,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 50),
          child: Material(
            elevation: 4,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Column(
                children: suggestions.map((university) {
                  return ListTile(
                    title: Text(university),
                    onTap: () {
                      _institucionController.text = university;
                      _removeOverlay();
                      FocusScope.of(context).unfocus();
                    },
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _onInstitucionChanged(String value) async {
    if (value.length > 2) {
      final provider = Provider.of<CVProvider>(context, listen: false);
      await provider.getUniversitySuggestions(value);
      final suggestions = provider.universitySuggestions;
      _showSuggestions(suggestions);
    } else {
      _removeOverlay();
    }
  }

  void _addEducation() {
    if (_formKey.currentState!.validate() && _fechaInicio != null) {
      final provider = Provider.of<CVProvider>(context, listen: false);

      final educacion = EducacionModel(
        institucion: _institucionController.text,
        titulo: _tituloController.text,
        campoEstudio: _campoEstudioController.text,
        fechaInicio: _fechaInicio!,
        fechaFin: _esActual ? null : _fechaFin,
        esActual: _esActual,
      );

      provider.addEducacion(educacion);

      // Limpiar formulario
      _institucionController.clear();
      _tituloController.clear();
      _campoEstudioController.clear();
      _fechaInicio = null;
      _fechaFin = null;
      _esActual = false;
      _removeOverlay();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Educación agregada')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Educación',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          Form(
            key: _formKey,
            child: Column(
              children: [
                CompositedTransformTarget(
                  link: _layerLink,
                  child: TextFormField(
                    controller: _institucionController,
                    focusNode: _institucionFocusNode,
                    decoration: const InputDecoration(
                      labelText: 'Institución *',
                      border: OutlineInputBorder(),
                      hintText: 'Universidad, Instituto, etc.',
                      suffixIcon: Icon(Icons.search),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El nombre de la institución es obligatorio';
                      }
                      return null;
                    },
                    onChanged: _onInstitucionChanged,
                    onTap: () {
                      if (_institucionController.text.length > 2) {
                        final provider =
                            Provider.of<CVProvider>(context, listen: false);
                        _showSuggestions(provider.universitySuggestions);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _tituloController,
                  decoration: const InputDecoration(
                    labelText: 'Título obtenido *',
                    border: OutlineInputBorder(),
                    hintText: 'Licenciatura, Maestría, Certificación, etc.',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'El título es obligatorio';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _campoEstudioController,
                  decoration: const InputDecoration(
                    labelText: 'Campo de estudio *',
                    border: OutlineInputBorder(),
                    hintText: 'Ingeniería en Sistemas, Administración, etc.',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'El campo de estudio es obligatorio';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ... (el resto del código permanece igual)
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(1950),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _fechaInicio = date;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _fechaInicio != null
                                ? DateFormat('MM/yyyy').format(_fechaInicio!)
                                : 'Fecha de inicio *',
                            style: TextStyle(
                              color: _fechaInicio != null
                                  ? Colors.black
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: _esActual
                            ? null
                            : () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: _fechaInicio ?? DateTime(1950),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() {
                                    _fechaFin = date;
                                  });
                                }
                              },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _esActual
                                ? 'En curso'
                                : (_fechaFin != null
                                    ? DateFormat('MM/yyyy').format(_fechaFin!)
                                    : 'Fecha de graduación'),
                            style: TextStyle(
                              color: _esActual || _fechaFin != null
                                  ? Colors.black
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                CheckboxListTile(
                  title: const Text('Estudios en curso'),
                  value: _esActual,
                  onChanged: (value) {
                    setState(() {
                      _esActual = value ?? false;
                      if (_esActual) {
                        _fechaFin = null;
                      }
                    });
                  },
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _addEducation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Agregar Educación'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Lista de educación existente (código existente)
          Consumer<CVProvider>(
            builder: (context, provider, child) {
              if (provider.user.educacion.isEmpty) {
                return const Center(
                  child: Text(
                    'No hay educación agregada',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Educación Agregada:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...provider.user.educacion.asMap().entries.map((entry) {
                    final index = entry.key;
                    final educacion = entry.value;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(educacion.titulo),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(educacion.institucion),
                            Text(educacion.campoEstudio),
                            Text(
                              '${DateFormat('MM/yyyy').format(educacion.fechaInicio)} - ${educacion.esActual ? 'En curso' : DateFormat('MM/yyyy').format(educacion.fechaFin!)}',
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            provider.removeEducacion(index);
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
