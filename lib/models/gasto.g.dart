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
      tipo: fields[7] as TipoMovimiento,
      pagado: fields[5] as bool,
      fechaVencimiento: fields[6] as DateTime?,
      presupuesto: fields[8] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, Gasto obj) {
    writer
      ..writeByte(9)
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
      ..write(obj.fechaVencimiento)
      ..writeByte(7)
      ..write(obj.tipo)
      ..writeByte(8)
      ..write(obj.presupuesto);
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

class TipoMovimientoAdapter extends TypeAdapter<TipoMovimiento> {
  @override
  final int typeId = 1;

  @override
  TipoMovimiento read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TipoMovimiento.ingreso;
      case 1:
        return TipoMovimiento.egreso;
      default:
        return TipoMovimiento.ingreso;
    }
  }

  @override
  void write(BinaryWriter writer, TipoMovimiento obj) {
    switch (obj) {
      case TipoMovimiento.ingreso:
        writer.writeByte(0);
        break;
      case TipoMovimiento.egreso:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TipoMovimientoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CategoriaGastoAdapter extends TypeAdapter<CategoriaGasto> {
  @override
  final int typeId = 2;

  @override
  CategoriaGasto read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CategoriaGasto.sueldo;
      case 1:
        return CategoriaGasto.negocio;
      case 2:
        return CategoriaGasto.otrosIngresos;
      case 3:
        return CategoriaGasto.gastos;
      case 4:
        return CategoriaGasto.inversion;
      case 5:
        return CategoriaGasto.deudas;
      case 6:
        return CategoriaGasto.servicios;
      case 7:
        return CategoriaGasto.ahorros;
      default:
        return CategoriaGasto.sueldo;
    }
  }

  @override
  void write(BinaryWriter writer, CategoriaGasto obj) {
    switch (obj) {
      case CategoriaGasto.sueldo:
        writer.writeByte(0);
        break;
      case CategoriaGasto.negocio:
        writer.writeByte(1);
        break;
      case CategoriaGasto.otrosIngresos:
        writer.writeByte(2);
        break;
      case CategoriaGasto.gastos:
        writer.writeByte(3);
        break;
      case CategoriaGasto.inversion:
        writer.writeByte(4);
        break;
      case CategoriaGasto.deudas:
        writer.writeByte(5);
        break;
      case CategoriaGasto.servicios:
        writer.writeByte(6);
        break;
      case CategoriaGasto.ahorros:
        writer.writeByte(7);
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
