import 'gasto_service.dart';
import 'proveedor_service.dart';

/// Servicio de fachada para operaciones financieras
/// Coordina las operaciones entre GastoService y ProveedorService
/// Implementa Facade Pattern para simplificar el acceso a múltiples servicios
class FinanzasService {
  final GastoService _gastoService;
  final ProveedorService _proveedorService;

  // Singleton pattern
  static final FinanzasService _instance = FinanzasService._internal(
    GastoService.defaultInstance(),
    ProveedorService.defaultInstance(),
  );

  factory FinanzasService() => _instance;

  FinanzasService._internal(this._gastoService, this._proveedorService);

  // Constructor para Dependency Injection (útil para testing)
  FinanzasService.custom({
    required GastoService gastoService,
    required ProveedorService proveedorService,
  }) : _gastoService = gastoService,
       _proveedorService = proveedorService;

  // ==================== DELEGACIÓN A SERVICIOS ====================

  // Acceso a gastos y proveedores para compatibilidad con código existente
  Future<List<dynamic>> obtenerGastos() => _gastoService.obtenerTodos();
  Future<List<dynamic>> obtenerProveedores() =>
      _proveedorService.obtenerTodos();

  // ==================== GASTOS ====================

  Future<double> getGastosPendientes() =>
      _gastoService.obtenerTotalPendientes();

  Future<double> getGastosNegocioPendientes() =>
      _gastoService.obtenerGastosNegocioPendientes();

  Future<double> getGastosPersonalesPendientes() =>
      _gastoService.obtenerGastosPersonalesPendientes();

  Future<double> getGastosPagados({DateTime? desde, DateTime? hasta}) =>
      _gastoService.obtenerTotalPagados(desde: desde, hasta: hasta);

  Future<int> getGastosVencidos() => _gastoService.contarGastosVencidos();

  // ==================== PROVEEDORES ====================

  Future<double> getProveedoresPendientes() =>
      _proveedorService.obtenerTotalPendientes();

  Future<double> getProveedoresPagados({DateTime? desde, DateTime? hasta}) =>
      _proveedorService.obtenerTotalPagados(desde: desde, hasta: hasta);

  Future<int> getProveedoresUrgentes() =>
      _proveedorService.contarProveedoresUrgentes();

  // ==================== CÁLCULOS FINANCIEROS ====================

  /// DISPONIBLE NEGOCIO = - Gastos Negocio Pendientes - Proveedores Pendientes
  /// (Sin ingresos por ahora, solo muestra deudas pendientes del negocio)
  Future<double> getDisponibleNegocio({
    DateTime? desde,
    DateTime? hasta,
  }) async {
    final gastosNegocioPendientes = await getGastosNegocioPendientes();
    final proveedoresPendientes = await getProveedoresPendientes();
    return -(gastosNegocioPendientes + proveedoresPendientes);
  }

  /// DISPONIBLE PERSONAL = - Gastos Personales Pendientes
  /// (Sin ingresos por ahora, solo muestra deudas pendientes personales)
  Future<double> getDisponiblePersonal({
    DateTime? desde,
    DateTime? hasta,
  }) async {
    final gastosPersonales = await getGastosPersonalesPendientes();
    return -gastosPersonales;
  }

  /// Total de deudas pendientes (gastos + proveedores)
  Future<double> getTotalDeudasPendientes() async {
    final gastosPendientes = await getGastosPendientes();
    final proveedoresPendientes = await getProveedoresPendientes();
    return gastosPendientes + proveedoresPendientes;
  }

  /// Total pagado en un periodo (gastos + proveedores)
  Future<double> getTotalPagado({DateTime? desde, DateTime? hasta}) async {
    final gastosPagados = await getGastosPagados(desde: desde, hasta: hasta);
    final proveedoresPagados = await getProveedoresPagados(
      desde: desde,
      hasta: hasta,
    );
    return gastosPagados + proveedoresPagados;
  }

  // ==================== UTILIDADES ====================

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
}
