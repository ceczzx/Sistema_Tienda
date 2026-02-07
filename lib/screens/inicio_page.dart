import 'package:flutter/material.dart';
import '../controllers/inicio_controller.dart';
import '../utils/validators.dart';
import '../widgets/inicio/tipo_gasto_selector.dart';
import '../widgets/inicio/tipo_pago_selector.dart';
import '../widgets/inicio/fecha_vencimiento_selector.dart';
import '../widgets/inicio/categoria_gasto_dropdown.dart';

/// Pantalla de Inicio para registrar gastos (proveedor o personal)
class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _nombreProveedorController = TextEditingController();
  final _telefonoProveedorController = TextEditingController();

  late final InicioController _controller;

  @override
  void initState() {
    super.initState();
    _controller = InicioController.defaultInstance();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _cantidadController.dispose();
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

    final monto = double.parse(_cantidadController.text);
    final descripcion = _descripcionController.text.trim();

    // Guardar según el tipo de gasto
    if (_controller.esGastoPersonal) {
      await _controller.guardarGastoPersonal(
        monto: monto,
        descripcion: descripcion,
      );
    } else {
      await _controller.guardarGastoProveedor(
        monto: monto,
        nombreProveedor: _nombreProveedorController.text.trim(),
        telefono: _telefonoProveedorController.text.trim(),
        descripcion: descripcion,
      );
    }

    // Limpiar formulario
    _limpiarFormulario();

    // Mostrar mensaje de éxito
    _mostrarExito(_controller.getMensajeExito());
  }

  void _limpiarFormulario() {
    _cantidadController.clear();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Gasto'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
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
                'Nuevo Gasto',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Selector de tipo de gasto
              TipoGastoSelector(
                tipoGastoSeleccionado: _controller.tipoGasto,
                onChanged: _controller.setTipoGasto,
              ),
              const SizedBox(height: 16),

              // Campos para proveedor
              if (!_controller.esGastoPersonal) ...[
                TextFormField(
                  controller: _nombreProveedorController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Proveedor',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator:
                      (value) => FormValidators.validarCampoRequerido(
                        value,
                        'el nombre del proveedor',
                      ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _telefonoProveedorController,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono (opcional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: FormValidators.validarTelefono,
                ),
                const SizedBox(height: 16),
              ],

              // Campos para gasto personal
              if (_controller.esGastoPersonal) ...[
                CategoriaGastoDropdown(
                  categoriaSeleccionada: _controller.categoriaSeleccionada,
                  onChanged: _controller.setCategoriaGasto,
                ),
                const SizedBox(height: 16),
              ],

              // Cantidad (común para ambos)
              TextFormField(
                controller: _cantidadController,
                decoration: const InputDecoration(
                  labelText: 'Cantidad',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: 'S/ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: FormValidators.validarMonto,
              ),
              const SizedBox(height: 16),

              // Descripción (opcional)
              TextFormField(
                controller: _descripcionController,
                decoration: InputDecoration(
                  labelText:
                      !_controller.esGastoPersonal
                          ? 'Descripción del producto (opcional)'
                          : 'Descripción (opcional)',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.description),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Selector de tipo de pago
              TipoPagoSelector(
                tipoPagoSeleccionado: _controller.tipoPago,
                onChanged: _controller.setTipoPago,
              ),
              const SizedBox(height: 16),

              // Fecha de vencimiento (solo si es pendiente)
              if (_controller.esPagoPendiente)
                FechaVencimientoSelector(
                  fechaSeleccionada: _controller.fechaVencimiento,
                  onFechaChanged: _controller.setFechaVencimiento,
                ),
              const SizedBox(height: 24),

              // Botón de guardar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _guardarGasto,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar'),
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
}
