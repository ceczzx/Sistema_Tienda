// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gasto.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GastoAdapter extends TypeAdapter<Gasto> {
  @override
  final int typeId = 0;

  @override
  Gasto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Gasto(
      id: fields[0] as String,
      monto: fields[1] as double,
      fecha: fields[2] as DateTime,
      descripcion: fields[3] as String,
      categoria: fields[4] as CategoriaGasto,
      pagado: fields[5] as bool,
      fechaVencimiento: fields[6] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Gasto obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.monto)
      ..writeByte(2)
      ..write(obj.fecha)
      ..writeByte(3)
      ..write(obj.descripcion)
      ..writeByte(4)
      ..write(obj.categoria)
      ..writeByte(5)
      ..write(obj.pagado)
      ..writeByte(6)
      ..write(obj.fechaVencimiento);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GastoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CategoriaGastoAdapter extends TypeAdapter<CategoriaGasto> {
  @override
  final int typeId = 1;

  @override
  CategoriaGasto read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CategoriaGasto.agua;
      case 1:
        return CategoriaGasto.luz;
      case 2:
        return CategoriaGasto.internet;
      case 3:
        return CategoriaGasto.telefono;
      case 4:
        return CategoriaGasto.alquiler;
      case 5:
        return CategoriaGasto.banco;
      case 6:
        return CategoriaGasto.personal;
      case 7:
        return CategoriaGasto.negocio;
      case 8:
        return CategoriaGasto.otro;
      default:
        return CategoriaGasto.agua;
    }
  }

  @override
  void write(BinaryWriter writer, CategoriaGasto obj) {
    switch (obj) {
      case CategoriaGasto.agua:
        writer.writeByte(0);
        break;
      case CategoriaGasto.luz:
        writer.writeByte(1);
        break;
      case CategoriaGasto.internet:
        writer.writeByte(2);
        break;
      case CategoriaGasto.telefono:
        writer.writeByte(3);
        break;
      case CategoriaGasto.alquiler:
        writer.writeByte(4);
        break;
      case CategoriaGasto.banco:
        writer.writeByte(5);
        break;
      case CategoriaGasto.personal:
        writer.writeByte(6);
        break;
      case CategoriaGasto.negocio:
        writer.writeByte(7);
        break;
      case CategoriaGasto.otro:
        writer.writeByte(8);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoriaGastoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
