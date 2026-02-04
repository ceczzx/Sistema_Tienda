import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/cierre_caja.dart';
import '../../models/ingreso.dart';
import '../../models/gasto.dart';
import '../../models/proveedor.dart';
import '../../services/finanzas_service.dart';
import 'package:intl/intl.dart';
import 'widgets/menu_principal.dart';
import 'widgets/vista_ingresos.dart';
import 'widgets/vista_salidas.dart';
import 'widgets/resumen_final.dart';
import 'widgets/historial_cierres_page.dart';

/// Pantalla principal para el cierre de caja
/// Ahora con arquitectura modular y escalable
class CierreCajaPage extends StatefulWidget {
  const CierreCajaPage({super.key});

  @override
  State<CierreCajaPage> createState() => _CierreCajaPageState();
}

class _CierreCajaPageState extends State<CierreCajaPage> {
  final _finanzas = FinanzasService();

  // Valores temporales para ingresar
  double _efectivo = 0;
  double _yape = 0;
  double _transferencia = 0;
  double _pagoProveedores = 0;
  double _gastosOperativos = 0;
  double _retiroDuenio = 0;

  // Acumulados del día
  double _totalIngresosHoy = 0;
  double _totalPagoProveedoresHoy = 0;
  double _totalGastosOperativosHoy = 0;
  double _totalRetirosHoy = 0;

  CierreCaja? _cierreCalculado;
  bool _mostrarResumenFinal = false;
  String _vistaActual = 'menu'; // 'menu', 'ingresos', 'salidas', 'resumen'

  @override
  void initState() {
    super.initState();
    _cargarDatosDelDia();
  }

  void _cargarDatosDelDia() {
    // Cargar totales del día desde FinanzasService
    final hoy = DateTime.now();
    final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);

    setState(() {
      // Sumar todos los ingresos del día
      _totalIngresosHoy = _finanzas.ingresos
          .where((i) => i.fecha.isAfter(inicioHoy))
          .fold(0.0, (sum, i) => sum + i.monto);

      // Sumar pagos a proveedores del día
      _totalPagoProveedoresHoy = _finanzas.proveedores
          .where((p) => p.fechaCompra.isAfter(inicioHoy) && p.pagado)
          .fold(0.0, (sum, p) => sum + p.montoDeuda);

      // Sumar gastos operativos del día (categoría negocio)
      _totalGastosOperativosHoy = _finanzas.gastos
          .where(
            (g) =>
                g.fecha.isAfter(inicioHoy) &&
                g.pagado &&
                g.categoria == CategoriaGasto.negocio,
          )
          .fold(0.0, (sum, g) => sum + g.monto);

      // Sumar retiros del día (categoría personal)
      _totalRetirosHoy = _finanzas.gastos
          .where(
            (g) =>
                g.fecha.isAfter(inicioHoy) &&
                g.pagado &&
                g.categoria == CategoriaGasto.personal,
          )
          .fold(0.0, (sum, g) => sum + g.monto);
    });
  }

  // Getters para cálculos
  double get _balanceDeCaja =>
      _totalIngresosHoy -
      _totalPagoProveedoresHoy -
      _totalGastosOperativosHoy -
      _totalRetirosHoy;

  double get _balanceReal =>
      _totalIngresosHoy - _totalGastosOperativosHoy - _totalRetirosHoy;

  double get _gastosNoRecuperables =>
      _totalGastosOperativosHoy + _totalRetirosHoy;

  /// Muestra diálogo para ingresar un monto
  Future<void> _mostrarDialogoMonto({
    required String titulo,
    required IconData icono,
    required Color color,
    required Function(double) onGuardar,
    double valorInicial = 0,
  }) async {
    final controller = TextEditingController(
      text: valorInicial > 0 ? valorInicial.toStringAsFixed(2) : '',
    );

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(icono, color: color),
                const SizedBox(width: 12),
                Expanded(child: Text(titulo)),
              ],
            ),
            content: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                prefixText: 'S/ ',
                hintText: '0.00',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                final monto = double.tryParse(value) ?? 0;
                Navigator.pop(context);
                onGuardar(monto);
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  final monto = double.tryParse(controller.text) ?? 0;
                  Navigator.pop(context);
                  onGuardar(monto);
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
    );
    controller.dispose();
  }

  void _guardarIngresos() {
    final totalNuevo = _efectivo + _yape + _transferencia;
    if (totalNuevo == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa al menos un monto'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Registrar cada ingreso en el servicio (70% negocio, 30% personal)
    final ahora = DateTime.now();
    final totalNegocio = totalNuevo * 0.7;
    final totalPersonal = totalNuevo * 0.3;

    if (_efectivo > 0) {
      _finanzas.ingresos.insert(
        0,
        Ingreso(
          id: '${ahora.millisecondsSinceEpoch}_efectivo',
          monto: _efectivo * 0.7,
          descripcion: 'Efectivo del día (70% para negocio)',
          fecha: ahora,
          destino: DestinoIngreso.negocio,
        ),
      );
      _finanzas.ingresos.insert(
        0,
        Ingreso(
          id: '${ahora.millisecondsSinceEpoch}_efectivo_personal',
          monto: _efectivo * 0.3,
          descripcion: 'Efectivo del día (30% ganancia)',
          fecha: ahora,
          destino: DestinoIngreso.personal,
        ),
      );
    }

    if (_yape > 0) {
      _finanzas.ingresos.insert(
        0,
        Ingreso(
          id: '${ahora.millisecondsSinceEpoch}_yape',
          monto: _yape * 0.7,
          descripcion: 'Yape del día (70% para negocio)',
          fecha: ahora,
          destino: DestinoIngreso.negocio,
        ),
      );
      _finanzas.ingresos.insert(
        0,
        Ingreso(
          id: '${ahora.millisecondsSinceEpoch}_yape_personal',
          monto: _yape * 0.3,
          descripcion: 'Yape del día (30% ganancia)',
          fecha: ahora,
          destino: DestinoIngreso.personal,
        ),
      );
    }

    if (_transferencia > 0) {
      _finanzas.ingresos.insert(
        0,
        Ingreso(
          id: '${ahora.millisecondsSinceEpoch}_transferencia',
          monto: _transferencia * 0.7,
          descripcion: 'Transferencia del día (70% para negocio)',
          fecha: ahora,
          destino: DestinoIngreso.negocio,
        ),
      );
      _finanzas.ingresos.insert(
        0,
        Ingreso(
          id: '${ahora.millisecondsSinceEpoch}_transferencia_personal',
          monto: _transferencia * 0.3,
          descripcion: 'Transferencia del día (30% ganancia)',
          fecha: ahora,
          destino: DestinoIngreso.personal,
        ),
      );
    }

    setState(() {
      _totalIngresosHoy += totalNuevo;
      _efectivo = 0;
      _yape = 0;
      _transferencia = 0;
      _vistaActual = 'menu';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✓ Ingresos guardados: S/ ${totalNuevo.toStringAsFixed(2)}\n(70% Negocio: S/ ${totalNegocio.toStringAsFixed(2)} | 30% Personal: S/ ${totalPersonal.toStringAsFixed(2)})',
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _guardarSalidas() {
    final totalNuevo = _pagoProveedores + _gastosOperativos + _retiroDuenio;
    if (totalNuevo == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa al menos un monto'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final ahora = DateTime.now();

    // Registrar pago a proveedores (recuperable)
    if (_pagoProveedores > 0) {
      _finanzas.proveedores.insert(
        0,
        Proveedor(
          id: '${ahora.millisecondsSinceEpoch}_proveedor',
          nombre: 'Proveedor - Cierre ${DateFormat('dd/MM').format(ahora)}',
          montoDeuda: _pagoProveedores,
          fechaCompra: ahora,
          descripcionProducto: 'Reposición de mercadería',
          pagado: true, // Ya pagado en este cierre
        ),
      );
    }

    // Registrar gastos operativos (no recuperables)
    if (_gastosOperativos > 0) {
      _finanzas.gastos.insert(
        0,
        Gasto(
          id: '${ahora.millisecondsSinceEpoch}_gasto_operativo',
          descripcion:
              'Gastos Operativos - Cierre ${DateFormat('dd/MM').format(ahora)}',
          monto: _gastosOperativos,
          fecha: ahora,
          categoria:
              CategoriaGasto
                  .otro, // Gastos operativos generales (luz, agua, etc.)
          pagado: true, // Ya pagado
        ),
      );
    }

    // Registrar retiro personal (no recuperable)
    if (_retiroDuenio > 0) {
      _finanzas.gastos.insert(
        0,
        Gasto(
          id: '${ahora.millisecondsSinceEpoch}_retiro',
          descripcion:
              'Retiro Personal - Cierre ${DateFormat('dd/MM').format(ahora)}',
          monto: _retiroDuenio,
          fecha: ahora,
          categoria: CategoriaGasto.personal,
          pagado: true, // Ya retirado
        ),
      );
    }

    setState(() {
      _totalPagoProveedoresHoy += _pagoProveedores;
      _totalGastosOperativosHoy += _gastosOperativos;
      _totalRetirosHoy += _retiroDuenio;
      _pagoProveedores = 0;
      _gastosOperativos = 0;
      _retiroDuenio = 0;
      _vistaActual = 'menu';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✓ Salidas guardadas: S/ ${totalNuevo.toStringAsFixed(2)}',
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _calcularYMostrarResultados() {
    setState(() {
      _cierreCalculado = CierreCaja(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fecha: DateTime.now(),
        efectivoTotal: _totalIngresosHoy,
        montoYape: 0,
        montoTransferencia: 0,
        gastosNegocio: _totalGastosOperativosHoy,
        retiroDuenio: _totalRetirosHoy,
      );
      _mostrarResumenFinal = true;
      _vistaActual = 'resumen';
    });
  }

  void _guardarCierreFinal() {
    if (_cierreCalculado != null) {
      _finanzas.agregarCierreCaja(_cierreCalculado!);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Cierre de caja guardado correctamente'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      _limpiarTodo();
    }
  }

  void _limpiarFormulario() {
    setState(() {
      _efectivo = 0;
      _yape = 0;
      _transferencia = 0;
      _pagoProveedores = 0;
      _gastosOperativos = 0;
      _retiroDuenio = 0;
      _vistaActual = 'menu';
    });
  }

  void _limpiarTodo() {
    setState(() {
      _efectivo = 0;
      _yape = 0;
      _transferencia = 0;
      _pagoProveedores = 0;
      _gastosOperativos = 0;
      _retiroDuenio = 0;
      _totalIngresosHoy = 0;
      _totalPagoProveedoresHoy = 0;
      _totalGastosOperativosHoy = 0;
      _totalRetirosHoy = 0;
      _cierreCalculado = null;
      _mostrarResumenFinal = false;
      _vistaActual = 'menu';
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatoMoneda = NumberFormat.currency(
      symbol: 'S/ ',
      decimalDigits: 2,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cierre de Caja'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Ver historial',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HistorialCierresPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: _buildBody(formatoMoneda),
    );
  }

  Widget _buildBody(NumberFormat formatoMoneda) {
    if (_mostrarResumenFinal) {
      return ResumenFinal(
        cierreCalculado: _cierreCalculado,
        pagoProveedores: _totalPagoProveedoresHoy,
        gastosOperativos: _totalGastosOperativosHoy,
        retiros: _totalRetirosHoy,
        onNuevoDia: _limpiarTodo,
        onGuardar: _guardarCierreFinal,
        formatoMoneda: formatoMoneda,
      );
    }

    switch (_vistaActual) {
      case 'ingresos':
        return VistaIngresos(
          efectivo: _efectivo,
          yape: _yape,
          transferencia: _transferencia,
          onEfectivoChanged: (valor) => setState(() => _efectivo = valor),
          onYapeChanged: (valor) => setState(() => _yape = valor),
          onTransferenciaChanged:
              (valor) => setState(() => _transferencia = valor),
          onGuardar: _guardarIngresos,
          onCancelar: _limpiarFormulario,
          onMostrarDialogo: _mostrarDialogoMonto,
          formatoMoneda: formatoMoneda,
        );

      case 'salidas':
        return VistaSalidas(
          pagoProveedores: _pagoProveedores,
          gastosOperativos: _gastosOperativos,
          retiroDuenio: _retiroDuenio,
          onPagoProveedoresChanged:
              (valor) => setState(() => _pagoProveedores = valor),
          onGastosOperativosChanged:
              (valor) => setState(() => _gastosOperativos = valor),
          onRetiroDuenioChanged:
              (valor) => setState(() => _retiroDuenio = valor),
          onGuardar: _guardarSalidas,
          onCancelar: _limpiarFormulario,
          formatoMoneda: formatoMoneda,
        );

      default:
        return MenuPrincipal(
          totalIngresosHoy: _totalIngresosHoy,
          totalPagoProveedoresHoy: _totalPagoProveedoresHoy,
          totalGastosOperativosHoy: _totalGastosOperativosHoy,
          totalRetirosHoy: _totalRetirosHoy,
          balanceDeCaja: _balanceDeCaja,
          balanceReal: _balanceReal,
          gastosNoRecuperables: _gastosNoRecuperables,
          onRegistrarIngresos: () => setState(() => _vistaActual = 'ingresos'),
          onRegistrarSalidas: () => setState(() => _vistaActual = 'salidas'),
          onVerResumenFinal:
              (_totalIngresosHoy > 0 ||
                      _totalGastosOperativosHoy > 0 ||
                      _totalRetirosHoy > 0)
                  ? _calcularYMostrarResultados
                  : null,
          formatoMoneda: formatoMoneda,
        );
    }
  }
}
