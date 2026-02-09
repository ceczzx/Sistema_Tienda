import 'package:flutter/material.dart';
import '../models/gasto.dart';
import '../models/proveedor.dart';
import '../repositories/gasto_repository.dart';
import '../repositories/proveedor_repository.dart';

/// Controlador para manejar la lógica de negocio de la pantalla de inicio
/// Implementa Dependency Injection y Single Responsibility Principle
class InicioController extends ChangeNotifier {
  final IGastoRepository _gastoRepository;
  final IProveedorRepository _proveedorRepository;

  InicioController({
    required IGastoRepository gastoRepository,
    required IProveedorRepository proveedorRepository,
  }) : _gastoRepository = gastoRepository,
       _proveedorRepository = proveedorRepository;

  /// Factory para obtener instancia con repositorios por defecto
  factory InicioController.defaultInstance() {
    return InicioController(
      gastoRepository: GastoRepository(),
      proveedorRepository: ProveedorRepository(),
    );
  }

  // Estado del formulario
  TipoMovimiento _tipoMovimiento = TipoMovimiento.egreso;
  CategoriaGasto _categoriaSeleccionada = CategoriaGasto.gastos;
  DateTime? _fechaVencimiento;
  String _tipoPago = 'momento';

  // Getters
  TipoMovimiento get tipoMovimiento => _tipoMovimiento;
  CategoriaGasto get categoriaSeleccionada => _categoriaSeleccionada;
  DateTime? get fechaVencimiento => _fechaVencimiento;
  String get tipoPago => _tipoPago;
  bool get esPagoPendiente => _tipoPago == 'pendiente';
  bool get esEgreso => _tipoMovimiento == TipoMovimiento.egreso;

  // Setters con notificación
  void setTipoMovimiento(TipoMovimiento tipo) {
    _tipoMovimiento = tipo;
    // Actualizar categoría según el tipo
    if (tipo == TipoMovimiento.ingreso) {
      _categoriaSeleccionada = CategoriaGasto.sueldo;
    } else {
      _categoriaSeleccionada = CategoriaGasto.gastos;
    }
    notifyListeners();
  }

  void setCategoriaGasto(CategoriaGasto categoria) {
    _categoriaSeleccionada = categoria;
    notifyListeners();
  }

  void setFechaVencimiento(DateTime? fecha) {
    _fechaVencimiento = fecha;
    notifyListeners();
  }

  void setTipoPago(String tipo) {
    _tipoPago = tipo;
    if (_tipoPago == 'momento') {
      _fechaVencimiento = null;
    }
    notifyListeners();
  }

  void limpiarFechaVencimiento() {
    _fechaVencimiento = null;
    notifyListeners();
  }

  /// Valida que el formulario esté completo antes de guardar
  String? validarFormulario() {
    if (_tipoPago == 'pendiente' && _fechaVencimiento == null) {
      return 'Por favor selecciona una fecha de vencimiento para pagos pendientes';
    }
    return null;
  }

  /// Guarda un gasto personal
  Future<void> guardarGastoPersonal({
    required double monto,
    required String descripcion,
    double? presupuesto,
  }) async {
    final gasto = Gasto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      monto: monto,
      fecha: DateTime.now(),
      descripcion:
          descripcion.isEmpty
              ? 'Gasto ${_categoriaSeleccionada.name}'
              : descripcion,
      categoria: _categoriaSeleccionada,
      tipo: _tipoMovimiento,
      pagado: _tipoPago == 'momento',
      fechaVencimiento: _tipoPago == 'momento' ? null : _fechaVencimiento,
      presupuesto: presupuesto,
    );

    await _gastoRepository.agregar(gasto);
    notifyListeners();
  }

  /// Guarda un gasto de proveedor (como una deuda)
  Future<void> guardarGastoProveedor({
    required double monto,
    required String nombreProveedor,
    String? telefono,
    String? descripcion,
  }) async {
    final proveedor = Proveedor(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: nombreProveedor.isEmpty ? 'Proveedor' : nombreProveedor,
      montoDeuda: monto,
      fechaCompra: DateTime.now(),
      pagado: _tipoPago == 'momento',
      fechaVencimiento: _tipoPago == 'momento' ? null : _fechaVencimiento,
      telefono: telefono?.isEmpty ?? true ? null : telefono,
      descripcionProducto: descripcion?.isEmpty ?? true ? null : descripcion,
    );

    await _proveedorRepository.agregar(proveedor);
    notifyListeners();
  }

  /// Reinicia el formulario a su estado inicial
  void resetFormulario() {
    _fechaVencimiento = null;
    _tipoPago = 'momento';
    _tipoMovimiento = TipoMovimiento.egreso;
    _categoriaSeleccionada = CategoriaGasto.gastos;
    notifyListeners();
  }

  /// Obtiene el mensaje de éxito según el tipo de gasto
  String getMensajeExito() {
    final pagadoAlMomento = _tipoPago == 'momento';

    if (_tipoMovimiento == TipoMovimiento.ingreso) {
      return 'Ingreso registrado exitosamente';
    } else {
      return pagadoAlMomento
          ? 'Gasto pagado y registrado'
          : 'Gasto pendiente registrado';
    }
  }

  /// Obtiene las categorías disponibles según el tipo de movimiento
  List<CategoriaGasto> obtenerCategoriasDisponibles() {
    if (_tipoMovimiento == TipoMovimiento.ingreso) {
      return [
        CategoriaGasto.sueldo,
        CategoriaGasto.negocio,
        CategoriaGasto.otrosIngresos,
      ];
    } else {
      return [
        CategoriaGasto.gastos,
        CategoriaGasto.inversion,
        CategoriaGasto.deudas,
        CategoriaGasto.servicios,
        CategoriaGasto.ahorros,
      ];
    }
  }
}
