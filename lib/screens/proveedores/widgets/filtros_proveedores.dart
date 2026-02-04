import 'package:flutter/material.dart';

/// Filtros en forma de chips para categorizar proveedores
class FiltrosProveedores extends StatelessWidget {
  final String filtroSeleccionado;
  final ValueChanged<String> onFiltroChanged;

  const FiltrosProveedores({
    super.key,
    required this.filtroSeleccionado,
    required this.onFiltroChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.purple.shade50,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFiltroChip('Todos', 'todos'),
            const SizedBox(width: 8),
            _buildFiltroChip('Urgentes', 'urgentes'),
            const SizedBox(width: 8),
            _buildFiltroChip('Pendientes', 'pendientes'),
            const SizedBox(width: 8),
            _buildFiltroChip('Pagados', 'pagados'),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltroChip(String label, String valor) {
    final isSelected = filtroSeleccionado == valor;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onFiltroChanged(valor),
      selectedColor: Colors.purple.shade200,
      checkmarkColor: Colors.white,
    );
  }
}
