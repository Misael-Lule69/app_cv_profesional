# Configuración de la Aplicación CV Profesional

## Variables de Entorno Requeridas

### Google Maps API Key
Para que la funcionalidad de geocodificación funcione correctamente, necesitas configurar tu API Key de Google Maps:

1. **Obtener API Key:**
   - Ve a [Google Cloud Console](https://console.cloud.google.com/)
   - Crea un nuevo proyecto o selecciona uno existente
   - Habilita las siguientes APIs:
     - Geocoding API
     - Maps SDK for Android
     - Maps SDK for iOS
   - Crea una API Key con las restricciones apropiadas

2. **Configurar en el código:**
   
   **En `lib/services/geocoding_service.dart`:**
   ```dart
   static const String _apiKey = 'TU_API_KEY_AQUI';
   ```
   
   **En `android/app/src/main/AndroidManifest.xml`:**
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="TU_API_KEY_AQUI" />
   ```

3. **Para iOS (opcional):**
   Si planeas ejecutar en iOS, también necesitarás configurar la API Key en `ios/Runner/AppDelegate.swift`:
   ```swift
   import GoogleMaps
   
   func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
       GMSServices.provideAPIKey("TU_API_KEY_AQUI")
       GeneratedPluginRegistrant.register(with: self)
       return super.application(application, didFinishLaunchingWithOptions: launchOptions)
   }
   ```

## Instrucciones de Instalación

1. **Clonar el repositorio:**
   ```bash
   git clone <url-del-repositorio>
   cd app_cv_prof
   ```

2. **Instalar dependencias:**
   ```bash
   flutter pub get
   ```

3. **Configurar API Key:**
   - Reemplaza `YOUR_GOOGLE_MAPS_API_KEY` con tu API Key real en los archivos mencionados arriba

4. **Ejecutar la aplicación:**
   ```bash
   flutter run
   ```

## Características Implementadas

### ✅ Arquitectura Profesional
- Patrón Provider para gestión de estado
- Separación clara de responsabilidades
- Código modular y mantenible

### ✅ Integración de APIs
- **Geocodificación**: Validación automática de ubicaciones
- **Autocompletado**: Sugerencias inteligentes de habilidades

### ✅ Interfaz de Usuario
- Formulario completo de entrada de datos
- CV en formato Harvard profesional
- Navegación fluida entre pantallas

### ✅ Validaciones
- Campos obligatorios
- Formato de email
- Validación de ubicación
- Habilidades predefinidas

## Estructura de Archivos

```
lib/
├── main.dart                    # Punto de entrada
├── models/
│   └── user_model.dart         # Modelos de datos
├── providers/
│   └── cv_provider.dart        # Gestión de estado
├── services/
│   ├── geocoding_service.dart  # API de geocodificación
│   └── skills_service.dart     # API de habilidades
├── views/
│   ├── data_entry_view.dart    # Formulario de entrada
│   └── cv_view.dart           # Vista del CV final
└── widgets/
    ├── experience_form.dart     # Formulario de experiencia
    ├── education_form.dart     # Formulario de educación
    └── skill_autocomplete_field.dart  # Autocompletado
```

## Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo móvil
- **Provider**: Gestión de estado
- **Google Maps API**: Geocodificación y mapas
- **HTTP**: Comunicación con APIs
- **Material Design**: Sistema de diseño

## Próximas Mejoras

- [ ] Exportar CV a PDF
- [ ] Compartir CV
- [ ] Múltiples plantillas
- [ ] Modo offline
- [ ] Sincronización en la nube

---

**Nota**: Asegúrate de tener una API Key válida de Google Maps para que todas las funcionalidades trabajen correctamente.
