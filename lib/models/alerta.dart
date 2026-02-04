/// Modelo para representar alertas y recordatorios
class Alerta {
  final String id;
  final String titulo;
  final String? descripcion;
  final DateTime fechaCreacion;
  final DateTime? fechaRecordatorio;
  final TipoAlerta tipo;
  final NivelPrioridad prioridad;
  final bool leida;
  final String? relacionadoId; // ID del gasto o proveedor relacionado

  Alerta({
    required this.id,
    required this.titulo,
    this.descripcion,
    required this.fechaCreacion,
    this.fechaRecordatorio,
    required this.tipo,
    this.prioridad = NivelPrioridad.normal,
    this.leida = false,
    this.relacionadoId,
  });

  /// Verifica si la alerta está activa (no leída y vigente)
  bool get estaActiva {
    if (leida) return false;
    if (fechaRecordatorio == null) return true;
    return DateTime.now().isAfter(fechaRecordatorio!);
  }

  /// Crea una copia de la alerta con valores actualizados
  Alerta copyWith({
    String? id,
    String? titulo,
    String? descripcion,
    DateTime? fechaCreacion,
    DateTime? fechaRecordatorio,
    TipoAlerta? tipo,
    NivelPrioridad? prioridad,
    bool? leida,
    String? relacionadoId,
  }) {
    return Alerta(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaRecordatorio: fechaRecordatorio ?? this.fechaRecordatorio,
      tipo: tipo ?? this.tipo,
      prioridad: prioridad ?? this.prioridad,
      leida: leida ?? this.leida,
      relacionadoId: relacionadoId ?? this.relacionadoId,
    );
  }

  /// Convierte la alerta a un Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaRecordatorio': fechaRecordatorio?.toIso8601String(),
      'tipo': tipo.name,
      'prioridad': prioridad.name,
      'leida': leida,
      'relacionadoId': relacionadoId,
    };
  }

  /// Crea una Alerta desde un Map
  factory Alerta.fromMap(Map<String, dynamic> map) {
    return Alerta(
      id: map['id'] as String,
      titulo: map['titulo'] as String,
      descripcion: map['descripcion'] as String?,
      fechaCreacion: DateTime.parse(map['fechaCreacion'] as String),
      fechaRecordatorio:
          map['fechaRecordatorio'] != null
              ? DateTime.parse(map['fechaRecordatorio'] as String)
              : null,
      tipo: TipoAlerta.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoAlerta.general,
      ),
      prioridad: NivelPrioridad.values.firstWhere(
        (e) => e.name == map['prioridad'],
        orElse: () => NivelPrioridad.normal,
      ),
      leida: map['leida'] as bool? ?? false,
      relacionadoId: map['relacionadoId'] as String?,
    );
  }
}

/// Tipos de alertas
enum TipoAlerta {
  pagoProveedor, // Alerta de pago a proveedor
  pagoServicio, // Alerta de pago de servicio (luz, agua, etc.)
  pagoVencido, // Alerta de pago vencido
  recordatorio, // Recordatorio general
  metaDiaria, // Alerta de meta diaria no alcanzada
  general, // Alerta general
}

/// Niveles de prioridad para las alertas
enum NivelPrioridad {
  critica, // Requiere atención inmediata
  alta, // Importante
  normal, // Prioridad estándar
  baja, // Puede esperar
}
