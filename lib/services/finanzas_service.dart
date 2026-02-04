import '../models/ingreso.dart';
import '../models/gasto.dart';
import '../models/proveedor.dart';
import '../models/cierre_caja.dart';

/// Servicio para gestionar todos los datos financieros de la app
class FinanzasService {
  // Listas de datos (después se conectará a base de datos)
  final List<Ingreso> ingresos = [];
  final List<Gasto> gastos = [];
  final List<Proveedor> proveedores = [];
  final List<CierreCaja> cierresCaja = [];

  // Singleton pattern
  static final FinanzasService _instance = FinanzasService._internal();
  factory FinanzasService() => _instance;
  FinanzasService._internal();

  // ==================== INGRESOS ====================

  /// Total de ingresos en un rango de fechas
  double getIngresosTotales({DateTime? desde, DateTime? hasta}) {
    return _filtrarPorFecha(
      ingresos,
      desde,
      hasta,
    ).fold(0.0, (sum, i) => sum + i.monto);
  }

  /// Ingresos del día actual
  double getIngresosHoy() {
    final hoy = inicioDia(DateTime.now());
    return getIngresosTotales(desde: hoy);
  }

  /// Ingresos destinados al negocio
  double getIngresosNegocio({DateTime? desde, DateTime? hasta}) {
    return _filtrarPorFecha(ingresos, desde, hasta)
        .where((i) => i.destino == DestinoIngreso.negocio)
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  /// Ingresos para uso personal
  double getIngresosPersonal({DateTime? desde, DateTime? hasta}) {
    return _filtrarPorFecha(ingresos, desde, hasta)
        .where((i) => i.destino == DestinoIngreso.personal)
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  // ==================== GASTOS ====================

  /// Total de gastos pendientes de pago
  double getGastosPendientes() {
    return gastos.where((g) => !g.pagado).fold(0.0, (sum, g) => sum + g.monto);
  }

  /// Gastos del negocio pendientes
  double getGastosNegocioPendientes() {
    return gastos
        .where((g) => !g.pagado && _esGastoNegocio(g))
        .fold(0.0, (sum, g) => sum + g.monto);
  }

  /// Gastos personales pendientes
  double getGastosPersonalesPendientes() {
    return gastos
        .where((g) => !g.pagado && !_esGastoNegocio(g))
        .fold(0.0, (sum, g) => sum + g.monto);
  }

  /// Total de gastos pagados en un rango de fechas
  double getGastosPagados({DateTime? desde, DateTime? hasta}) {
    return _filtrarPorFecha(
      gastos,
      desde,
      hasta,
    ).where((g) => g.pagado).fold(0.0, (sum, g) => sum + g.monto);
  }

  /// Gastos vencidos sin pagar
  int getGastosVencidos() {
    return gastos.where((g) => g.estaVencido && !g.pagado).length;
  }

  /// Verifica si un gasto es del negocio
  bool _esGastoNegocio(Gasto gasto) {
    return gasto.categoria == CategoriaGasto.negocio ||
        gasto.categoria == CategoriaGasto.alquiler;
  }

  // ==================== PROVEEDORES ====================

  /// Total de deudas pendientes con proveedores (Reposición de mercadería)
  double getProveedoresPendientes() {
    return proveedores
        .where((p) => !p.pagado)
        .fold(0.0, (sum, p) => sum + p.montoDeuda);
  }

  /// Total pagado a proveedores en un rango de fechas
  double getProveedoresPagados({DateTime? desde, DateTime? hasta}) {
    return _filtrarPorFecha(
      proveedores,
      desde,
      hasta,
    ).where((p) => p.pagado).fold(0.0, (sum, p) => sum + p.montoDeuda);
  }

  /// Proveedores urgentes (vencidos o por vencer en 2 días)
  int getProveedoresUrgentes() {
    return proveedores
        .where(
          (p) =>
              !p.pagado &&
              (p.urgenciaCalculada == NivelUrgencia.vencido ||
                  p.urgenciaCalculada == NivelUrgencia.urgente),
        )
        .length;
  }

  // ==================== CÁLCULOS FINANCIEROS ====================

  /// GANANCIA NETA = Ingresos - Gastos Pagados - Proveedores Pagados
  /// (Lo que realmente ganaste después de pagar todo)
  double getGananciaNeta({DateTime? desde, DateTime? hasta}) {
    final ingresos = getIngresosTotales(desde: desde, hasta: hasta);
    final gastos = getGastosPagados(desde: desde, hasta: hasta);
    final proveedores = getProveedoresPagados(desde: desde, hasta: hasta);
    return ingresos - gastos - proveedores;
  }

  /// GANANCIA NETA DEL DÍA
  double getGananciaNetaHoy() {
    final hoy = inicioDia(DateTime.now());
    return getGananciaNeta(desde: hoy);
  }

  /// DISPONIBLE REAL = Ingresos Negocio - Gastos Negocio Pendientes - Proveedores Pendientes
  /// (Dinero disponible para el negocio después de separar lo personal)
  double getDisponibleNegocio({DateTime? desde, DateTime? hasta}) {
    final ingresosNegocio = getIngresosNegocio(desde: desde, hasta: hasta);
    final gastosNegocioPendientes = getGastosNegocioPendientes();
    final proveedoresPendientes = getProveedoresPendientes();
    return ingresosNegocio - gastosNegocioPendientes - proveedoresPendientes;
  }

  /// DISPONIBLE PERSONAL = Ingresos Personal - Gastos Personales Pendientes
  double getDisponiblePersonal({DateTime? desde, DateTime? hasta}) {
    final ingresosPersonal = getIngresosPersonal(desde: desde, hasta: hasta);
    final gastosPersonales = getGastosPersonalesPendientes();
    return ingresosPersonal - gastosPersonales;
  }

  // ==================== UTILIDADES ====================

  /// Filtra una lista por rango de fechas
  List<T> _filtrarPorFecha<T>(List<T> lista, DateTime? desde, DateTime? hasta) {
    return lista.where((item) {
      DateTime fecha;
      if (item is Ingreso) {
        fecha = item.fecha;
      } else if (item is Gasto) {
        fecha = item.fecha;
      } else if (item is Proveedor) {
        fecha = item.fechaCompra;
      } else if (item is CierreCaja) {
        fecha = item.fecha;
      } else {
        return true;
      }

      final cumpleDesde =
          desde == null ||
          fecha.isAfter(desde) ||
          fecha.isAtSameMomentAs(desde);
      final cumpleHasta =
          hasta == null ||
          fecha.isBefore(hasta) ||
          fecha.isAtSameMomentAs(hasta);
      return cumpleDesde && cumpleHasta;
    }).toList();
  }

  /// Obtiene el inicio del día (00:00:00)
  DateTime inicioDia(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day);
  }

  /// Obtiene el inicio del mes actual
  DateTime inicioMesActual() {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, 1);
  }

  /// Obtiene el inicio de la semana actual
  DateTime inicioSemanaActual() {
    final ahora = DateTime.now();
    return ahora.subtract(const Duration(days: 7));
  }

  // ==================== CIERRE DE CAJA ====================

  /// Agregar un nuevo cierre de caja
  void agregarCierreCaja(CierreCaja cierre) {
    cierresCaja.add(cierre);
  }

  /// Obtener todos los cierres de caja ordenados por fecha (más reciente primero)
  List<CierreCaja> getCierresCaja() {
    final cierres = List<CierreCaja>.from(cierresCaja);
    cierres.sort((a, b) => b.fecha.compareTo(a.fecha));
    return cierres;
  }

  /// Obtener el último cierre de caja registrado
  CierreCaja? getUltimoCierre() {
    if (cierresCaja.isEmpty) return null;
    final cierres = getCierresCaja();
    return cierres.first;
  }

  /// Obtener cierres de caja en un rango de fechas
  List<CierreCaja> getCierresPorFecha({DateTime? desde, DateTime? hasta}) {
    return _filtrarPorFecha(cierresCaja, desde, hasta);
  }

  /// Verificar si ya existe un cierre para hoy
  bool existeCierreHoy() {
    final hoy = inicioDia(DateTime.now());
    return cierresCaja.any((c) => inicioDia(c.fecha).isAtSameMomentAs(hoy));
  }
}
