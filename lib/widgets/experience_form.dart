import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cv_provider.dart';
import '../models/user_model.dart';

class ExperienceForm extends StatefulWidget {
  const ExperienceForm({super.key});

  @override
  State<ExperienceForm> createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<ExperienceForm> {
  final _formKey = GlobalKey<FormState>();
  final _empresaController = TextEditingController();
  final _puestoController = TextEditingController();
  final _descripcionController = TextEditingController();

  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  bool _esActual = false;

  @override
  void dispose() {
    _empresaController.dispose();
    _puestoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _addExperience() {
    if (_formKey.currentState!.validate() && _fechaInicio != null) {
      final provider = Provider.of<CVProvider>(context, listen: false);

      final experiencia = ExperienciaModel(
        empresa: _empresaController.text,
        puesto: _puestoController.text,
        descripcion: _descripcionController.text,
        fechaInicio: _fechaInicio!,
        fechaFin: _esActual ? null : _fechaFin,
        esActual: _esActual,
      );

      provider.addExperiencia(experiencia);

      // Limpiar formulario
      _empresaController.clear();
      _puestoController.clear();
      _descripcionController.clear();
      _fechaInicio = null;
      _fechaFin = null;
      _esActual = false;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Experiencia agregada')));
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
            'Experiencia Laboral',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _empresaController,
                  decoration: const InputDecoration(
                    labelText: 'Empresa *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'El nombre de la empresa es obligatorio';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _puestoController,
                  decoration: const InputDecoration(
                    labelText: 'Puesto *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'El puesto es obligatorio';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descripcionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción de responsabilidades *',
                    border: OutlineInputBorder(),
                    hintText:
                        'Describe tus principales responsabilidades y logros...',
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'La descripción es obligatoria';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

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
                                ? 'Trabajo actual'
                                : (_fechaFin != null
                                      ? DateFormat('MM/yyyy').format(_fechaFin!)
                                      : 'Fecha de fin'),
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
                  title: const Text('Trabajo actual'),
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
                  onPressed: _addExperience,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Agregar Experiencia'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Lista de experiencias existentes
          Consumer<CVProvider>(
            builder: (context, provider, child) {
              if (provider.user.experiencias.isEmpty) {
                return const Center(
                  child: Text(
                    'No hay experiencias agregadas',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Experiencias Agregadas:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...provider.user.experiencias.asMap().entries.map((entry) {
                    final index = entry.key;
                    final experiencia = entry.value;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(experiencia.puesto),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(experiencia.empresa),
                            Text(
                              '${DateFormat('MM/yyyy').format(experiencia.fechaInicio)} - ${experiencia.esActual ? 'Actual' : DateFormat('MM/yyyy').format(experiencia.fechaFin!)}',
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            provider.removeExperiencia(index);
                          },
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
