# CV Profesional - Aplicación Flutter

Una aplicación móvil desarrollada en Flutter para crear currículums vitae profesionales con formato Harvard, integración de APIs de geocodificación y autocompletado de habilidades.

## Características Principales

### ✅ Vista de Entrada de Datos
- Formulario completo con información básica (nombre, título, experiencia, habilidades, etc.)
- Validación de campos obligatorios
- Interfaz intuitiva con navegación por páginas

### ✅ Vista de CV Final
- Presentación visualmente atractiva en formato Harvard
- Diseño limpio y profesional (blanco y negro)
- Fuente Times New Roman para mayor profesionalismo
- Jerarquía clara con negritas y mayúsculas estratégicas

### ✅ Arquitectura Profesional
- Patrón Provider para gestión de estado avanzada
- Separación clara de responsabilidades (Models, Services, Providers, Views)
- Manejo eficiente de datos y flujo de la aplicación

### ✅ Integración de APIs

#### 1. API de Geo-codificación (Validación de Ubicación)
- Integración con Google Maps Geocoding API
- Validación automática de direcciones
- Obtención de coordenadas precisas (Latitud y Longitud)
- Mapa estático en el CV final centrado en las coordenadas obtenidas

#### 2. API de Autocompletado de Habilidades
- Sistema de sugerencias inteligentes para habilidades
- Validación de habilidades contra lista predefinida
- Interfaz similar a LinkedIn para selección de habilidades
- Solo habilidades validadas aparecen en el CV final

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada de la aplicación
├── models/
│   └── user_model.dart      # Modelos de datos (Usuario, Experiencia, Educación)
├── providers/
│   └── cv_provider.dart     # Gestión de estado con Provider
├── services/
│   ├── geocoding_service.dart    # Servicio de geocodificación
│   └── skills_service.dart       # Servicio de autocompletado de habilidades
├── views/
│   ├── data_entry_view.dart     # Vista de entrada de datos
│   └── cv_view.dart            # Vista final del CV
└── widgets/
    ├── experience_form.dart     # Widget para formulario de experiencia
    ├── education_form.dart     # Widget para formulario de educación
    └── skill_autocomplete_field.dart  # Widget de autocompletado de habilidades
```

## Configuración Requerida

### 1. Dependencias
Las siguientes dependencias ya están configuradas en `pubspec.yaml`:
- `provider: ^6.1.2` - Gestión de estado
- `http: ^1.2.2` - Peticiones HTTP
- `google_maps_flutter: ^2.6.1` - Google Maps
- `geolocator: ^13.0.1` - Servicios de ubicación
- `form_validator: ^2.1.1` - Validación de formularios
- `intl: ^0.19.0` - Formateo de fechas

### 2. Google Maps API Key
Para usar la funcionalidad de geocodificación, necesitas:

1. Obtener una API Key de Google Maps:
   - Ve a [Google Cloud Console](https://console.cloud.google.com/)
   - Crea un nuevo proyecto o selecciona uno existente
   - Habilita la API de Geocoding
   - Crea una API Key

2. Configurar la API Key:
   - En `lib/services/geocoding_service.dart`, reemplaza `YOUR_GOOGLE_MAPS_API_KEY` con tu API key real
   - En `android/app/src/main/AndroidManifest.xml`, reemplaza `YOUR_GOOGLE_MAPS_API_KEY` con tu API key real

### 3. Instalación y Ejecución

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en dispositivo/emulador
flutter run
```

## Funcionalidades Implementadas

### Formulario de Entrada de Datos
- **Página 1**: Información básica (nombre, apellido, título, email, teléfono, dirección, resumen)
- **Página 2**: Experiencia laboral (empresa, puesto, descripción, fechas)
- **Página 3**: Educación (institución, título, campo de estudio, fechas)
- **Página 4**: Habilidades con autocompletado

### Validación de Ubicación
- Al ingresar dirección, ciudad y país, la app valida automáticamente la ubicación
- Obtiene coordenadas precisas usando Google Maps Geocoding API
- Muestra un mapa estático en el CV final centrado en la ubicación

### Autocompletado de Habilidades
- Lista predefinida de habilidades profesionales populares
- Sugerencias en tiempo real mientras escribes
- Solo habilidades validadas pueden ser agregadas al CV
- Interfaz intuitiva con chips para mostrar habilidades seleccionadas

### CV en Formato Harvard
- Diseño minimalista en blanco y negro
- Fuente Times New Roman para profesionalismo
- Jerarquía clara con secciones bien definidas
- Información organizada de manera profesional
- Mapa integrado mostrando la ubicación del candidato

## Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo móvil
- **Dart**: Lenguaje de programación
- **Provider**: Patrón de gestión de estado
- **Google Maps API**: Geocodificación y mapas
- **HTTP**: Comunicación con APIs externas
- **Material Design**: Sistema de diseño de Google

## Arquitectura

La aplicación sigue el patrón **Provider** para la gestión de estado, con una arquitectura limpia que separa:

- **Models**: Estructuras de datos
- **Services**: Lógica de negocio y comunicación con APIs
- **Providers**: Gestión de estado global
- **Views**: Interfaces de usuario
- **Widgets**: Componentes reutilizables

## Características Técnicas

- ✅ Gestión de estado avanzada con Provider
- ✅ Integración de APIs externas
- ✅ Validación de formularios
- ✅ Navegación fluida entre pantallas
- ✅ Diseño responsivo
- ✅ Manejo de errores
- ✅ Interfaz intuitiva y profesional

## Próximas Mejoras

- [ ] Exportar CV a PDF
- [ ] Compartir CV por diferentes medios
- [ ] Plantillas adicionales de CV
- [ ] Guardar múltiples CVs
- [ ] Sincronización en la nube
- [ ] Modo offline

---

**Desarrollado con Flutter y IA** 🚀

Esta aplicación demuestra un dominio avanzado en desarrollo móvil con Flutter, implementando arquitecturas profesionales, integración de APIs complejas y diseño de interfaz de usuario de alta calidad.