/// Modelo para representar los gastos (personales o del negocio)
class Gasto {
  final String id;
  final double monto;
  final DateTime fecha;
  final String descripcion;
  final CategoriaGasto categoria;
  final bool pagado;
  final DateTime? fechaVencimiento;

  Gasto({
    required this.id,
    required this.monto,
    required this.fecha,
    required this.descripcion,
    required this.categoria,
    this.pagado = false,
    this.fechaVencimiento,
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
    bool? pagado,
    DateTime? fechaVencimiento,
  }) {
    return Gasto(
      id: id ?? this.id,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      descripcion: descripcion ?? this.descripcion,
      categoria: categoria ?? this.categoria,
      pagado: pagado ?? this.pagado,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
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
      'pagado': pagado,
      'fechaVencimiento': fechaVencimiento?.toIso8601String(),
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
        orElse: () => CategoriaGasto.otro,
      ),
      pagado: map['pagado'] as bool? ?? false,
      fechaVencimiento:
          map['fechaVencimiento'] != null
              ? DateTime.parse(map['fechaVencimiento'] as String)
              : null,
    );
  }
}

/// Categorías de gastos
enum CategoriaGasto {
  agua, // Servicio de agua
  luz, // Servicio de luz
  internet, // Servicio de internet
  telefono, // Servicio de teléfono
  alquiler, // Alquiler de casa/local
  banco, // Pagos de banco/préstamos
  personal, // Gastos personales
  negocio, // Gastos del negocio
  otro, // Otros gastos
}
