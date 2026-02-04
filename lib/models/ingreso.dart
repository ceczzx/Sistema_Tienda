/// Modelo para representar los ingresos/ganancias del día
class Ingreso {
  final String id;
  final double monto;
  final DateTime fecha;
  final String? descripcion;
  final TipoIngreso tipo;
  final DestinoIngreso destino;

  Ingreso({
    required this.id,
    required this.monto,
    required this.fecha,
    this.descripcion,
    this.tipo = TipoIngreso.ventaDiaria,
    this.destino = DestinoIngreso.negocio,
  });

  /// Crea una copia del ingreso con valores actualizados
  Ingreso copyWith({
    String? id,
    double? monto,
    DateTime? fecha,
    String? descripcion,
    TipoIngreso? tipo,
    DestinoIngreso? destino,
  }) {
    return Ingreso(
      id: id ?? this.id,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      descripcion: descripcion ?? this.descripcion,
      tipo: tipo ?? this.tipo,
      destino: destino ?? this.destino,
    );
  }

  /// Convierte el ingreso a un Map (útil para guardar en base de datos)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'monto': monto,
      'fecha': fecha.toIso8601String(),
      'descripcion': descripcion,
      'tipo': tipo.name,
      'destino': destino.name,
    };
  }

  /// Crea un Ingreso desde un Map
  factory Ingreso.fromMap(Map<String, dynamic> map) {
    return Ingreso(
      id: map['id'] as String,
      monto: (map['monto'] as num).toDouble(),
      fecha: DateTime.parse(map['fecha'] as String),
      descripcion: map['descripcion'] as String?,
      tipo: TipoIngreso.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoIngreso.ventaDiaria,
      ),
      destino: DestinoIngreso.values.firstWhere(
        (e) => e.name == map['destino'],
        orElse: () => DestinoIngreso.negocio,
      ),
    );
  }
}

/// Tipos de ingreso para categorizar
enum TipoIngreso {
  ventaDiaria, // Venta normal del día
  ventaEspecial, // Venta grande o especial
  otro, // Otros ingresos
}

/// Destino del ingreso
enum DestinoIngreso {
  negocio, // Para reinvertir en el negocio
  personal, // Para uso personal
}
