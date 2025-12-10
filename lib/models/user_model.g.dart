// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      nombre: fields[0] as String,
      apellido: fields[1] as String,
      titulo: fields[2] as String,
      email: fields[3] as String,
      telefono: fields[4] as String,
      direccion: fields[5] as String,
      ciudad: fields[6] as String,
      pais: fields[7] as String,
      latitud: fields[8] as double?,
      longitud: fields[9] as double?,
      resumen: fields[10] as String,
      experiencias: (fields[11] as List).cast<ExperienciaModel>(),
      habilidades: (fields[12] as List).cast<String>(),
      educacion: (fields[13] as List).cast<EducacionModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.nombre)
      ..writeByte(1)
      ..write(obj.apellido)
      ..writeByte(2)
      ..write(obj.titulo)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.telefono)
      ..writeByte(5)
      ..write(obj.direccion)
      ..writeByte(6)
      ..write(obj.ciudad)
      ..writeByte(7)
      ..write(obj.pais)
      ..writeByte(8)
      ..write(obj.latitud)
      ..writeByte(9)
      ..write(obj.longitud)
      ..writeByte(10)
      ..write(obj.resumen)
      ..writeByte(11)
      ..write(obj.experiencias)
      ..writeByte(12)
      ..write(obj.habilidades)
      ..writeByte(13)
      ..write(obj.educacion);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ExperienciaModelAdapter extends TypeAdapter<ExperienciaModel> {
  @override
  final int typeId = 1;

  @override
  ExperienciaModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExperienciaModel(
      empresa: fields[0] as String,
      puesto: fields[1] as String,
      descripcion: fields[2] as String,
      fechaInicio: fields[3] as DateTime,
      fechaFin: fields[4] as DateTime?,
      esActual: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ExperienciaModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.empresa)
      ..writeByte(1)
      ..write(obj.puesto)
      ..writeByte(2)
      ..write(obj.descripcion)
      ..writeByte(3)
      ..write(obj.fechaInicio)
      ..writeByte(4)
      ..write(obj.fechaFin)
      ..writeByte(5)
      ..write(obj.esActual);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExperienciaModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EducacionModelAdapter extends TypeAdapter<EducacionModel> {
  @override
  final int typeId = 2;

  @override
  EducacionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EducacionModel(
      institucion: fields[0] as String,
      titulo: fields[1] as String,
      campoEstudio: fields[2] as String,
      fechaInicio: fields[3] as DateTime,
      fechaFin: fields[4] as DateTime?,
      esActual: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, EducacionModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.institucion)
      ..writeByte(1)
      ..write(obj.titulo)
      ..writeByte(2)
      ..write(obj.campoEstudio)
      ..writeByte(3)
      ..write(obj.fechaInicio)
      ..writeByte(4)
      ..write(obj.fechaFin)
      ..writeByte(5)
      ..write(obj.esActual);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EducacionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
