import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  final String nombre;

  @HiveField(1)
  final String apellido;

  @HiveField(2)
  final String titulo;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final String telefono;

  @HiveField(5)
  final String direccion;

  @HiveField(6)
  final String ciudad;

  @HiveField(7)
  final String pais;

  @HiveField(8)
  final double? latitud;

  @HiveField(9)
  final double? longitud;

  @HiveField(10)
  final String resumen;

  @HiveField(11)
  final List<ExperienciaModel> experiencias;

  @HiveField(12)
  final List<String> habilidades;

  @HiveField(13)
  final List<EducacionModel> educacion;

  @HiveField(14) // Nuevo campo para hobbies
  final List<String> hobbies;

  UserModel({
    required this.nombre,
    required this.apellido,
    required this.titulo,
    required this.email,
    required this.telefono,
    required this.direccion,
    required this.ciudad,
    required this.pais,
    this.latitud,
    this.longitud,
    required this.resumen,
    required this.experiencias,
    required this.habilidades,
    required this.educacion,
    List<String>? hobbies, // Hobbies opcional
  }) : hobbies = hobbies ?? [];

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'titulo': titulo,
      'email': email,
      'telefono': telefono,
      'direccion': direccion,
      'ciudad': ciudad,
      'pais': pais,
      'latitud': latitud,
      'longitud': longitud,
      'resumen': resumen,
      'experiencias': experiencias.map((e) => e.toJson()).toList(),
      'habilidades': habilidades,
      'educacion': educacion.map((e) => e.toJson()).toList(),
      'hobbies': hobbies, // Incluir hobbies en el JSON
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      titulo: json['titulo'] ?? '',
      email: json['email'] ?? '',
      telefono: json['telefono'] ?? '',
      direccion: json['direccion'] ?? '',
      ciudad: json['ciudad'] ?? '',
      pais: json['pais'] ?? '',
      latitud: json['latitud']?.toDouble(),
      longitud: json['longitud']?.toDouble(),
      resumen: json['resumen'] ?? '',
      experiencias: (json['experiencias'] as List?)
              ?.map((e) => ExperienciaModel.fromJson(e))
              .toList() ??
          [],
      habilidades: List<String>.from(json['habilidades'] ?? []),
      educacion: (json['educacion'] as List?)
              ?.map((e) => EducacionModel.fromJson(e))
              .toList() ??
          [],
      hobbies:
          List<String>.from(json['hobbies'] ?? []), // Cargar hobbies desde JSON
    );
  }

  UserModel copyWith({
    String? nombre,
    String? apellido,
    String? titulo,
    String? email,
    String? telefono,
    String? direccion,
    String? ciudad,
    String? pais,
    double? latitud,
    double? longitud,
    String? resumen,
    List<ExperienciaModel>? experiencias,
    List<String>? habilidades,
    List<EducacionModel>? educacion,
    List<String>? hobbies, // Nuevo parámetro para hobbies
  }) {
    return UserModel(
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      titulo: titulo ?? this.titulo,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      ciudad: ciudad ?? this.ciudad,
      pais: pais ?? this.pais,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      resumen: resumen ?? this.resumen,
      experiencias: experiencias ?? this.experiencias,
      habilidades: habilidades ?? this.habilidades,
      educacion: educacion ?? this.educacion,
      hobbies: hobbies ?? this.hobbies, // Copiar hobbies
    );
  }
}

@HiveType(typeId: 1)
class ExperienciaModel extends HiveObject {
  @HiveField(0)
  final String empresa;

  @HiveField(1)
  final String puesto;

  @HiveField(2)
  final String descripcion;

  @HiveField(3)
  final DateTime fechaInicio;

  @HiveField(4)
  final DateTime? fechaFin;

  @HiveField(5)
  final bool esActual;

  ExperienciaModel({
    required this.empresa,
    required this.puesto,
    required this.descripcion,
    required this.fechaInicio,
    this.fechaFin,
    required this.esActual,
  });

  Map<String, dynamic> toJson() {
    return {
      'empresa': empresa,
      'puesto': puesto,
      'descripcion': descripcion,
      'fechaInicio': fechaInicio.toIso8601String(),
      'fechaFin': fechaFin?.toIso8601String(),
      'esActual': esActual,
    };
  }

  factory ExperienciaModel.fromJson(Map<String, dynamic> json) {
    return ExperienciaModel(
      empresa: json['empresa'] ?? '',
      puesto: json['puesto'] ?? '',
      descripcion: json['descripcion'] ?? '',
      fechaInicio: DateTime.parse(json['fechaInicio']),
      fechaFin:
          json['fechaFin'] != null ? DateTime.parse(json['fechaFin']) : null,
      esActual: json['esActual'] ?? false,
    );
  }
}

@HiveType(typeId: 2)
class EducacionModel extends HiveObject {
  @HiveField(0)
  final String institucion;

  @HiveField(1)
  final String titulo;

  @HiveField(2)
  final String campoEstudio;

  @HiveField(3)
  final DateTime fechaInicio;

  @HiveField(4)
  final DateTime? fechaFin;

  @HiveField(5)
  final bool esActual;

  EducacionModel({
    required this.institucion,
    required this.titulo,
    required this.campoEstudio,
    required this.fechaInicio,
    this.fechaFin,
    required this.esActual,
  });

  Map<String, dynamic> toJson() {
    return {
      'institucion': institucion,
      'titulo': titulo,
      'campoEstudio': campoEstudio,
      'fechaInicio': fechaInicio.toIso8601String(),
      'fechaFin': fechaFin?.toIso8601String(),
      'esActual': esActual,
    };
  }

  factory EducacionModel.fromJson(Map<String, dynamic> json) {
    return EducacionModel(
      institucion: json['institucion'] ?? '',
      titulo: json['titulo'] ?? '',
      campoEstudio: json['campoEstudio'] ?? '',
      fechaInicio: DateTime.parse(json['fechaInicio']),
      fechaFin:
          json['fechaFin'] != null ? DateTime.parse(json['fechaFin']) : null,
      esActual: json['esActual'] ?? false,
    );
  }
}
