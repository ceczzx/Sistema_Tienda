import 'dart:convert';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import '../models/gasto.dart';
import '../models/proveedor.dart';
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

  /// Exporta todos los datos (gastos y proveedores) a un archivo CSV
  /// Permite filtrar por rango de fechas
  Future<String> exportarTodosLosDatos({
    DateTime? fechaDesde,
    DateTime? fechaHasta,
  }) async {
    var gastos = await _gastoService.obtenerTodos();
    var proveedores = await _proveedorService.obtenerTodos();

    // Filtrar por fechas si se proporcionaron
    if (fechaDesde != null || fechaHasta != null) {
      gastos =
          gastos.where((gasto) {
            if (fechaDesde != null && gasto.fecha.isBefore(fechaDesde)) {
              return false;
            }
            if (fechaHasta != null && gasto.fecha.isAfter(fechaHasta)) {
              return false;
            }
            return true;
          }).toList();

      proveedores =
          proveedores.where((proveedor) {
            if (fechaDesde != null &&
                proveedor.fechaCompra.isBefore(fechaDesde)) {
              return false;
            }
            if (fechaHasta != null &&
                proveedor.fechaCompra.isAfter(fechaHasta)) {
              return false;
            }
            return true;
          }).toList();
    }

    // Crear las listas de datos
    List<List<dynamic>> rows = [];

    // Agregar información del período exportado
    if (fechaDesde != null || fechaHasta != null) {
      rows.add(['REPORTE DE DATOS']);
      if (fechaDesde != null && fechaHasta != null) {
        rows.add([
          'Período: ${_formatearFecha(fechaDesde)} - ${_formatearFecha(fechaHasta)}',
        ]);
      } else if (fechaDesde != null) {
        rows.add(['Desde: ${_formatearFecha(fechaDesde)}']);
      } else if (fechaHasta != null) {
        rows.add(['Hasta: ${_formatearFecha(fechaHasta)}']);
      }
      rows.add([]);
    }

    // ============ GASTOS ============
    rows.add(['GASTOS PERSONALES']);
    rows.add([
      'ID',
      'Fecha',
      'Categoría',
      'Descripción',
      'Monto',
      'Estado',
      'Fecha Vencimiento',
    ]);

    for (var gasto in gastos) {
      rows.add([
        gasto.id,
        _formatearFecha(gasto.fecha),
        _getNombreCategoria(gasto.categoria),
        gasto.descripcion,
        gasto.monto.toStringAsFixed(2),
        gasto.pagado ? 'PAGADO' : 'PENDIENTE',
        gasto.fechaVencimiento != null
            ? _formatearFecha(gasto.fechaVencimiento!)
            : 'N/A',
      ]);
    }

    // Totales de gastos
    final totalGastos = gastos.fold(0.0, (sum, g) => sum + g.monto);
    final totalGastosPendientes = gastos
        .where((g) => !g.pagado)
        .fold(0.0, (sum, g) => sum + g.monto);
    final totalGastosPagados = gastos
        .where((g) => g.pagado)
        .fold(0.0, (sum, g) => sum + g.monto);

    rows.add([]);
    rows.add(['RESUMEN GASTOS']);
    rows.add(['Total Gastos', totalGastos.toStringAsFixed(2)]);
    rows.add(['Gastos Pendientes', totalGastosPendientes.toStringAsFixed(2)]);
    rows.add(['Gastos Pagados', totalGastosPagados.toStringAsFixed(2)]);
    rows.add([]);
    rows.add([]);

    // ============ PROVEEDORES ============
    rows.add(['DEUDAS CON PROVEEDORES']);
    rows.add([
      'ID',
      'Nombre',
      'Teléfono',
      'Fecha Compra',
      'Descripción Producto',
      'Monto Deuda',
      'Estado',
      'Fecha Vencimiento',
      'Urgencia',
    ]);

    for (var proveedor in proveedores) {
      rows.add([
        proveedor.id,
        proveedor.nombre,
        proveedor.telefono ?? 'N/A',
        _formatearFecha(proveedor.fechaCompra),
        proveedor.descripcionProducto ?? 'N/A',
        proveedor.montoDeuda.toStringAsFixed(2),
        proveedor.pagado ? 'PAGADO' : 'PENDIENTE',
        proveedor.fechaVencimiento != null
            ? _formatearFecha(proveedor.fechaVencimiento!)
            : 'N/A',
        _getNombreUrgencia(proveedor.urgenciaCalculada),
      ]);
    }

    // Totales de proveedores
    final totalProveedores = proveedores.fold(
      0.0,
      (sum, p) => sum + p.montoDeuda,
    );
    final totalProveedoresPendientes = proveedores
        .where((p) => !p.pagado)
        .fold(0.0, (sum, p) => sum + p.montoDeuda);
    final totalProveedoresPagados = proveedores
        .where((p) => p.pagado)
        .fold(0.0, (sum, p) => sum + p.montoDeuda);

    rows.add([]);
    rows.add(['RESUMEN PROVEEDORES']);
    rows.add(['Total Deudas', totalProveedores.toStringAsFixed(2)]);
    rows.add([
      'Deudas Pendientes',
      totalProveedoresPendientes.toStringAsFixed(2),
    ]);
    rows.add(['Deudas Pagadas', totalProveedoresPagados.toStringAsFixed(2)]);
    rows.add([]);
    rows.add([]);

    // ============ RESUMEN GENERAL ============
    rows.add(['RESUMEN GENERAL']);
    rows.add(['Total Gastos Personales', totalGastos.toStringAsFixed(2)]);
    rows.add(['Total Deudas Proveedores', totalProveedores.toStringAsFixed(2)]);
    rows.add([
      'TOTAL GENERAL',
      (totalGastos + totalProveedores).toStringAsFixed(2),
    ]);
    rows.add([
      'TOTAL PENDIENTE',
      (totalGastosPendientes + totalProveedoresPendientes).toStringAsFixed(2),
    ]);

    // Convertir a CSV
    String csv = const ListToCsvConverter().convert(rows);

    // Agregar BOM (Byte Order Mark) UTF-8 para que Excel reconozca correctamente los caracteres
    final csvBytes = utf8.encode(csv);
    final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...csvBytes]);

    // Nombre del archivo con rango de fechas si aplica
    String fileName;
    if (fechaDesde != null && fechaHasta != null) {
      final desde = _formatearFechaArchivo(fechaDesde);
      final hasta = _formatearFechaArchivo(fechaHasta);
      fileName = 'datos_tienda_${desde}_a_$hasta';
    } else if (fechaDesde != null) {
      final desde = _formatearFechaArchivo(fechaDesde);
      fileName = 'datos_tienda_desde_$desde';
    } else if (fechaHasta != null) {
      final hasta = _formatearFechaArchivo(fechaHasta);
      fileName = 'datos_tienda_hasta_$hasta';
    } else {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      fileName = 'datos_tienda_$timestamp';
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

  String _getNombreCategoria(CategoriaGasto categoria) {
    switch (categoria) {
      case CategoriaGasto.agua:
        return 'Agua';
      case CategoriaGasto.luz:
        return 'Luz';
      case CategoriaGasto.internet:
        return 'Internet';
      case CategoriaGasto.telefono:
        return 'Teléfono';
      case CategoriaGasto.alquiler:
        return 'Alquiler';
      case CategoriaGasto.banco:
        return 'Banco';
      case CategoriaGasto.personal:
        return 'Personal';
      case CategoriaGasto.negocio:
        return 'Negocio';
      case CategoriaGasto.otro:
        return 'Otro';
    }
  }

  String _getNombreUrgencia(NivelUrgencia urgencia) {
    switch (urgencia) {
      case NivelUrgencia.vencido:
        return 'VENCIDO';
      case NivelUrgencia.urgente:
        return 'URGENTE';
      case NivelUrgencia.proximo:
        return 'PROXIMO';
      case NivelUrgencia.alta:
        return 'ALTA';
      case NivelUrgencia.media:
        return 'MEDIA';
      case NivelUrgencia.normal:
        return 'NORMAL';
      case NivelUrgencia.pagado:
        return 'PAGADO';
    }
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
        'Egreso', // Tipo (todos los gastos son egresos)
        _mapearCategoriaGastoAExcel(gasto.categoria), // Categoría
        gasto.descripcion, // Concepto
        '', // Presupuesto (dejar vacío, usuario lo puede llenar)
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

  /// Mapea las categorías de gastos actuales a las categorías de Excel del usuario
  String _mapearCategoriaGastoAExcel(CategoriaGasto categoria) {
    switch (categoria) {
      case CategoriaGasto.agua:
      case CategoriaGasto.luz:
      case CategoriaGasto.internet:
      case CategoriaGasto.telefono:
      case CategoriaGasto.alquiler:
        return 'Servicios';
      case CategoriaGasto.banco:
        return 'Deudas';
      case CategoriaGasto.personal:
        return 'Gastos';
      case CategoriaGasto.negocio:
        return 'Inversion';
      case CategoriaGasto.otro:
        return 'Gastos';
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
