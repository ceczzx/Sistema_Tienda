import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'boton_ingreso_rapido.dart';

/// Vista para registrar ingresos (Efectivo, Yape, Transferencia)
class VistaIngresos extends StatelessWidget {
  final double efectivo;
  final double yape;
  final double transferencia;
  final Function(double) onEfectivoChanged;
  final Function(double) onYapeChanged;
  final Function(double) onTransferenciaChanged;
  final VoidCallback onGuardar;
  final VoidCallback onCancelar;
  final Function({
    required String titulo,
    required IconData icono,
    required Color color,
    required Function(double) onGuardar,
    double valorInicial,
  })
  onMostrarDialogo;
  final NumberFormat formatoMoneda;

  const VistaIngresos({
    super.key,
    required this.efectivo,
    required this.yape,
    required this.transferencia,
    required this.onEfectivoChanged,
    required this.onYapeChanged,
    required this.onTransferenciaChanged,
    required this.onGuardar,
    required this.onCancelar,
    required this.onMostrarDialogo,
    required this.formatoMoneda,
  });

  double get _totalIngresos => efectivo + yape + transferencia;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '💰 Registrar Ingresos',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ingresa el dinero que entró a la caja',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),

          BotonIngresoRapido(
            titulo: 'Efectivo',
            icono: Icons.payments,
            color: Colors.green,
            monto: efectivo,
            onTap:
                () => onMostrarDialogo(
                  titulo: 'Efectivo',
                  icono: Icons.payments,
                  color: Colors.green,
                  valorInicial: efectivo,
                  onGuardar: onEfectivoChanged,
                ),
            formatoMoneda: formatoMoneda,
          ),
          const SizedBox(height: 12),
          BotonIngresoRapido(
            titulo: 'Yape',
            icono: Icons.phone_android,
            color: Colors.purple,
            monto: yape,
            onTap:
                () => onMostrarDialogo(
                  titulo: 'Yape',
                  icono: Icons.phone_android,
                  color: Colors.purple,
                  valorInicial: yape,
                  onGuardar: onYapeChanged,
                ),
            formatoMoneda: formatoMoneda,
          ),
          const SizedBox(height: 12),
          BotonIngresoRapido(
            titulo: 'Transferencia',
            icono: Icons.account_balance,
            color: Colors.blue,
            monto: transferencia,
            onTap:
                () => onMostrarDialogo(
                  titulo: 'Transferencia',
                  icono: Icons.account_balance,
                  color: Colors.blue,
                  valorInicial: transferencia,
                  onGuardar: onTransferenciaChanged,
                ),
            formatoMoneda: formatoMoneda,
          ),

          const SizedBox(height: 24),

          if (_totalIngresos > 0)
            Card(
              color: Colors.green.shade50,
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total a guardar:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      formatoMoneda.format(_totalIngresos),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCancelar,
                  icon: const Icon(Icons.close),
                  label: const Text('Cancelar'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onGuardar,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
