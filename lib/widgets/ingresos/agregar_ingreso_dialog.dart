import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/ingreso.dart';

/// Diálogo para agregar un nuevo ingreso
class AgregarIngresoDialog extends StatefulWidget {
  const AgregarIngresoDialog({super.key});

  @override
  State<AgregarIngresoDialog> createState() => _AgregarIngresoDialogState();
}

class _AgregarIngresoDialogState extends State<AgregarIngresoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();
  TipoIngreso _tipoSeleccionado = TipoIngreso.ventaDiaria;
  DestinoIngreso _destinoSeleccionado = DestinoIngreso.negocio;

  @override
  void dispose() {
    _montoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      final ingreso = Ingreso(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        monto: double.parse(_montoController.text),
        fecha: DateTime.now(),
        descripcion: _descripcionController.text.isEmpty
            ? null
            : _descripcionController.text,
        tipo: _tipoSeleccionado,
        destino: _destinoSeleccionado,
      );
      Navigator.of(context).pop(ingreso);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar Ingreso'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  prefixText: 'S/ ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese el monto';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingrese un monto válido';
                  }
                  if (double.parse(value) <= 0) {
                    return 'El monto debe ser mayor a 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TipoIngreso>(
                value: _tipoSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Ingreso',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: TipoIngreso.ventaDiaria,
                    child: Text('Venta Diaria'),
                  ),
                  DropdownMenuItem(
                    value: TipoIngreso.ventaEspecial,
                    child: Text('Venta Especial'),
                  ),
                  DropdownMenuItem(
                    value: TipoIngreso.otro,
                    child: Text('Otro'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _tipoSeleccionado = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<DestinoIngreso>(
                value: _destinoSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Destino del Dinero',
                  border: OutlineInputBorder(),
                  helperText: 'Para qué usarás este dinero',
                ),
                items: const [
                  DropdownMenuItem(
                    value: DestinoIngreso.negocio,
                    child: Row(
                      children: [
                        Icon(Icons.store, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text('Para el Negocio'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: DestinoIngreso.personal,
                    child: Row(
                      children: [
                        Icon(Icons.person, color: Colors.purple, size: 20),
                        SizedBox(width: 8),
                        Text('Para Uso Personal'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _destinoSeleccionado = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _guardar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
