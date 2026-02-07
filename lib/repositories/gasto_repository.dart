import 'package:hive/hive.dart';
import '../models/gasto.dart';

/// Repositorio para operaciones CRUD de gastos
/// Implementa Single Responsibility Principle - solo maneja acceso a datos
abstract class IGastoRepository {
  Future<List<Gasto>> obtenerTodos();
  Future<Gasto?> obtenerPorId(String id);
  Future<void> agregar(Gasto gasto);
  Future<void> actualizar(Gasto gasto);
  Future<void> eliminar(String id);
  Future<List<Gasto>> filtrarPorFecha({DateTime? desde, DateTime? hasta});
  Future<List<Gasto>> filtrarPorEstado(bool pagado);
  Future<List<Gasto>> filtrarPorCategoria(CategoriaGasto categoria);
}

/// Implementación con Hive del repositorio de gastos
class GastoRepository implements IGastoRepository {
  static const String _boxName = 'gastos';
  Box<Gasto>? _box;

  // Singleton pattern
  static final GastoRepository _instance = GastoRepository._internal();
  factory GastoRepository() => _instance;
  GastoRepository._internal();

  /// Inicializa la caja de Hive
  Future<void> inicializar() async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox<Gasto>(_boxName);
    }
  }

  Box<Gasto> get _gastosBox {
    if (_box == null || !_box!.isOpen) {
      throw Exception(
        'GastoRepository no inicializado. Llama a inicializar() primero.',
      );
    }
    return _box!;
  }

  @override
  Future<List<Gasto>> obtenerTodos() async {
    await inicializar();
    return _gastosBox.values.toList();
  }

  @override
  Future<Gasto?> obtenerPorId(String id) async {
    await inicializar();
    try {
      return _gastosBox.values.firstWhere((g) => g.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> agregar(Gasto gasto) async {
    await inicializar();
    await _gastosBox.add(gasto);
  }

  @override
  Future<void> actualizar(Gasto gasto) async {
    await inicializar();
    // Buscar la clave del gasto en la caja
    final key = _gastosBox.keys.firstWhere(
      (k) => _gastosBox.get(k)?.id == gasto.id,
      orElse: () => null,
    );

    if (key != null) {
      await _gastosBox.put(key, gasto);
    }
  }

  @override
  Future<void> eliminar(String id) async {
    await inicializar();
    final key = _gastosBox.keys.firstWhere(
      (k) => _gastosBox.get(k)?.id == id,
      orElse: () => null,
    );

    if (key != null) {
      await _gastosBox.delete(key);
    }
  }

  @override
  Future<List<Gasto>> filtrarPorFecha({
    DateTime? desde,
    DateTime? hasta,
  }) async {
    await inicializar();
    return _gastosBox.values.where((gasto) {
      if (desde != null && gasto.fecha.isBefore(desde)) return false;
      if (hasta != null && gasto.fecha.isAfter(hasta)) return false;
      return true;
    }).toList();
  }

  @override
  Future<List<Gasto>> filtrarPorEstado(bool pagado) async {
    await inicializar();
    return _gastosBox.values.where((g) => g.pagado == pagado).toList();
  }

  @override
  Future<List<Gasto>> filtrarPorCategoria(CategoriaGasto categoria) async {
    await inicializar();
    return _gastosBox.values.where((g) => g.categoria == categoria).toList();
  }
}
