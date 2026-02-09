import 'package:flutter/material.dart';
import '../controllers/inicio_controller.dart';
import '../models/gasto.dart';
import '../services/export_service.dart';
import '../utils/validators.dart';
import '../widgets/dialogo_seleccionar_fechas_exportacion.dart';

/// Pantalla de Inicio para registrar gastos (proveedor o personal)
class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _presupuestoController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _nombreProveedorController = TextEditingController();
  final _telefonoProveedorController = TextEditingController();

  late final InicioController _controller;
  final _exportService = ExportService.defaultInstance();

  @override
  void initState() {
    super.initState();
    _controller = InicioController.defaultInstance();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _montoController.dispose();
    _presupuestoController.dispose();
    _descripcionController.dispose();
    _nombreProveedorController.dispose();
    _telefonoProveedorController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _guardarGasto() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validar fecha de vencimiento si es necesario
    final error = _controller.validarFormulario();
    if (error != null) {
      _mostrarError(error);
      return;
    }

    final monto = double.parse(_montoController.text);
    final presupuesto =
        _presupuestoController.text.isNotEmpty
            ? double.parse(_presupuestoController.text)
            : null;
    final descripcion = _descripcionController.text.trim();

    // Guardar el movimiento
    await _controller.guardarGastoPersonal(
      monto: monto,
      descripcion: descripcion,
      presupuesto: presupuesto,
    );

    // Limpiar formulario
    _limpiarFormulario();

    // Mostrar mensaje de éxito
    _mostrarExito(_controller.getMensajeExito());
  }

  void _limpiarFormulario() {
    _montoController.clear();
    _presupuestoController.clear();
    _descripcionController.clear();
    _nombreProveedorController.clear();
    _telefonoProveedorController.clear();
    _controller.resetFormulario();
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _mostrarExito(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _exportarDatos() async {
    final rango = await DialogoSeleccionarFechasExportacion.mostrar(context);
    if (rango == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final mensaje = await _exportService.exportarParaExcel(
        fechaDesde: rango.fechaDesde,
        fechaHasta: rango.fechaHasta,
      );

      if (mounted) Navigator.pop(context);

      if (mounted) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Exportación Exitosa'),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mensaje,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'El archivo CSV se ha descargado. Puedes abrirlo con Excel.',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Movimiento'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Exportar datos a CSV',
            onPressed: _exportarDatos,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título
              Text(
                'Nuevo Movimiento Financiero',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Selector de Tipo de Movimiento (Ingreso/Egreso)
              DropdownButtonFormField<TipoMovimiento>(
                value: _controller.tipoMovimiento,
                decoration: const InputDecoration(
                  labelText: 'Tipo *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.swap_vert),
                ),
                items: const [
                  DropdownMenuItem(
                    value: TipoMovimiento.ingreso,
                    child: Row(
                      children: [
                        Icon(Icons.arrow_upward, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Text('Ingreso'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: TipoMovimiento.egreso,
                    child: Row(
                      children: [
                        Icon(Icons.arrow_downward, color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Text('Egreso'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _controller.setTipoMovimiento(value);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Selector de Categoría (dinámico según tipo)
              DropdownButtonFormField<CategoriaGasto>(
                value: _controller.categoriaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Categoría *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items:
                    _controller.obtenerCategoriasDisponibles().map((categoria) {
                      return DropdownMenuItem(
                        value: categoria,
                        child: Text(_obtenerNombreCategoria(categoria)),
                      );
                    }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    _controller.setCategoriaGasto(value);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Concepto (Descripción)
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Concepto *',
                  hintText: 'Descripción del movimiento',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 2,
                validator:
                    (value) => FormValidators.validarCampoRequerido(
                      value,
                      'el concepto',
                    ),
              ),
              const SizedBox(height: 16),

              // Presupuesto (opcional)
              TextFormField(
                controller: _presupuestoController,
                decoration: const InputDecoration(
                  labelText: 'Presupuesto (opcional)',
                  hintText: 'Dinero estimado',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.receipt),
                  prefixText: 'S/ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final monto = double.tryParse(value);
                    if (monto == null) {
                      return 'Ingrese un monto válido';
                    }
                    if (monto <= 0) {
                      return 'El presupuesto debe ser mayor a 0';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Monto Real (obligatorio)
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                  labelText: 'Monto Real *',
                  hintText: 'Dinero real usado',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: 'S/ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: FormValidators.validarMonto,
              ),

              const SizedBox(height: 8),

              // Botón de guardar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _guardarGasto,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar Movimiento'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _obtenerNombreCategoria(CategoriaGasto categoria) {
    switch (categoria) {
      case CategoriaGasto.sueldo:
        return 'Sueldo';
      case CategoriaGasto.negocio:
        return 'Negocio';
      case CategoriaGasto.otrosIngresos:
        return 'Otros';
      case CategoriaGasto.gastos:
        return 'Gastos';
      case CategoriaGasto.inversion:
        return 'Inversión (Proveedores)';
      case CategoriaGasto.deudas:
        return 'Deudas';
      case CategoriaGasto.servicios:
        return 'Servicios';
      case CategoriaGasto.ahorros:
        return 'Ahorros';
    }
  }
}
