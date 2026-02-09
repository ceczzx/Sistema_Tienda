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
  final _presupuestoController = TextEditingController();
  TipoMovimiento _tipoSeleccionado = TipoMovimiento.egreso;
  CategoriaGasto _categoriaSeleccionada = CategoriaGasto.gastos;
  DateTime? _fechaVencimiento;

  @override
  void dispose() {
    _descripcionController.dispose();
    _montoController.dispose();
    _presupuestoController.dispose();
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
      case CategoriaGasto.sueldo:
        return 'Sueldo';
      case CategoriaGasto.negocio:
        return 'Negocio';
      case CategoriaGasto.otrosIngresos:
        return 'Otros';
      case CategoriaGasto.gastos:
        return 'Gastos';
      case CategoriaGasto.inversion:
        return 'Inversión';
      case CategoriaGasto.deudas:
        return 'Deudas';
      case CategoriaGasto.servicios:
        return 'Servicios';
      case CategoriaGasto.ahorros:
        return 'Ahorros';
    }
  }

  List<CategoriaGasto> _obtenerCategoriasPorTipo() {
    if (_tipoSeleccionado == TipoMovimiento.ingreso) {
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

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      final gasto = Gasto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        monto: double.parse(_montoController.text),
        fecha: DateTime.now(),
        descripcion: _descripcionController.text,
        categoria: _categoriaSeleccionada,
        tipo: _tipoSeleccionado,
        fechaVencimiento: _fechaVencimiento,
        presupuesto:
            _presupuestoController.text.isNotEmpty
                ? double.parse(_presupuestoController.text)
                : null,
      );
      Navigator.of(context).pop(gasto);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar Movimiento'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Selector de Tipo (Ingreso/Egreso)
              DropdownButtonFormField<TipoMovimiento>(
                value: _tipoSeleccionado,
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
                        Icon(Icons.arrow_upward, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Ingreso'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: TipoMovimiento.egreso,
                    child: Row(
                      children: [
                        Icon(Icons.arrow_downward, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Egreso'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _tipoSeleccionado = value!;
                    // Cambiar categoría por defecto según el tipo
                    _categoriaSeleccionada =
                        _tipoSeleccionado == TipoMovimiento.ingreso
                            ? CategoriaGasto.sueldo
                            : CategoriaGasto.gastos;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Selector de Categoría (dinámico según tipo)
              DropdownButtonFormField<CategoriaGasto>(
                value: _categoriaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Categoría *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items:
                    _obtenerCategoriasPorTipo().map((categoria) {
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
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese una descripción';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Presupuesto (opcional)
              TextFormField(
                controller: _presupuestoController,
                decoration: const InputDecoration(
                  labelText: 'Presupuesto (opcional)',
                  hintText: 'Dinero estimado',
                  prefixText: 'S/ ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.receipt),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (double.tryParse(value) == null) {
                      return 'Ingrese un monto válido';
                    }
                    if (double.parse(value) <= 0) {
                      return 'El presupuesto debe ser mayor a 0';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Monto Real
              TextFormField(
                controller: _montoController,
                decoration: const InputDecoration(
                  labelText: 'Monto Real *',
                  hintText: 'Dinero real usado',
                  prefixText: 'S/ ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese el monto real';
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
              // Fecha de Vencimiento (solo para egresos)
              if (_tipoSeleccionado == TipoMovimiento.egreso)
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
        ElevatedButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
