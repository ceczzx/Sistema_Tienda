import 'package:flutter/material.dart';

/// Widget para seleccionar la fecha de vencimiento
class FechaVencimientoSelector extends StatelessWidget {
  final DateTime? fechaSeleccionada;
  final ValueChanged<DateTime?> onFechaChanged;

  const FechaVencimientoSelector({
    super.key,
    required this.fechaSeleccionada,
    required this.onFechaChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('Fecha de vencimiento'),
      subtitle: Text(
        fechaSeleccionada == null
            ? 'Selecciona una fecha'
            : '${fechaSeleccionada!.day}/${fechaSeleccionada!.month}/${fechaSeleccionada!.year}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (fechaSeleccionada != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => onFechaChanged(null),
            ),
          IconButton(
            icon: Icon(
              Icons.calendar_today,
              color: fechaSeleccionada == null ? Colors.orange : Colors.indigo,
            ),
            onPressed: () => _seleccionarFecha(context),
          ),
        ],
      ),
      tileColor: fechaSeleccionada == null ? Colors.orange.shade50 : null,
    );
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (fecha != null) {
      onFechaChanged(fecha);
    }
  }
}
