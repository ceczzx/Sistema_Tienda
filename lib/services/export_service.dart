import 'dart:convert';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import '../models/gasto.dart';
import 'gasto_service.dart';
import 'proveedor_service.dart';

/// Servicio para exportar datos a CSV
/// Implementa Single Responsibility Principle - solo maneja exportación
class ExportService {
  final GastoService _gastoService;
  final ProveedorService _proveedorService;

  ExportService({
    required GastoService gastoService,
    required ProveedorService proveedorService,
  }) : _gastoService = gastoService,
       _proveedorService = proveedorService;

  /// Factory para obtener instancia con servicios por defecto
  factory ExportService.defaultInstance() {
    return ExportService(
      gastoService: GastoService.defaultInstance(),
      proveedorService: ProveedorService.defaultInstance(),
    );
  }

  /// Exporta datos en formato compatible con Excel personalizado del usuario
  /// Columnas: Fecha, Mes, Tipo, Categoría, Concepto, Presupuesto, Monto
  Future<String> exportarParaExcel({
    DateTime? fechaDesde,
    DateTime? fechaHasta,
  }) async {
    var gastos = await _gastoService.obtenerTodos();
    var proveedores = await _proveedorService.obtenerTodos();

    // Filtrar por fechas si se proporcionaron
    if (fechaDesde != null || fechaHasta != null) {
      gastos = gastos.where((gasto) {
        if (fechaDesde != null && gasto.fecha.isBefore(fechaDesde)) {
          return false;
        }
        if (fechaHasta != null && gasto.fecha.isAfter(fechaHasta)) {
          return false;
        }
        return true;
      }).toList();

      proveedores = proveedores.where((proveedor) {
        if (fechaDesde != null && proveedor.fechaCompra.isBefore(fechaDesde)) {
          return false;
        }
        if (fechaHasta != null && proveedor.fechaCompra.isAfter(fechaHasta)) {
          return false;
        }
        return true;
      }).toList();
    }

    // Crear las listas de datos
    List<List<dynamic>> rows = [];

    // Agregar encabezados
    rows.add([
      'Fecha',
      'Mes',
      'Tipo',
      'Categoria',
      'Concepto',
      'Presupuesto',
      'Monto',
    ]);

    // Agregar gastos personales
    for (var gasto in gastos) {
      rows.add([
        _formatearFecha(gasto.fecha), // Fecha
        _obtenerNombreMes(gasto.fecha.month), // Mes
        gasto.tipo == TipoMovimiento.ingreso ? 'Ingreso' : 'Egreso', // Tipo
        _mapearCategoriaGastoAExcel(gasto.categoria), // Categoría
        gasto.descripcion, // Concepto
        gasto.presupuesto?.toStringAsFixed(2) ?? '', // Presupuesto
        gasto.monto.toStringAsFixed(2), // Monto
      ]);
    }

    // Agregar deudas con proveedores
    for (var proveedor in proveedores) {
      rows.add([
        _formatearFecha(proveedor.fechaCompra), // Fecha
        _obtenerNombreMes(proveedor.fechaCompra.month), // Mes
        'Egreso', // Tipo
        'Deudas', // Categoría
        'Deuda con ${proveedor.nombre}${proveedor.descripcionProducto != null ? ' - ${proveedor.descripcionProducto}' : ''}', // Concepto
        '', // Presupuesto
        proveedor.montoDeuda.toStringAsFixed(2), // Monto
      ]);
    }

    // Convertir a CSV
    String csv = const ListToCsvConverter().convert(rows);

    // Agregar BOM (Byte Order Mark) UTF-8 para que Excel reconozca correctamente los caracteres
    final csvBytes = utf8.encode(csv);
    final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...csvBytes]);

    // Nombre del archivo
    String fileName;
    if (fechaDesde != null && fechaHasta != null) {
      final desde = _formatearFechaArchivo(fechaDesde);
      final hasta = _formatearFechaArchivo(fechaHasta);
      fileName = 'finanzas_${desde}_a_$hasta';
    } else if (fechaDesde != null) {
      final desde = _formatearFechaArchivo(fechaDesde);
      fileName = 'finanzas_desde_$desde';
    } else if (fechaHasta != null) {
      final hasta = _formatearFechaArchivo(fechaHasta);
      fileName = 'finanzas_hasta_$hasta';
    } else {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      fileName = 'finanzas_$timestamp';
    }

    // Guardar archivo usando file_saver (multiplataforma)
    await FileSaver.instance.saveFile(
      name: fileName,
      bytes: bytes,
      ext: 'csv',
      mimeType: MimeType.csv,
    );

    return 'Archivo descargado: $fileName.csv';
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  String _formatearFechaArchivo(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}-${fecha.month.toString().padLeft(2, '0')}-${fecha.year}';
  }

  /// Mapea las categorías de gastos actuales a las categorías de Excel del usuario
  String _mapearCategoriaGastoAExcel(CategoriaGasto categoria) {
    switch (categoria) {
      case CategoriaGasto.sueldo:
        return 'Sueldo';
      case CategoriaGasto.negocio:
        return 'Negocio';
      case CategoriaGasto.otrosIngresos:
        return 'Otros';
      case CategoriaGasto.servicios:
        return 'Servicios';
      case CategoriaGasto.deudas:
        return 'Deudas';
      case CategoriaGasto.gastos:
        return 'Gastos';
      case CategoriaGasto.inversion:
        return 'Inversion';
      case CategoriaGasto.ahorros:
        return 'Ahorros';
    }
  }

  /// Obtiene el nombre del mes en español
  String _obtenerNombreMes(int mes) {
    const meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return meses[mes - 1];
  }
}
