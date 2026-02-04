import 'package:flutter/material.dart';

/// Filtros para categorizar gastos
class FiltrosGastos extends StatelessWidget {
  final String filtroSeleccionado;
  final Function(String) onFiltroChanged;

  const FiltrosGastos({
    super.key,
    required this.filtroSeleccionado,
    required this.onFiltroChanged,
  });

  Widget _buildFiltroChip(String label, String valor) {
    final isSelected = filtroSeleccionado == valor;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onFiltroChanged(valor),
      selectedColor: Colors.orange.shade200,
      checkmarkColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.orange.shade50,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFiltroChip('Todos', 'todos'),
            const SizedBox(width: 8),
            _buildFiltroChip('Vencidos', 'vencidos'),
            const SizedBox(width: 8),
            _buildFiltroChip('Pendientes', 'pendientes'),
            const SizedBox(width: 8),
            _buildFiltroChip('Pagados', 'pagados'),
          ],
        ),
      ),
    );
  }
}
