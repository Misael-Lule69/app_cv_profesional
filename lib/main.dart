import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cv_provider.dart';
import 'views/data_entry_view.dart';
import 'views/cv_view.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Hive
  await DatabaseService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final provider = CVProvider();
        // Cargar datos guardados al inicializar
        provider.loadUserFromDatabase();
        return provider;
      },
      child: MaterialApp(
        title: 'CV Profesional',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          fontFamily: 'Times New Roman',
        ),
        home: const HomePage(),
        routes: {
          '/dataEntry': (context) => const DataEntryView(),
          '/cv': (context) => const CVView(),
        },
        debugShowCheckedModeBanner: false, // ✅ Esto quita la etiqueta debug
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CV Profesional'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[50]!, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono principal
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(60),
                  ),
                  child: Icon(
                    Icons.person_outline,
                    size: 60,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(height: 32),

                // Título principal
                Text(
                  'Crea tu CV Profesional',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Subtítulo
                Text(
                  'Genera un currículum vitae profesional con formato Harvard, validación de ubicación y autocompletado de habilidades.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // Características principales
                _buildFeatureCard(
                  icon: Icons.edit_document,
                  title: 'Formulario Completo',
                  description:
                      'Ingresa toda tu información profesional de manera organizada',
                ),
                const SizedBox(height: 16),

                _buildFeatureCard(
                  icon: Icons.location_on,
                  title: 'Validación de Ubicación',
                  description: 'Geocodificación automática con Google Maps API',
                ),
                const SizedBox(height: 16),

                _buildFeatureCard(
                  icon: Icons.auto_awesome,
                  title: 'Autocompletado de Habilidades',
                  description:
                      'Sugerencias inteligentes para tus habilidades profesionales',
                ),
                const SizedBox(height: 16),

                _buildFeatureCard(
                  icon: Icons.description,
                  title: 'Formato Harvard',
                  description: 'CV profesional con diseño limpio y elegante',
                ),
                const SizedBox(height: 40),

                // Botón principal - CORREGIDO
                Consumer<CVProvider>(
                  builder: (context, provider, child) {
                    return Column(
                      children: [
                        // Botón principal
                        Container(
                          width: double.infinity,
                          height: 56,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ElevatedButton(
                            onPressed: () {
                              // Navegación corregida - usando named route
                              Navigator.pushNamed(context, '/dataEntry');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[800],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                            child: const Text(
                              'Comenzar',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        // Indicador de guardado separado
                        if (provider.hasSavedData()) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.3),
                                  spreadRadius: 1,
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'CV Guardado',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Información adicional
                Text(
                  'Desarrollado con Flutter y IA',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(icon, color: Colors.blue[800], size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
