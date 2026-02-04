import 'package:flutter/material.dart';
import '../../../models/gasto.dart';

/// Diálogo para confirmar pago de gasto
class DialogoPagarGasto {
  static Future<bool?> mostrar(BuildContext context, Gasto gasto) {
    return showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirmar Pago'),
            content: Text(
              '¿Confirmas que pagaste S/ ${gasto.monto.toStringAsFixed(2)} por ${gasto.descripcion}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Confirmar'),
              ),
            ],
          ),
    );
  }
}
