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
      case CategoriaGasto.sueldo:
        return Icons.attach_money;
      case CategoriaGasto.negocio:
        return Icons.store;
      case CategoriaGasto.otrosIngresos:
        return Icons.monetization_on;
      case CategoriaGasto.gastos:
        return Icons.shopping_cart;
      case CategoriaGasto.inversion:
        return Icons.trending_up;
      case CategoriaGasto.deudas:
        return Icons.account_balance;
      case CategoriaGasto.servicios:
        return Icons.home_repair_service;
      case CategoriaGasto.ahorros:
        return Icons.savings;
    }
  }

  Color _getCategoriaColor() {
    switch (gasto.categoria) {
      case CategoriaGasto.sueldo:
        return Colors.green;
      case CategoriaGasto.negocio:
        return Colors.teal;
      case CategoriaGasto.otrosIngresos:
        return Colors.lightGreen;
      case CategoriaGasto.gastos:
        return Colors.orange;
      case CategoriaGasto.inversion:
        return Colors.purple;
      case CategoriaGasto.deudas:
        return Colors.red;
      case CategoriaGasto.servicios:
        return Colors.blue;
      case CategoriaGasto.ahorros:
        return Colors.indigo;
    }
  }

  String _getCategoriaNombre() {
    switch (gasto.categoria) {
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
