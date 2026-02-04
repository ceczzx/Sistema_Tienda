import 'package:flutter/material.dart';
import '../../models/ingreso.dart';

/// Widget para mostrar un ingreso en la lista
class IngresoCard extends StatelessWidget {
  final Ingreso ingreso;
  final VoidCallback? onTap;

  const IngresoCard({
    super.key,
    required this.ingreso,
    this.onTap,
  });

  IconData _getTipoIcon() {
    switch (ingreso.tipo) {
      case TipoIngreso.ventaDiaria:
        return Icons.shopping_cart;
      case TipoIngreso.ventaEspecial:
        return Icons.star;
      case TipoIngreso.otro:
        return Icons.more_horiz;
    }
  }

  Color _getTipoColor() {
    switch (ingreso.tipo) {
      case TipoIngreso.ventaDiaria:
        return Colors.green;
      case TipoIngreso.ventaEspecial:
        return Colors.orange;
      case TipoIngreso.otro:
        return Colors.blue;
    }
  }

  String _formatFecha() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final ingresoDate = DateTime(
      ingreso.fecha.year,
      ingreso.fecha.month,
      ingreso.fecha.day,
    );

    if (ingresoDate == today) {
      return 'Hoy ${ingreso.fecha.hour.toString().padLeft(2, '0')}:${ingreso.fecha.minute.toString().padLeft(2, '0')}';
    } else if (ingresoDate == today.subtract(const Duration(days: 1))) {
      return 'Ayer';
    } else {
      return '${ingreso.fecha.day}/${ingreso.fecha.month}/${ingreso.fecha.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _getTipoColor(),
          child: Icon(_getTipoIcon(), color: Colors.white),
        ),
        title: Row(
          children: [
            Text(
              'S/ ${ingreso.monto.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: ingreso.destino == DestinoIngreso.negocio
                    ? Colors.blue.shade100
                    : Colors.purple.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                ingreso.destino == DestinoIngreso.negocio
                    ? 'Negocio'
                    : 'Personal',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: ingreso.destino == DestinoIngreso.negocio
                      ? Colors.blue.shade700
                      : Colors.purple.shade700,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_formatFecha()),
            if (ingreso.descripcion != null && ingreso.descripcion!.isNotEmpty)
              Text(
                ingreso.descripcion!,
                style: const TextStyle(fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: Icon(
          _getTipoIcon(),
          color: _getTipoColor().withOpacity(0.3),
          size: 40,
        ),
      ),
    );
  }
}
