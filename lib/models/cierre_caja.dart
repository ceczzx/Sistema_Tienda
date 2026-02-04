/// Modelo para representar el cierre de caja diario
class CierreCaja {
  final String id;
  final DateTime fecha;

  // Entradas de datos
  final double efectivoTotal;
  final double montoYape;
  final double montoTransferencia;
  final double gastosNegocio; // Gastos urgentes del negocio
  final double retiroDuenio; // Dinero retirado por el dueño (sueldo + extras)

  CierreCaja({
    required this.id,
    required this.fecha,
    required this.efectivoTotal,
    required this.montoYape,
    required this.montoTransferencia,
    required this.gastosNegocio,
    required this.retiroDuenio,
  });

  // ==================== CÁLCULOS ====================

  /// Suma de todos los ingresos del día
  double get ingresoBrutoTotal =>
      efectivoTotal + montoYape + montoTransferencia;

  /// 70% del ingreso bruto: dinero para reinversión del negocio
  double get capitalReinversion => ingresoBrutoTotal * 0.70;

  /// 30% del ingreso bruto: ganancia destinada al dueño
  double get utilidadGenerada => ingresoBrutoTotal * 0.30;

  /// Cuánto dinero queda de la ganancia después del retiro
  /// Si es negativo, el dueño está sacando más de lo que ganó
  double get balancePersonal => utilidadGenerada - retiroDuenio;

  /// Total que debe quedar en el negocio (capital reinversión)
  /// Los gastos operativos se pagan con la ganancia del 30%
  double get dineroParaNegocio => capitalReinversion;

  /// Indica si el dueño se excedió en el retiro
  bool get excesoRetiro => balancePersonal < 0;

  /// Porcentaje real que representa el retiro sobre la utilidad
  double get porcentajeRetiro {
    if (utilidadGenerada == 0) return 0;
    return (retiroDuenio / utilidadGenerada) * 100;
  }

  // ==================== MÉTODOS ÚTILES ====================

  /// Crea una copia del cierre con valores actualizados
  CierreCaja copyWith({
    String? id,
    DateTime? fecha,
    double? efectivoTotal,
    double? montoYape,
    double? montoTransferencia,
    double? gastosNegocio,
    double? retiroDuenio,
  }) {
    return CierreCaja(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      efectivoTotal: efectivoTotal ?? this.efectivoTotal,
      montoYape: montoYape ?? this.montoYape,
      montoTransferencia: montoTransferencia ?? this.montoTransferencia,
      gastosNegocio: gastosNegocio ?? this.gastosNegocio,
      retiroDuenio: retiroDuenio ?? this.retiroDuenio,
    );
  }

  /// Convierte el cierre a un Map (útil para guardar en base de datos)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fecha': fecha.toIso8601String(),
      'efectivoTotal': efectivoTotal,
      'montoYape': montoYape,
      'montoTransferencia': montoTransferencia,
      'gastosNegocio': gastosNegocio,
      'retiroDuenio': retiroDuenio,
      // También guardamos los resultados calculados para historial
      'ingresoBrutoTotal': ingresoBrutoTotal,
      'capitalReinversion': capitalReinversion,
      'utilidadGenerada': utilidadGenerada,
      'balancePersonal': balancePersonal,
    };
  }

  /// Crea un CierreCaja desde un Map
  factory CierreCaja.fromMap(Map<String, dynamic> map) {
    return CierreCaja(
      id: map['id'] as String,
      fecha: DateTime.parse(map['fecha'] as String),
      efectivoTotal: (map['efectivoTotal'] as num).toDouble(),
      montoYape: (map['montoYape'] as num).toDouble(),
      montoTransferencia: (map['montoTransferencia'] as num).toDouble(),
      gastosNegocio: (map['gastosNegocio'] as num).toDouble(),
      retiroDuenio: (map['retiroDuenio'] as num).toDouble(),
    );
  }

  @override
  String toString() {
    return 'CierreCaja(fecha: $fecha, ingresoTotal: S/$ingresoBrutoTotal, '
        'capitalReinversion: S/$capitalReinversion, utilidad: S/$utilidadGenerada)';
  }
}
