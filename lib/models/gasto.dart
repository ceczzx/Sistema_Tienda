import 'package:hive/hive.dart';

part 'gasto.g.dart';

/// Modelo para representar movimientos financieros (ingresos y egresos)
@HiveType(typeId: 0)
class Gasto extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double monto;

  @HiveField(2)
  final DateTime fecha;

  @HiveField(3)
  final String descripcion;

  @HiveField(4)
  final CategoriaGasto categoria;

  @HiveField(5)
  final bool pagado;

  @HiveField(6)
  final DateTime? fechaVencimiento;

  @HiveField(7)
  final TipoMovimiento tipo;

  @HiveField(8)
  final double? presupuesto;

  Gasto({
    required this.id,
    required this.monto,
    required this.fecha,
    required this.descripcion,
    required this.categoria,
    required this.tipo,
    this.pagado = false,
    this.fechaVencimiento,
    this.presupuesto,
  });

  /// Verifica si el gasto está vencido
  bool get estaVencido {
    if (fechaVencimiento == null || pagado) return false;
    return DateTime.now().isAfter(fechaVencimiento!);
  }

  /// Verifica si el gasto está por vencer (dentro de 3 días)
  bool get porVencer {
    if (fechaVencimiento == null || pagado) return false;
    final diferencia = fechaVencimiento!.difference(DateTime.now()).inDays;
    return diferencia >= 0 && diferencia <= 3;
  }

  /// Crea una copia del gasto con valores actualizados
  Gasto copyWith({
    String? id,
    double? monto,
    DateTime? fecha,
    String? descripcion,
    CategoriaGasto? categoria,
    TipoMovimiento? tipo,
    bool? pagado,
    DateTime? fechaVencimiento,
    double? presupuesto,
  }) {
    return Gasto(
      id: id ?? this.id,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      descripcion: descripcion ?? this.descripcion,
      categoria: categoria ?? this.categoria,
      tipo: tipo ?? this.tipo,
      pagado: pagado ?? this.pagado,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      presupuesto: presupuesto ?? this.presupuesto,
    );
  }

  /// Convierte el gasto a un Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'monto': monto,
      'fecha': fecha.toIso8601String(),
      'descripcion': descripcion,
      'categoria': categoria.name,
      'tipo': tipo.name,
      'pagado': pagado,
      'fechaVencimiento': fechaVencimiento?.toIso8601String(),
      'presupuesto': presupuesto,
    };
  }

  /// Crea un Gasto desde un Map
  factory Gasto.fromMap(Map<String, dynamic> map) {
    return Gasto(
      id: map['id'] as String,
      monto: (map['monto'] as num).toDouble(),
      fecha: DateTime.parse(map['fecha'] as String),
      descripcion: map['descripcion'] as String,
      categoria: CategoriaGasto.values.firstWhere(
        (e) => e.name == map['categoria'],
        orElse: () => CategoriaGasto.gastos,
      ),
      tipo: TipoMovimiento.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoMovimiento.egreso,
      ),
      pagado: map['pagado'] as bool? ?? false,
      fechaVencimiento:
          map['fechaVencimiento'] != null
              ? DateTime.parse(map['fechaVencimiento'] as String)
              : null,
      presupuesto: map['presupuesto'] != null
          ? (map['presupuesto'] as num).toDouble()
          : null,
    );
  }
}

/// Tipo de movimiento financiero
@HiveType(typeId: 1)
enum TipoMovimiento {
  @HiveField(0)
  ingreso, // Dinero que entra

  @HiveField(1)
  egreso, // Dinero que sale
}

/// Categorías de movimientos financieros
@HiveType(typeId: 2)
enum CategoriaGasto {
  // Categorías para INGRESOS
  @HiveField(0)
  sueldo, // Sueldo mensual

  @HiveField(1)
  negocio, // Ingresos del negocio

  @HiveField(2)
  otrosIngresos, // Otros ingresos

  // Categorías para EGRESOS
  @HiveField(3)
  gastos, // Gastos generales

  @HiveField(4)
  inversion, // Inversiones

  @HiveField(5)
  deudas, // Pago de deudas

  @HiveField(6)
  servicios, // Servicios (agua, luz, internet, etc.)

  @HiveField(7)
  ahorros, // Ahorros
}
