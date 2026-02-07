import 'package:flutter/material.dart';
import '../models/gasto.dart';
import '../services/gasto_service.dart';

/// Controlador para la página de gastos
/// Implementa Single Responsibility - solo maneja lógica de gestión de gastos
class GastosController extends ChangeNotifier {
  final GastoService _gastoService;

  GastosController(this._gastoService);

  /// Factory para obtener instancia con servicio por defecto
  factory GastosController.defaultInstance() {
    return GastosController(GastoService.defaultInstance());
  }

  // Estado de filtros
  CategoriaGasto? _categoriaFiltro;
  bool? _estadoFiltro; // null = todos, true = pagados, false = pendientes
  DateTime? _fechaDesde;
  DateTime? _fechaHasta;

  // Getters
  CategoriaGasto? get categoriaFiltro => _categoriaFiltro;
  bool? get estadoFiltro => _estadoFiltro;
  DateTime? get fechaDesde => _fechaDesde;
  DateTime? get fechaHasta => _fechaHasta;

  // ==================== OPERACIONES ====================

  /// Obtiene todos los gastos aplicando filtros
  Future<List<Gasto>> obtenerGastos() async {
    var gastos = await _gastoService.obtenerTodos();

    // Aplicar filtros
    if (_categoriaFiltro != null) {
      gastos = gastos.where((g) => g.categoria == _categoriaFiltro).toList();
    }

    if (_estadoFiltro != null) {
      gastos = gastos.where((g) => g.pagado == _estadoFiltro).toList();
    }

    // Ordenar por fecha (más reciente primero)
    gastos.sort((a, b) => b.fecha.compareTo(a.fecha));

    return gastos;
  }

  /// Marca un gasto como pagado
  Future<void> marcarComoPagado(String id) async {
    await _gastoService.marcarComoPagado(id);
    notifyListeners();
  }

  /// Elimina un gasto
  Future<void> eliminarGasto(String id) async {
    await _gastoService.eliminar(id);
    notifyListeners();
  }

  /// Obtiene estadísticas de gastos
  Future<EstadisticasGasto> obtenerEstadisticas() {
    return _gastoService.obtenerEstadisticas();
  }

  /// Obtiene gastos vencidos
  Future<List<Gasto>> obtenerGastosVencidos() {
    return _gastoService.obtenerGastosVencidos();
  }

  /// Obtiene gastos próximos a vencer
  Future<List<Gasto>> obtenerGastosProximosAVencer() {
    return _gastoService.obtenerGastosProximosAVencer();
  }

  // ==================== FILTROS ====================

  void setFiltroCategoria(CategoriaGasto? categoria) {
    _categoriaFiltro = categoria;
    notifyListeners();
  }

  void setFiltroEstado(bool? estado) {
    _estadoFiltro = estado;
    notifyListeners();
  }

  void setFiltroFechas(DateTime? desde, DateTime? hasta) {
    _fechaDesde = desde;
    _fechaHasta = hasta;
    notifyListeners();
  }

  void limpiarFiltros() {
    _categoriaFiltro = null;
    _estadoFiltro = null;
    _fechaDesde = null;
    _fechaHasta = null;
    notifyListeners();
  }

  bool get tieneFiltrosActivos {
    return _categoriaFiltro != null ||
        _estadoFiltro != null ||
        _fechaDesde != null ||
        _fechaHasta != null;
  }
}
