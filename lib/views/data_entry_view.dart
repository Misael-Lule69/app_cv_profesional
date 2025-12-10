import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cv_provider.dart';
import '../widgets/skill_autocomplete_field.dart';
import '../widgets/experience_form.dart';
import '../widgets/education_form.dart';
import '../widgets/hobbies_form.dart';
import '../widgets/location_picker.dart';

class DataEntryView extends StatefulWidget {
  const DataEntryView({super.key});

  @override
  State<DataEntryView> createState() => _DataEntryViewState();
}

class _DataEntryViewState extends State<DataEntryView> {
  // Clave global para validar formulario
  final _formKey = GlobalKey<FormState>();
  // Controlador para navegación entre páginas
  final _pageController = PageController();
  // Página actual del formulario
  int _currentPage = 0;

  // Controladores para campos de texto
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _tituloController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _direccionController = TextEditingController();
  final _ciudadController = TextEditingController();
  final _paisController = TextEditingController();
  final _resumenController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Carga datos del usuario al iniciar
    _loadUserData();

    // Listener para cambios de página
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentPage = _pageController.page!.round();
        });
        _loadUserData();
      }
    });
  }

  // Carga datos del usuario desde la base de datos
  void _loadUserData() async {
    final provider = Provider.of<CVProvider>(context, listen: false);
    await provider.loadUserFromDatabase();
    final user = provider.user;

    // Llena los controladores con datos existentes
    _nombreController.text = user.nombre;
    _apellidoController.text = user.apellido;
    _tituloController.text = user.titulo;
    _emailController.text = user.email;
    _telefonoController.text = user.telefono;
    _direccionController.text = user.direccion;
    _ciudadController.text = user.ciudad;
    _paisController.text = user.pais;
    _resumenController.text = user.resumen;
  }

  @override
  void dispose() {
    // Limpia todos los controladores
    _nombreController.dispose();
    _apellidoController.dispose();
    _tituloController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    _ciudadController.dispose();
    _paisController.dispose();
    _resumenController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // Guarda información básica en el provider
  void _saveBasicInfo() {
    final provider = Provider.of<CVProvider>(context, listen: false);
    provider.updateBasicInfo(
      nombre: _nombreController.text,
      apellido: _apellidoController.text,
      titulo: _tituloController.text,
      email: _emailController.text,
      telefono: _telefonoController.text,
      direccion: _direccionController.text,
      ciudad: _ciudadController.text,
      pais: _paisController.text,
      resumen: _resumenController.text,
    );
  }

  // Guardado automático sin interacción del usuario
  Future<void> _autoSave() async {
    _saveBasicInfo();
    final provider = Provider.of<CVProvider>(context, listen: false);
    final success = await provider.saveUserToDatabase();

    // Muestra confirmación si se guardó correctamente
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Datos guardados automáticamente'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  // Navega a la siguiente página
  void _nextPage() async {
    if (_currentPage < 4) {
      await _autoSave();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // Navega a la página anterior
  void _previousPage() async {
    if (_currentPage > 0) {
      await _autoSave();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear CV Profesional'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        centerTitle: true,
        // Acciones en AppBar: guardado, carga y estado
        actions: [
          // Indicador de guardado automático
          Consumer<CVProvider>(
            builder: (context, provider, child) {
              if (provider.isSaving) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Guardando...',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          // Botón guardar manual
          Consumer<CVProvider>(
            builder: (context, provider, child) {
              return IconButton(
                onPressed: provider.isSaving
                    ? null
                    : () async {
                        _saveBasicInfo();
                        final success = await provider.saveUserToDatabase();
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('CV guardado exitosamente'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Error al guardar: ${provider.error}',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.save),
                tooltip: 'Guardar CV',
              );
            },
          ),
          // Botón cargar datos existentes
          Consumer<CVProvider>(
            builder: (context, provider, child) {
              return IconButton(
                onPressed: provider.isLoading
                    ? null
                    : () async {
                        await provider.loadUserFromDatabase();
                        _loadUserData();
                        if (provider.hasSavedData()) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('CV cargado exitosamente'),
                              backgroundColor: Colors.blue,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No hay datos guardados'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      },
                icon: provider.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.download),
                tooltip: 'Cargar CV guardado',
              );
            },
          ),
        ],
      ),
      body: Consumer<CVProvider>(
        builder: (context, provider, child) {
          return SafeArea(
            child: Column(
              children: [
                // Barra de progreso (5 páginas)
                LinearProgressIndicator(
                  value: (_currentPage + 1) / 5,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[800]!),
                ),

                // Contenido de páginas con PageView
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    children: [
                      _buildBasicInfoPage(), // Página 1: Info básica
                      _buildExperiencePage(), // Página 2: Experiencia
                      _buildEducationPage(), // Página 3: Educación
                      _buildSkillsPage(), // Página 4: Habilidades
                      _buildHobbiesPage(), // Página 5: Hobbies
                    ],
                  ),
                ),

                // Barra inferior de navegación
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Botón anterior (solo si no es primera página)
                      if (_currentPage > 0)
                        ElevatedButton(
                          onPressed: _previousPage,
                          child: const Text('Anterior'),
                        )
                      else
                        const SizedBox.shrink(),
                      // Botón siguiente o finalizar
                      if (_currentPage < 4)
                        ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[800],
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Siguiente'),
                        )
                      else
                        ElevatedButton(
                          onPressed: () async {
                            await _autoSave();
                            Navigator.pushNamed(context, '/cv');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[800],
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Ver CV'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Página 1: Información personal básica
  Widget _buildBasicInfoPage() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Información Básica',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Nombre y apellido en fila
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El nombre es obligatorio';
                        }
                        return null;
                      },
                      onChanged: (value) => _saveBasicInfo(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _apellidoController,
                      decoration: const InputDecoration(
                        labelText: 'Apellido *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El apellido es obligatorio';
                        }
                        return null;
                      },
                      onChanged: (value) => _saveBasicInfo(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Título profesional
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título Profesional *',
                  border: OutlineInputBorder(),
                  hintText: 'Ej: Desarrollador Flutter Senior',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El título es obligatorio';
                  }
                  return null;
                },
                onChanged: (value) => _saveBasicInfo(),
              ),
              const SizedBox(height: 16),

              // Email con validación
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  border: OutlineInputBorder(),
                  hintText: 'tu@email.com',
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El email es obligatorio';
                  }
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value)) {
                    return 'Ingresa un email válido';
                  }
                  return null;
                },
                onChanged: (value) => _saveBasicInfo(),
              ),
              const SizedBox(height: 16),

              // Teléfono
              TextFormField(
                controller: _telefonoController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono *',
                  border: OutlineInputBorder(),
                  hintText: '+52 55 1234 5678',
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El teléfono es obligatorio';
                  }
                  return null;
                },
                onChanged: (value) => _saveBasicInfo(),
              ),
              const SizedBox(height: 16),

              // Sección de ubicación con mapa
              _buildLocationSection(),
              const SizedBox(height: 16),

              // Ciudad y país
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ciudadController,
                      decoration: const InputDecoration(
                        labelText: 'Ciudad',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => _saveBasicInfo(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _paisController,
                      decoration: const InputDecoration(
                        labelText: 'País',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => _saveBasicInfo(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Resumen profesional
              TextFormField(
                controller: _resumenController,
                decoration: const InputDecoration(
                  labelText: 'Resumen Profesional *',
                  border: OutlineInputBorder(),
                  hintText: 'Describe brevemente tu experiencia y objetivos...',
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El resumen es obligatorio';
                  }
                  return null;
                },
                onChanged: (value) => _saveBasicInfo(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Sección de ubicación con validación por mapa
  Widget _buildLocationSection() {
    return Consumer<CVProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Explicación de la funcionalidad
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[100]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Colors.blue[600], size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Validación de Ubicación',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '¿Qué hace esta función?',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Convierte tu dirección en coordenadas GPS usando Google Maps API\n'
                    '• Valida que la ubicación exista y sea correcta\n'
                    '• Permite mostrar un mapa en tu CV profesional\n'
                    '• Mejora la precisión de tu información de contacto',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blue[600],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Campo de dirección
            TextFormField(
              controller: _direccionController,
              decoration: const InputDecoration(
                labelText: 'Dirección',
                border: OutlineInputBorder(),
                hintText: 'Calle, número, colonia',
                suffixIcon: Icon(Icons.location_on),
              ),
              onChanged: (value) => _saveBasicInfo(),
            ),
            const SizedBox(height: 12),

            // Indicadores de estado
            if (provider.isValidatingLocation) const LinearProgressIndicator(),

            // Mensaje de error
            if (provider.error != null)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[800], size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        provider.error!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Mensaje de éxito
            if (provider.user.latitud != null && provider.user.longitud != null)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: Colors.green[800], size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✓ Ubicación validada correctamente',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[800],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Coordenadas: ${provider.user.latitud!.toStringAsFixed(4)}, '
                            '${provider.user.longitud!.toStringAsFixed(4)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green[700],
                            ),
                          ),
                          if (provider.user.direccion.isNotEmpty)
                            Text(
                              'Dirección: ${provider.user.direccion}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.green[700],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // Botones de acción para ubicación
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: provider.isValidatingLocation
                        ? null
                        : () {
                            if (_direccionController.text.isEmpty &&
                                _ciudadController.text.isEmpty &&
                                _paisController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Ingresa al menos una ciudad o dirección'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                              return;
                            }
                            provider.validateLocation();
                          },
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar por Dirección'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LocationPicker(
                            onLocationSelected: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Ubicación seleccionada en el mapa'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              // Actualiza campos con nueva ubicación
                              final provider = Provider.of<CVProvider>(context,
                                  listen: false);
                              if (provider.user.direccion.isNotEmpty) {
                                _direccionController.text =
                                    provider.user.direccion;
                              }
                            },
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.map),
                    label: const Text('Seleccionar en Mapa'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '💡 Puedes usar la búsqueda por dirección o seleccionar directamente en el mapa',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  // Páginas restantes usando widgets especializados
  Widget _buildExperiencePage() {
    return const ExperienceForm();
  }

  Widget _buildEducationPage() {
    return const EducationForm();
  }

  Widget _buildSkillsPage() {
    return const SkillAutocompleteField();
  }

  Widget _buildHobbiesPage() {
    return const HobbiesForm();
  }
}
