import 'package:flutter/material.dart';
import '../../models/gasto.dart';

/// Widget para seleccionar la categoría de gasto personal
class CategoriaGastoDropdown extends StatelessWidget {
  final CategoriaGasto categoriaSeleccionada;
  final ValueChanged<CategoriaGasto> onChanged;

  const CategoriaGastoDropdown({
    super.key,
    required this.categoriaSeleccionada,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<CategoriaGasto>(
      value: categoriaSeleccionada,
      decoration: const InputDecoration(
        labelText: 'Categoría',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.category),
      ),
      items:
          CategoriaGasto.values.map((categoria) {
            return DropdownMenuItem(
              value: categoria,
              child: Text(_getNombreCategoria(categoria)),
            );
          }).toList(),
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }

  String _getNombreCategoria(CategoriaGasto categoria) {
    switch (categoria) {
      case CategoriaGasto.sueldo:
        return 'Sueldo';
      case CategoriaGasto.negocio:
        return 'Negocio';
      case CategoriaGasto.otrosIngresos:
        return 'Otros Ingresos';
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
}
