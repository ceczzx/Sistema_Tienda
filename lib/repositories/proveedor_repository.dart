import 'package:hive/hive.dart';
import '../models/proveedor.dart';

/// Repositorio para operaciones CRUD de proveedores
/// Implementa Single Responsibility Principle - solo maneja acceso a datos
abstract class IProveedorRepository {
  Future<List<Proveedor>> obtenerTodos();
  Future<Proveedor?> obtenerPorId(String id);
  Future<void> agregar(Proveedor proveedor);
  Future<void> actualizar(Proveedor proveedor);
  Future<void> eliminar(String id);
  Future<List<Proveedor>> filtrarPorFecha({DateTime? desde, DateTime? hasta});
  Future<List<Proveedor>> filtrarPorEstado(bool pagado);
  Future<List<Proveedor>> filtrarPorUrgencia(NivelUrgencia urgencia);
}

/// Implementación con Hive del repositorio de proveedores
class ProveedorRepository implements IProveedorRepository {
  static const String _boxName = 'proveedores';
  Box<Proveedor>? _box;

  // Singleton pattern
  static final ProveedorRepository _instance = ProveedorRepository._internal();
  factory ProveedorRepository() => _instance;
  ProveedorRepository._internal();

  /// Inicializa la caja de Hive
  Future<void> inicializar() async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox<Proveedor>(_boxName);
    }
  }

  Box<Proveedor> get _proveedoresBox {
    if (_box == null || !_box!.isOpen) {
      throw Exception(
        'ProveedorRepository no inicializado. Llama a inicializar() primero.',
      );
    }
    return _box!;
  }

  @override
  Future<List<Proveedor>> obtenerTodos() async {
    await inicializar();
    return _proveedoresBox.values.toList();
  }

  @override
  Future<Proveedor?> obtenerPorId(String id) async {
    await inicializar();
    try {
      return _proveedoresBox.values.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> agregar(Proveedor proveedor) async {
    await inicializar();
    await _proveedoresBox.add(proveedor);
  }

  @override
  Future<void> actualizar(Proveedor proveedor) async {
    await inicializar();
    final key = _proveedoresBox.keys.firstWhere(
      (k) => _proveedoresBox.get(k)?.id == proveedor.id,
      orElse: () => null,
    );

    if (key != null) {
      await _proveedoresBox.put(key, proveedor);
    }
  }

  @override
  Future<void> eliminar(String id) async {
    await inicializar();
    final key = _proveedoresBox.keys.firstWhere(
      (k) => _proveedoresBox.get(k)?.id == id,
      orElse: () => null,
    );

    if (key != null) {
      await _proveedoresBox.delete(key);
    }
  }

  @override
  Future<List<Proveedor>> filtrarPorFecha({
    DateTime? desde,
    DateTime? hasta,
  }) async {
    await inicializar();
    return _proveedoresBox.values.where((proveedor) {
      if (desde != null && proveedor.fechaCompra.isBefore(desde)) return false;
      if (hasta != null && proveedor.fechaCompra.isAfter(hasta)) return false;
      return true;
    }).toList();
  }

  @override
  Future<List<Proveedor>> filtrarPorEstado(bool pagado) async {
    await inicializar();
    return _proveedoresBox.values.where((p) => p.pagado == pagado).toList();
  }

  @override
  Future<List<Proveedor>> filtrarPorUrgencia(NivelUrgencia urgencia) async {
    await inicializar();
    return _proveedoresBox.values
        .where((p) => p.urgenciaCalculada == urgencia)
        .toList();
  }
}
