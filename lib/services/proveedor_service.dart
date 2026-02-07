import '../models/proveedor.dart';
import '../repositories/proveedor_repository.dart';

/// Servicio de dominio para lógica de negocio relacionada con proveedores
/// Implementa Single Responsibility Principle - solo lógica de proveedores
class ProveedorService {
  final IProveedorRepository _repository;

  // Dependency Injection - permite cambiar la implementación del repositorio
  ProveedorService(this._repository);

  /// Factory para obtener instancia con repositorio por defecto
  factory ProveedorService.defaultInstance() {
    return ProveedorService(ProveedorRepository());
  }

  // ==================== OPERACIONES CRUD ====================

  Future<List<Proveedor>> obtenerTodos() => _repository.obtenerTodos();

  Future<Proveedor?> obtenerPorId(String id) => _repository.obtenerPorId(id);

  Future<void> agregar(Proveedor proveedor) => _repository.agregar(proveedor);

  Future<void> actualizar(Proveedor proveedor) =>
      _repository.actualizar(proveedor);

  Future<void> eliminar(String id) => _repository.eliminar(id);

  /// Marca una deuda de proveedor como pagada
  Future<void> marcarComoPagado(String id) async {
    final proveedor = await _repository.obtenerPorId(id);
    if (proveedor != null) {
      final proveedorPagado = proveedor.copyWith(pagado: true);
      await _repository.actualizar(proveedorPagado);
    }
  }

  // ==================== CONSULTAS Y FILTROS ====================

  /// Total de deudas pendientes con proveedores
  Future<double> obtenerTotalPendientes() async {
    final pendientes = await _repository.filtrarPorEstado(false);
    return pendientes.fold<double>(0.0, (sum, p) => sum + p.montoDeuda);
  }

  /// Total pagado a proveedores en un rango de fechas
  Future<double> obtenerTotalPagados({DateTime? desde, DateTime? hasta}) async {
    final proveedores = await _repository.filtrarPorFecha(
      desde: desde,
      hasta: hasta,
    );
    return proveedores
        .where((p) => p.pagado)
        .fold<double>(0.0, (sum, p) => sum + p.montoDeuda);
  }

  /// Proveedores urgentes (vencidos o por vencer pronto)
  Future<List<Proveedor>> obtenerProveedoresUrgentes() async {
    final pendientes = await _repository.filtrarPorEstado(false);
    return pendientes.where((p) {
      return p.urgenciaCalculada == NivelUrgencia.vencido ||
          p.urgenciaCalculada == NivelUrgencia.urgente;
    }).toList();
  }

  /// Cantidad de proveedores urgentes
  Future<int> contarProveedoresUrgentes() async {
    final urgentes = await obtenerProveedoresUrgentes();
    return urgentes.length;
  }

  /// Proveedores vencidos
  Future<List<Proveedor>> obtenerProveedoresVencidos() async {
    final pendientes = await _repository.filtrarPorEstado(false);
    return pendientes
        .where((p) => p.urgenciaCalculada == NivelUrgencia.vencido)
        .toList();
  }

  /// Proveedores por nivel de urgencia
  Future<List<Proveedor>> obtenerPorUrgencia(NivelUrgencia urgencia) {
    return _repository.filtrarPorUrgencia(urgencia);
  }

  /// Proveedores ordenados por urgencia (más urgente primero)
  Future<List<Proveedor>> obtenerOrdenadosPorUrgencia() async {
    final proveedores = await _repository.filtrarPorEstado(false);
    proveedores.sort((a, b) {
      // Orden: vencido > urgente > proximo > normal
      final urgenciaOrder = {
        NivelUrgencia.vencido: 0,
        NivelUrgencia.urgente: 1,
        NivelUrgencia.proximo: 2,
        NivelUrgencia.normal: 3,
      };

      final orderA = urgenciaOrder[a.urgenciaCalculada] ?? 999;
      final orderB = urgenciaOrder[b.urgenciaCalculada] ?? 999;

      return orderA.compareTo(orderB);
    });

    return proveedores;
  }

  // ==================== LÓGICA DE NEGOCIO ====================

  /// Obtiene estadísticas de proveedores
  Future<EstadisticasProveedor> obtenerEstadisticas() async {
    final todos = await _repository.obtenerTodos();
    final pendientes = await _repository.filtrarPorEstado(false);
    final pagados = await _repository.filtrarPorEstado(true);
    final urgentes = await obtenerProveedoresUrgentes();
    final vencidos = await obtenerProveedoresVencidos();

    return EstadisticasProveedor(
      totalDeudas: todos.fold<double>(0.0, (sum, p) => sum + p.montoDeuda),
      totalPendiente: pendientes.fold<double>(
        0.0,
        (sum, p) => sum + p.montoDeuda,
      ),
      totalPagado: pagados.fold<double>(0.0, (sum, p) => sum + p.montoDeuda),
      cantidadTotal: todos.length,
      cantidadPendientes: pendientes.length,
      cantidadPagados: pagados.length,
      cantidadUrgentes: urgentes.length,
      cantidadVencidos: vencidos.length,
    );
  }

  /// Calcula el total de deudas por nivel de urgencia
  Future<Map<NivelUrgencia, double>> calcularTotalesPorUrgencia() async {
    final totales = <NivelUrgencia, double>{};

    for (var urgencia in NivelUrgencia.values) {
      final proveedoresUrgencia = await _repository.filtrarPorUrgencia(
        urgencia,
      );
      totales[urgencia] = proveedoresUrgencia
          .where((p) => !p.pagado)
          .fold<double>(0.0, (sum, p) => sum + p.montoDeuda);
    }

    return totales;
  }
}

/// Clase para estadísticas de proveedores
class EstadisticasProveedor {
  final double totalDeudas;
  final double totalPendiente;
  final double totalPagado;
  final int cantidadTotal;
  final int cantidadPendientes;
  final int cantidadPagados;
  final int cantidadUrgentes;
  final int cantidadVencidos;

  EstadisticasProveedor({
    required this.totalDeudas,
    required this.totalPendiente,
    required this.totalPagado,
    required this.cantidadTotal,
    required this.cantidadPendientes,
    required this.cantidadPagados,
    required this.cantidadUrgentes,
    required this.cantidadVencidos,
  });
}
