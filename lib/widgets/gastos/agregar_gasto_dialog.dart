import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/gasto.dart';

/// Diálogo para agregar un nuevo gasto
class AgregarGastoDialog extends StatefulWidget {
  const AgregarGastoDialog({super.key});

  @override
  State<AgregarGastoDialog> createState() => _AgregarGastoDialogState();
}

class _AgregarGastoDialogState extends State<AgregarGastoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _montoController = TextEditingController();
  CategoriaGasto _categoriaSeleccionada = CategoriaGasto.otro;
  DateTime? _fechaVencimiento;

  @override
  void dispose() {
    _descripcionController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  void _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (fecha != null) {
      setState(() {
        _fechaVencimiento = fecha;
      });
    }
  }

  String _getCategoriaNombre(CategoriaGasto categoria) {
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

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      final gasto = Gasto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        monto: double.parse(_montoController.text),
        fecha: DateTime.now(),
        descripcion: _descripcionController.text,
        categoria: _categoriaSeleccionada,
        fechaVencimiento: _fechaVencimiento,
      );
      Navigator.of(context).pop(gasto);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar Gasto'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese una descripción';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                  labelText: 'Monto *',
                  prefixText: 'S/ ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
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
              DropdownButtonFormField<CategoriaGasto>(
                value: _categoriaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Categoría *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: CategoriaGasto.values.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria,
                    child: Text(_getCategoriaNombre(categoria)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _categoriaSeleccionada = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _seleccionarFecha,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de Vencimiento',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _fechaVencimiento == null
                        ? 'Seleccionar fecha (opcional)'
                        : '${_fechaVencimiento!.day}/${_fechaVencimiento!.month}/${_fechaVencimiento!.year}',
                  ),
                ),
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
