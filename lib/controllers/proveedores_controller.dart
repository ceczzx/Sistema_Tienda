import 'package:flutter/material.dart';
import '../models/proveedor.dart';
import '../services/proveedor_service.dart';

/// Controlador para la página de proveedores
/// Implementa Single Responsibility - solo maneja lógica de gestión de proveedores
class ProveedoresController extends ChangeNotifier {
  final ProveedorService _proveedorService;

  ProveedoresController(this._proveedorService);

  /// Factory para obtener instancia con servicio por defecto
  factory ProveedoresController.defaultInstance() {
    return ProveedoresController(ProveedorService.defaultInstance());
  }

  // Estado de filtros
  NivelUrgencia? _urgenciaFiltro;
  bool? _estadoFiltro; // null = todos, true = pagados, false = pendientes
  DateTime? _fechaDesde;
  DateTime? _fechaHasta;
  String _ordenamiento = 'urgencia'; // 'urgencia', 'fecha', 'monto'

  // Getters
  NivelUrgencia? get urgenciaFiltro => _urgenciaFiltro;
  bool? get estadoFiltro => _estadoFiltro;
  DateTime? get fechaDesde => _fechaDesde;
  DateTime? get fechaHasta => _fechaHasta;
  String get ordenamiento => _ordenamiento;

  // ==================== OPERACIONES ====================

  /// Obtiene todos los proveedores aplicando filtros y ordenamiento
  Future<List<Proveedor>> obtenerProveedores() async {
    var proveedores = await _proveedorService.obtenerTodos();

    // Aplicar filtros
    if (_urgenciaFiltro != null) {
      proveedores =
          proveedores
              .where((p) => p.urgenciaCalculada == _urgenciaFiltro)
              .toList();
    }

    if (_estadoFiltro != null) {
      proveedores =
          proveedores.where((p) => p.pagado == _estadoFiltro).toList();
    }

    // Aplicar ordenamiento
    switch (_ordenamiento) {
      case 'urgencia':
        proveedores = _ordenarPorUrgencia(proveedores);
        break;
      case 'fecha':
        proveedores.sort((a, b) => b.fechaCompra.compareTo(a.fechaCompra));
        break;
      case 'monto':
        proveedores.sort((a, b) => b.montoDeuda.compareTo(a.montoDeuda));
        break;
    }

    return proveedores;
  }

  /// Marca un proveedor como pagado
  Future<void> marcarComoPagado(String id) async {
    await _proveedorService.marcarComoPagado(id);
    notifyListeners();
  }

  /// Elimina un proveedor
  Future<void> eliminarProveedor(String id) async {
    await _proveedorService.eliminar(id);
    notifyListeners();
  }

  /// Obtiene estadísticas de proveedores
  Future<EstadisticasProveedor> obtenerEstadisticas() {
    return _proveedorService.obtenerEstadisticas();
  }

  /// Obtiene proveedores urgentes
  Future<List<Proveedor>> obtenerProveedoresUrgentes() {
    return _proveedorService.obtenerProveedoresUrgentes();
  }

  /// Obtiene proveedores vencidos
  Future<List<Proveedor>> obtenerProveedoresVencidos() {
    return _proveedorService.obtenerProveedoresVencidos();
  }

  // ==================== FILTROS Y ORDENAMIENTO ====================

  void setFiltroUrgencia(NivelUrgencia? urgencia) {
    _urgenciaFiltro = urgencia;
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

  void setOrdenamiento(String ordenamiento) {
    _ordenamiento = ordenamiento;
    notifyListeners();
  }

  void limpiarFiltros() {
    _urgenciaFiltro = null;
    _estadoFiltro = null;
    _fechaDesde = null;
    _fechaHasta = null;
    notifyListeners();
  }

  bool get tieneFiltrosActivos {
    return _urgenciaFiltro != null ||
        _estadoFiltro != null ||
        _fechaDesde != null ||
        _fechaHasta != null;
  }

  // ==================== UTILIDADES PRIVADAS ====================

  List<Proveedor> _ordenarPorUrgencia(List<Proveedor> proveedores) {
    final urgenciaOrder = {
      NivelUrgencia.vencido: 0,
      NivelUrgencia.urgente: 1,
      NivelUrgencia.proximo: 2,
      NivelUrgencia.normal: 3,
    };

    proveedores.sort((a, b) {
      final orderA = urgenciaOrder[a.urgenciaCalculada] ?? 999;
      final orderB = urgenciaOrder[b.urgenciaCalculada] ?? 999;
      return orderA.compareTo(orderB);
    });

    return proveedores;
  }
}
