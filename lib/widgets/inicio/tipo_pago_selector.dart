import 'package:flutter/material.dart';

/// Widget para seleccionar el tipo de pago (al momento o pendiente)
class TipoPagoSelector extends StatelessWidget {
  final String tipoPagoSeleccionado;
  final ValueChanged<String> onChanged;

  const TipoPagoSelector({
    super.key,
    required this.tipoPagoSeleccionado,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Cuándo se pagará?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Pagado al momento'),
                    subtitle: const Text('Ya está completado'),
                    value: 'momento',
                    groupValue: tipoPagoSeleccionado,
                    onChanged: (value) => onChanged(value!),
                    activeColor: Colors.green,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Pendiente'),
                    subtitle: const Text('Se pagará después'),
                    value: 'pendiente',
                    groupValue: tipoPagoSeleccionado,
                    onChanged: (value) => onChanged(value!),
                    activeColor: Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
