import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/geocoding_service.dart';
import '../services/skills_service.dart';
import '../services/universities_service.dart';
import '../services/database_service.dart';

class CVProvider extends ChangeNotifier {
  UserModel _user = UserModel(
    nombre: '',
    apellido: '',
    titulo: '',
    email: '',
    telefono: '',
    direccion: '',
    ciudad: '',
    pais: '',
    resumen: '',
    experiencias: [],
    habilidades: [],
    educacion: [],
    hobbies: [], // Inicializado como lista vacía
  );

  // ... (otros campos permanecen igual)
  bool _isLoading = false;
  String? _error;
  List<String> _skillSuggestions = [];
  List<String> _universitySuggestions = [];
  bool _isValidatingLocation = false;
  bool _isValidatingSkills = false;
  bool _isSaving = false;

  // Getters
  UserModel get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<String> get skillSuggestions => _skillSuggestions;
  List<String> get universitySuggestions => _universitySuggestions;
  bool get isValidatingLocation => _isValidatingLocation;
  bool get isValidatingSkills => _isValidatingSkills;
  bool get isSaving => _isSaving;

  // Métodos para hobbies
  void addHobby(String hobby) {
    if (hobby.trim().isNotEmpty && !_user.hobbies.contains(hobby.trim())) {
      _user = _user.copyWith(
        hobbies: [..._user.hobbies, hobby.trim()],
      );
      notifyListeners();
    }
  }

  void removeHobby(String hobby) {
    final hobbies = List<String>.from(_user.hobbies);
    hobbies.remove(hobby);
    _user = _user.copyWith(hobbies: hobbies);
    notifyListeners();
  }

  void removeHobbyAtIndex(int index) {
    if (index >= 0 && index < _user.hobbies.length) {
      final hobbies = List<String>.from(_user.hobbies);
      hobbies.removeAt(index);
      _user = _user.copyWith(hobbies: hobbies);
      notifyListeners();
    }
  }

  void updateHobbies(List<String> hobbies) {
    _user = _user.copyWith(hobbies: hobbies);
    notifyListeners();
  }

  // Método para actualizar datos del usuario (actualizado)
  void updateBasicInfo({
    String? nombre,
    String? apellido,
    String? titulo,
    String? email,
    String? telefono,
    String? direccion,
    String? ciudad,
    String? pais,
    String? resumen,
    double? latitud,
    double? longitud,
    List<String>? hobbies,
  }) {
    _user = _user.copyWith(
      nombre: nombre,
      apellido: apellido,
      titulo: titulo,
      email: email,
      telefono: telefono,
      direccion: direccion,
      ciudad: ciudad,
      pais: pais,
      resumen: resumen,
      latitud: latitud,
      longitud: longitud,
      hobbies: hobbies,
    );
    notifyListeners();
  }

  // ... (el resto de los métodos permanecen igual)
  void addExperiencia(ExperienciaModel experiencia) {
    _user = _user.copyWith(experiencias: [..._user.experiencias, experiencia]);
    notifyListeners();
  }

  void removeExperiencia(int index) {
    if (index >= 0 && index < _user.experiencias.length) {
      final experiencias = List<ExperienciaModel>.from(_user.experiencias);
      experiencias.removeAt(index);
      _user = _user.copyWith(experiencias: experiencias);
      notifyListeners();
    }
  }

  void addEducacion(EducacionModel educacion) {
    _user = _user.copyWith(educacion: [..._user.educacion, educacion]);
    notifyListeners();
  }

  void removeEducacion(int index) {
    if (index >= 0 && index < _user.educacion.length) {
      final educacion = List<EducacionModel>.from(_user.educacion);
      educacion.removeAt(index);
      _user = _user.copyWith(educacion: educacion);
      notifyListeners();
    }
  }

  void addHabilidad(String habilidad) {
    if (!_user.habilidades.contains(habilidad)) {
      _user = _user.copyWith(habilidades: [..._user.habilidades, habilidad]);
      notifyListeners();
    }
  }

  void removeHabilidad(String habilidad) {
    final habilidades = List<String>.from(_user.habilidades);
    habilidades.remove(habilidad);
    _user = _user.copyWith(habilidades: habilidades);
    notifyListeners();
  }

  Future<void> validateLocation() async {
    if (_user.direccion.isEmpty && _user.ciudad.isEmpty && _user.pais.isEmpty) {
      _error = 'Ingresa al menos una dirección, ciudad o país';
      notifyListeners();
      return;
    }

    _isValidatingLocation = true;
    _error = null;
    notifyListeners();

    try {
      String fullAddress = _user.direccion;
      if (_user.ciudad.isNotEmpty) {
        fullAddress +=
            fullAddress.isNotEmpty ? ', ${_user.ciudad}' : _user.ciudad;
      }
      if (_user.pais.isNotEmpty) {
        fullAddress += fullAddress.isNotEmpty ? ', ${_user.pais}' : _user.pais;
      }

      final locationData = await GeocodingService.getCoordinates(fullAddress);

      if (locationData != null) {
        final double lat = locationData['lat'];
        final double lng = locationData['lng'];
        final String formattedAddress = locationData['formatted_address'];
        final String city = locationData['city'];
        final String country = locationData['country'];

        _user = _user.copyWith(
          latitud: lat,
          longitud: lng,
          direccion: formattedAddress,
          ciudad: city.isNotEmpty ? city : _user.ciudad,
          pais: country.isNotEmpty ? country : _user.pais,
        );

        await _saveUserToDatabase();
        _error = null;
      } else {
        _error =
            'No se pudo validar la ubicación. Verifica la dirección ingresada.';
      }
    } catch (e) {
      _error = 'Error al validar la ubicación: $e';
    }

    _isValidatingLocation = false;
    notifyListeners();
  }

  Future<void> updateLocation(double lat, double lng, String address) async {
    _isValidatingLocation = true;
    _error = null;
    notifyListeners();

    try {
      final formattedAddress =
          await GeocodingService.getFormattedAddress(lat, lng);

      _user = _user.copyWith(
        latitud: lat,
        longitud: lng,
        direccion: formattedAddress ?? address,
      );

      await _saveUserToDatabase();
      _error = null;
    } catch (e) {
      _error = 'Error al obtener la dirección: $e';
    }

    _isValidatingLocation = false;
    notifyListeners();
  }

  Future<void> _saveUserToDatabase() async {
    try {
      await DatabaseService.saveUser(_user);
    } catch (e) {
      print('❌ Error al guardar datos: $e');
    }
  }

  String getStaticMapUrl({int width = 400, int height = 200}) {
    if (_user.latitud != null && _user.longitud != null) {
      return GeocodingService.getStaticMapUrl(
        _user.latitud!,
        _user.longitud!,
        width: width,
        height: height,
      );
    }
    return '';
  }

  Future<void> getSkillSuggestions(String query) async {
    _isValidatingSkills = true;
    notifyListeners();

    try {
      _skillSuggestions = await SkillsService.getSkillSuggestions(query);
    } catch (e) {
      _error = 'Error obteniendo sugerencias de habilidades: $e';
    }

    _isValidatingSkills = false;
    notifyListeners();
  }

  Future<void> getUniversitySuggestions(String query) async {
    try {
      _universitySuggestions =
          await UniversitiesService.getUniversitySuggestions(query);
      notifyListeners();
    } catch (e) {
      _error = 'Error obteniendo sugerencias de universidades: $e';
      notifyListeners();
    }
  }

  Future<bool> validateSkill(String skill) async {
    try {
      return await SkillsService.validateSkill(skill);
    } catch (e) {
      _error = 'Error validando habilidad: $e';
      return false;
    }
  }

  void clearSkillSuggestions() {
    _skillSuggestions.clear();
    notifyListeners();
  }

  void clearUniversitySuggestions() {
    _universitySuggestions.clear();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  bool isCVComplete() {
    return _user.nombre.isNotEmpty &&
        _user.apellido.isNotEmpty &&
        _user.titulo.isNotEmpty &&
        _user.email.isNotEmpty &&
        _user.telefono.isNotEmpty &&
        _user.resumen.isNotEmpty &&
        _user.experiencias.isNotEmpty &&
        _user.habilidades.isNotEmpty;
  }

  Future<void> loadUserFromDatabase() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final savedUser = DatabaseService.loadUser();
      if (savedUser != null) {
        _user = savedUser;
      }
    } catch (e) {
      _error = 'Error al cargar datos guardados: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> saveUserToDatabase() async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await DatabaseService.saveUser(_user);
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al guardar datos: $e';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteUserFromDatabase() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await DatabaseService.deleteUser();
      _user = UserModel(
        nombre: '',
        apellido: '',
        titulo: '',
        email: '',
        telefono: '',
        direccion: '',
        ciudad: '',
        pais: '',
        resumen: '',
        experiencias: [],
        habilidades: [],
        educacion: [],
        hobbies: [],
      );
    } catch (e) {
      _error = 'Error al eliminar datos: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  bool hasSavedData() {
    return DatabaseService.hasUserData();
  }

  Map<String, dynamic> getDatabaseStats() {
    return DatabaseService.getDatabaseStats();
  }

  void clearAllSuggestions() {
    _skillSuggestions.clear();
    _universitySuggestions.clear();
    _error = null;
    notifyListeners();
  }
}
