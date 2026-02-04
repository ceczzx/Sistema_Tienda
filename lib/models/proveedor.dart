/// Modelo para representar las deudas con proveedores
class Proveedor {
  final String id;
  final String nombre;
  final double montoDeuda;
  final DateTime fechaCompra;
  final DateTime? fechaVencimiento;
  final String? telefono;
  final String? descripcionProducto;
  final bool pagado;
  final NivelUrgencia urgencia;

  Proveedor({
    required this.id,
    required this.nombre,
    required this.montoDeuda,
    required this.fechaCompra,
    this.fechaVencimiento,
    this.telefono,
    this.descripcionProducto,
    this.pagado = false,
    this.urgencia = NivelUrgencia.normal,
  });

  /// Calcula automáticamente la urgencia basada en la fecha de vencimiento
  NivelUrgencia get urgenciaCalculada {
    if (pagado) return NivelUrgencia.pagado;
    if (fechaVencimiento == null) return urgencia;

    final diasRestantes = fechaVencimiento!.difference(DateTime.now()).inDays;

    if (diasRestantes < 0) return NivelUrgencia.vencido;
    if (diasRestantes <= 2) return NivelUrgencia.urgente;
    if (diasRestantes <= 5) return NivelUrgencia.alta;
    if (diasRestantes <= 10) return NivelUrgencia.media;
    return NivelUrgencia.normal;
  }

  /// Verifica si la deuda está vencida
  bool get estaVencido {
    if (fechaVencimiento == null || pagado) return false;
    return DateTime.now().isAfter(fechaVencimiento!);
  }

  /// Días restantes para pagar (negativo si está vencido)
  int? get diasRestantes {
    if (fechaVencimiento == null) return null;
    return fechaVencimiento!.difference(DateTime.now()).inDays;
  }

  /// Crea una copia del proveedor con valores actualizados
  Proveedor copyWith({
    String? id,
    String? nombre,
    double? montoDeuda,
    DateTime? fechaCompra,
    DateTime? fechaVencimiento,
    String? telefono,
    String? descripcionProducto,
    bool? pagado,
    NivelUrgencia? urgencia,
  }) {
    return Proveedor(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      montoDeuda: montoDeuda ?? this.montoDeuda,
      fechaCompra: fechaCompra ?? this.fechaCompra,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      telefono: telefono ?? this.telefono,
      descripcionProducto: descripcionProducto ?? this.descripcionProducto,
      pagado: pagado ?? this.pagado,
      urgencia: urgencia ?? this.urgencia,
    );
  }

  /// Convierte el proveedor a un Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'montoDeuda': montoDeuda,
      'fechaCompra': fechaCompra.toIso8601String(),
      'fechaVencimiento': fechaVencimiento?.toIso8601String(),
      'telefono': telefono,
      'descripcionProducto': descripcionProducto,
      'pagado': pagado,
      'urgencia': urgencia.name,
    };
  }

  /// Crea un Proveedor desde un Map
  factory Proveedor.fromMap(Map<String, dynamic> map) {
    return Proveedor(
      id: map['id'] as String,
      nombre: map['nombre'] as String,
      montoDeuda: (map['montoDeuda'] as num).toDouble(),
      fechaCompra: DateTime.parse(map['fechaCompra'] as String),
      fechaVencimiento:
          map['fechaVencimiento'] != null
              ? DateTime.parse(map['fechaVencimiento'] as String)
              : null,
      telefono: map['telefono'] as String?,
      descripcionProducto: map['descripcionProducto'] as String?,
      pagado: map['pagado'] as bool? ?? false,
      urgencia: NivelUrgencia.values.firstWhere(
        (e) => e.name == map['urgencia'],
        orElse: () => NivelUrgencia.normal,
      ),
    );
  }
}

/// Niveles de urgencia para priorizar pagos
enum NivelUrgencia {
  vencido, // Ya pasó la fecha de vencimiento
  urgente, // 0-2 días restantes
  alta, // 3-5 días restantes
  media, // 6-10 días restantes
  normal, // Más de 10 días
  pagado, // Ya fue pagado
}
