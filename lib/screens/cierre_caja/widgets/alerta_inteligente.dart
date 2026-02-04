import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Alerta inteligente que distingue entre gastos recuperables y no recuperables
class AlertaInteligente extends StatelessWidget {
  final double totalPagoProveedoresHoy;
  final double balanceReal;
  final double gastosNoRecuperables;
  final NumberFormat formatoMoneda;

  const AlertaInteligente({
    super.key,
    required this.totalPagoProveedoresHoy,
    required this.balanceReal,
    required this.gastosNoRecuperables,
    required this.formatoMoneda,
  });

  @override
  Widget build(BuildContext context) {
    final esInversionRecuperable = totalPagoProveedoresHoy > 0;
    final colorAlerta = esInversionRecuperable ? Colors.orange : Colors.red;
    final iconoAlerta =
        esInversionRecuperable ? Icons.info_outline : Icons.warning;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      child: Card(
        color: colorAlerta.withOpacity(0.1),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorAlerta, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(iconoAlerta, color: colorAlerta, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      esInversionRecuperable
                          ? '💡 Balance Negativo - Pero Tranquilo'
                          : '⚠️ Balance Negativo - Atención',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colorAlerta,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (esInversionRecuperable) ...[
                Text(
                  '✅ ${formatoMoneda.format(totalPagoProveedoresHoy)} fueron para comprar mercadería',
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
                Text(
                  '📦 Este dinero SE RECUPERARÁ cuando vendas los productos',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Balance Real: ${formatoMoneda.format(balanceReal)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: balanceReal >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ] else ...[
                Text(
                  '❌ Gastos no recuperables: ${formatoMoneda.format(gastosNoRecuperables)}',
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 8),
                const Text(
                  '💡 Recomendación: Evita más gastos hoy',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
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
