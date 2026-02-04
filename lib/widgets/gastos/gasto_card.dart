import 'package:flutter/material.dart';
import '../../models/gasto.dart';

/// Widget para mostrar un gasto en la lista
class GastoCard extends StatelessWidget {
  final Gasto gasto;
  final VoidCallback? onTap;
  final VoidCallback? onPagar;

  const GastoCard({
    super.key,
    required this.gasto,
    this.onTap,
    this.onPagar,
  });

  IconData _getCategoriaIcon() {
    switch (gasto.categoria) {
      case CategoriaGasto.agua:
        return Icons.water_drop;
      case CategoriaGasto.luz:
        return Icons.lightbulb;
      case CategoriaGasto.internet:
        return Icons.wifi;
      case CategoriaGasto.telefono:
        return Icons.phone;
      case CategoriaGasto.alquiler:
        return Icons.home;
      case CategoriaGasto.banco:
        return Icons.account_balance;
      case CategoriaGasto.personal:
        return Icons.person;
      case CategoriaGasto.negocio:
        return Icons.store;
      case CategoriaGasto.otro:
        return Icons.more_horiz;
    }
  }

  Color _getCategoriaColor() {
    switch (gasto.categoria) {
      case CategoriaGasto.agua:
        return Colors.blue;
      case CategoriaGasto.luz:
        return Colors.amber;
      case CategoriaGasto.internet:
        return Colors.purple;
      case CategoriaGasto.telefono:
        return Colors.green;
      case CategoriaGasto.alquiler:
        return Colors.brown;
      case CategoriaGasto.banco:
        return Colors.indigo;
      case CategoriaGasto.personal:
        return Colors.pink;
      case CategoriaGasto.negocio:
        return Colors.teal;
      case CategoriaGasto.otro:
        return Colors.grey;
    }
  }

  String _getCategoriaNombre() {
    switch (gasto.categoria) {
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

  String _getEstadoTexto() {
    if (gasto.pagado) return 'Pagado';
    if (gasto.estaVencido) return 'VENCIDO';
    if (gasto.porVencer) return 'Por vencer';
    return 'Pendiente';
  }

  Color _getEstadoColor() {
    if (gasto.pagado) return Colors.grey;
    if (gasto.estaVencido) return Colors.red;
    if (gasto.porVencer) return Colors.orange;
    return Colors.blue;
  }

  String _getFechaTexto() {
    if (gasto.fechaVencimiento == null) return 'Sin fecha límite';
    
    final dias = gasto.fechaVencimiento!.difference(DateTime.now()).inDays;
    if (gasto.pagado) {
      return 'Completado';
    } else if (dias < 0) {
      return 'Vencido hace ${-dias} días';
    } else if (dias == 0) {
      return 'Vence hoy';
    } else if (dias == 1) {
      return 'Vence mañana';
    } else {
      return 'Vence en $dias días';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: gasto.estaVencido ? 6 : 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: gasto.estaVencido || gasto.porVencer
                ? Border.all(
                    color: _getEstadoColor(),
                    width: 2,
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getCategoriaColor(),
                    child: Icon(_getCategoriaIcon(), color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gasto.descripcion,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _getCategoriaNombre(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getEstadoColor(),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getEstadoTexto(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'S/ ${gasto.monto.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 14,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getFechaTexto(),
                        style: TextStyle(
                          fontSize: 12,
                          color: _getEstadoColor(),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (!gasto.pagado && onPagar != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onPagar,
                    icon: const Icon(Icons.check),
                    label: const Text('Marcar como Pagado'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
