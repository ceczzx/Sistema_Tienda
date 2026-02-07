import 'package:flutter/material.dart';

/// Widget para seleccionar el tipo de gasto (personal o proveedor)
class TipoGastoSelector extends StatelessWidget {
  final String tipoGastoSeleccionado;
  final ValueChanged<String> onChanged;

  const TipoGastoSelector({
    super.key,
    required this.tipoGastoSeleccionado,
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
              'Tipo de gasto',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Gasto Personal'),
                    value: 'personal',
                    groupValue: tipoGastoSeleccionado,
                    onChanged: (value) => onChanged(value!),
                    activeColor: Colors.indigo,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Proveedor'),
                    value: 'proveedor',
                    groupValue: tipoGastoSeleccionado,
                    onChanged: (value) => onChanged(value!),
                    activeColor: Colors.indigo,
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
