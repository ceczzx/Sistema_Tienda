import 'package:flutter/material.dart';
import '../../../models/proveedor.dart';

/// Diálogo de confirmación para pagar a un proveedor
class DialogoPagarProveedor {
  static Future<bool> mostrar(BuildContext context, Proveedor proveedor) async {
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Confirmar Pago'),
                content: Text(
                  '¿Confirmas que pagaste S/ ${proveedor.montoDeuda.toStringAsFixed(2)} a ${proveedor.nombre}?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Confirmar'),
                  ),
                ],
              ),
        ) ??
        false;
  }
}
