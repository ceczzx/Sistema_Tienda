// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'proveedor.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProveedorAdapter extends TypeAdapter<Proveedor> {
  @override
  final int typeId = 4;

  @override
  Proveedor read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Proveedor(
      id: fields[0] as String,
      nombre: fields[1] as String,
      montoDeuda: fields[2] as double,
      fechaCompra: fields[3] as DateTime,
      fechaVencimiento: fields[4] as DateTime?,
      telefono: fields[5] as String?,
      descripcionProducto: fields[6] as String?,
      pagado: fields[7] as bool,
      urgencia: fields[8] as NivelUrgencia,
    );
  }

  @override
  void write(BinaryWriter writer, Proveedor obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nombre)
      ..writeByte(2)
      ..write(obj.montoDeuda)
      ..writeByte(3)
      ..write(obj.fechaCompra)
      ..writeByte(4)
      ..write(obj.fechaVencimiento)
      ..writeByte(5)
      ..write(obj.telefono)
      ..writeByte(6)
      ..write(obj.descripcionProducto)
      ..writeByte(7)
      ..write(obj.pagado)
      ..writeByte(8)
      ..write(obj.urgencia);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProveedorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class NivelUrgenciaAdapter extends TypeAdapter<NivelUrgencia> {
  @override
  final int typeId = 3;

  @override
  NivelUrgencia read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return NivelUrgencia.vencido;
      case 1:
        return NivelUrgencia.urgente;
      case 2:
        return NivelUrgencia.alta;
      case 3:
        return NivelUrgencia.media;
      case 4:
        return NivelUrgencia.normal;
      case 5:
        return NivelUrgencia.pagado;
      case 6:
        return NivelUrgencia.proximo;
      default:
        return NivelUrgencia.vencido;
    }
  }

  @override
  void write(BinaryWriter writer, NivelUrgencia obj) {
    switch (obj) {
      case NivelUrgencia.vencido:
        writer.writeByte(0);
        break;
      case NivelUrgencia.urgente:
        writer.writeByte(1);
        break;
      case NivelUrgencia.alta:
        writer.writeByte(2);
        break;
      case NivelUrgencia.media:
        writer.writeByte(3);
        break;
      case NivelUrgencia.normal:
        writer.writeByte(4);
        break;
      case NivelUrgencia.pagado:
        writer.writeByte(5);
        break;
      case NivelUrgencia.proximo:
        writer.writeByte(6);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NivelUrgenciaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
