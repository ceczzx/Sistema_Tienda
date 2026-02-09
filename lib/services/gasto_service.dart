import '../models/gasto.dart';
import '../repositories/gasto_repository.dart';

/// Servicio de dominio para lógica de negocio relacionada con gastos
/// Implementa Single Responsibility Principle - solo lógica de gastos
class GastoService {
  final IGastoRepository _repository;

  // Dependency Injection - permite cambiar la implementación del repositorio
  GastoService(this._repository);

  /// Factory para obtener instancia con repositorio por defecto
  factory GastoService.defaultInstance() {
    return GastoService(GastoRepository());
  }

  // ==================== OPERACIONES CRUD ====================

  Future<List<Gasto>> obtenerTodos() => _repository.obtenerTodos();

  Future<Gasto?> obtenerPorId(String id) => _repository.obtenerPorId(id);

  Future<void> agregar(Gasto gasto) => _repository.agregar(gasto);

  Future<void> actualizar(Gasto gasto) => _repository.actualizar(gasto);

  Future<void> eliminar(String id) => _repository.eliminar(id);

  /// Marca un gasto como pagado
  Future<void> marcarComoPagado(String id) async {
    final gasto = await _repository.obtenerPorId(id);
    if (gasto != null) {
      final gastoPagado = gasto.copyWith(pagado: true);
      await _repository.actualizar(gastoPagado);
    }
  }

  // ==================== CONSULTAS Y FILTROS ====================

  /// Total de gastos pendientes de pago
  Future<double> obtenerTotalPendientes() async {
    final pendientes = await _repository.filtrarPorEstado(false);
    return pendientes.fold<double>(0.0, (sum, g) => sum + g.monto);
  }

  /// Gastos del negocio pendientes
  Future<double> obtenerGastosNegocioPendientes() async {
    final gastosPendientes = await _repository.filtrarPorEstado(false);
    return gastosPendientes
        .where((g) => _esGastoNegocio(g))
        .fold<double>(0.0, (sum, g) => sum + g.monto);
  }

  /// Gastos personales pendientes
  Future<double> obtenerGastosPersonalesPendientes() async {
    final gastosPendientes = await _repository.filtrarPorEstado(false);
    return gastosPendientes
        .where((g) => !_esGastoNegocio(g))
        .fold<double>(0.0, (sum, g) => sum + g.monto);
  }

  /// Total de gastos pagados en un rango de fechas
  Future<double> obtenerTotalPagados({DateTime? desde, DateTime? hasta}) async {
    final gastos = await _repository.filtrarPorFecha(
      desde: desde,
      hasta: hasta,
    );
    return gastos
        .where((g) => g.pagado)
        .fold<double>(0.0, (sum, g) => sum + g.monto);
  }

  /// Gastos vencidos sin pagar
  Future<List<Gasto>> obtenerGastosVencidos() async {
    final pendientes = await _repository.filtrarPorEstado(false);
    return pendientes.where((g) => g.estaVencido).toList();
  }

  /// Cantidad de gastos vencidos
  Future<int> contarGastosVencidos() async {
    final vencidos = await obtenerGastosVencidos();
    return vencidos.length;
  }

  /// Gastos por categoría
  Future<List<Gasto>> obtenerPorCategoria(CategoriaGasto categoria) {
    return _repository.filtrarPorCategoria(categoria);
  }

  /// Gastos próximos a vencer (en los próximos 3 días)
  Future<List<Gasto>> obtenerGastosProximosAVencer() async {
    final ahora = DateTime.now();
    final tresDiasDespues = ahora.add(const Duration(days: 3));

    final pendientes = await _repository.filtrarPorEstado(false);
    return pendientes.where((gasto) {
      if (gasto.fechaVencimiento == null) return false;
      return gasto.fechaVencimiento!.isAfter(ahora) &&
          gasto.fechaVencimiento!.isBefore(tresDiasDespues);
    }).toList();
  }

  // ==================== LÓGICA DE NEGOCIO ====================

  /// Verifica si un gasto es del negocio
  bool _esGastoNegocio(Gasto gasto) {
    // Negocio puede ser ingreso o egreso, servicios puede incluir alquiler
    return gasto.categoria == CategoriaGasto.negocio &&
        gasto.tipo == TipoMovimiento.egreso;
  }

  /// Calcula el total de gastos por categoría
  Future<Map<CategoriaGasto, double>> calcularTotalesPorCategoria() async {
    final totales = <CategoriaGasto, double>{};

    for (var categoria in CategoriaGasto.values) {
      final gastosCategoria = await _repository.filtrarPorCategoria(categoria);
      totales[categoria] = gastosCategoria.fold<double>(
        0.0,
        (sum, g) => sum + g.monto,
      );
    }

    return totales;
  }

  /// Obtiene estadísticas de gastos
  Future<EstadisticasGasto> obtenerEstadisticas() async {
    final todos = await _repository.obtenerTodos();
    final pendientes = await _repository.filtrarPorEstado(false);
    final pagados = await _repository.filtrarPorEstado(true);
    final vencidos = await obtenerGastosVencidos();

    return EstadisticasGasto(
      totalGastos: todos.fold<double>(0.0, (sum, g) => sum + g.monto),
      totalPendientes: pendientes.fold<double>(0.0, (sum, g) => sum + g.monto),
      totalPagados: pagados.fold<double>(0.0, (sum, g) => sum + g.monto),
      cantidadTotal: todos.length,
      cantidadPendientes: pendientes.length,
      cantidadPagados: pagados.length,
      cantidadVencidos: vencidos.length,
    );
  }
}

/// Clase para estadísticas de gastos
class EstadisticasGasto {
  final double totalGastos;
  final double totalPendientes;
  final double totalPagados;
  final int cantidadTotal;
  final int cantidadPendientes;
  final int cantidadPagados;
  final int cantidadVencidos;

  EstadisticasGasto({
    required this.totalGastos,
    required this.totalPendientes,
    required this.totalPagados,
    required this.cantidadTotal,
    required this.cantidadPendientes,
    required this.cantidadPagados,
    required this.cantidadVencidos,
  });
}
