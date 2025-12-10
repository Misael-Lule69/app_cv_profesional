import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';

class DatabaseService {
  static const String _userBoxName = 'user_data';
  static const String _userKey = 'current_user';

  static Box<UserModel>? _userBox;

  /// Inicializa la base de datos Hive
  static Future<void> init() async {
    await Hive.initFlutter();

    // Registrar adaptadores
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ExperienciaModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(EducacionModelAdapter());
    }

    // Abrir cajas
    _userBox = await Hive.openBox<UserModel>(_userBoxName);
  }

  /// Guarda el CV del usuario
  static Future<void> saveUser(UserModel user) async {
    if (_userBox == null) {
      throw Exception('Base de datos no inicializada');
    }

    await _userBox!.put(_userKey, user);
  }

  /// Carga el CV del usuario
  static UserModel? loadUser() {
    if (_userBox == null) {
      return null;
    }

    return _userBox!.get(_userKey);
  }

  /// Verifica si existe un CV guardado
  static bool hasUserData() {
    if (_userBox == null) {
      return false;
    }

    return _userBox!.containsKey(_userKey);
  }

  /// Elimina el CV guardado
  static Future<void> deleteUser() async {
    if (_userBox == null) {
      return;
    }

    await _userBox!.delete(_userKey);
  }

  /// Cierra la base de datos
  static Future<void> close() async {
    await _userBox?.close();
  }

  /// Obtiene estadísticas de la base de datos
  static Map<String, dynamic> getDatabaseStats() {
    if (_userBox == null) {
      return {'error': 'Base de datos no inicializada'};
    }

    return {
      'hasData': hasUserData(),
      'boxSize': _userBox!.length,
      'boxName': _userBox!.name,
    };
  }
}
