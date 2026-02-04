import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'boton_ingreso_rapido.dart';
import 'dialogo_detalle_salida.dart';

/// Vista para registrar salidas (Proveedores, Gastos Operativos, Retiros)
class VistaSalidas extends StatelessWidget {
  final double pagoProveedores;
  final double gastosOperativos;
  final double retiroDuenio;
  final Function(double) onPagoProveedoresChanged;
  final Function(double) onGastosOperativosChanged;
  final Function(double) onRetiroDuenioChanged;
  final VoidCallback onGuardar;
  final VoidCallback onCancelar;
  final NumberFormat formatoMoneda;

  const VistaSalidas({
    super.key,
    required this.pagoProveedores,
    required this.gastosOperativos,
    required this.retiroDuenio,
    required this.onPagoProveedoresChanged,
    required this.onGastosOperativosChanged,
    required this.onRetiroDuenioChanged,
    required this.onGuardar,
    required this.onCancelar,
    required this.formatoMoneda,
  });

  double get _totalSalidas => pagoProveedores + gastosOperativos + retiroDuenio;

  Future<void> _mostrarDialogoDetalle(
    BuildContext context, {
    required String titulo,
    required IconData icono,
    required Color color,
    required String subtitulo,
    required double valorInicial,
    required Function(double) onCambiar,
  }) async {
    final resultado = await showDialog<double>(
      context: context,
      builder:
          (context) => DialogoDetalleSalida(
            titulo: titulo,
            icono: icono,
            color: color,
            subtitulo: subtitulo,
            montoInicial: valorInicial,
            formatoMoneda: formatoMoneda,
          ),
    );

    if (resultado != null) {
      onCambiar(resultado);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '📤 Registrar Salidas',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Dinero que salió de la caja (aunque no tengas ingresos aún)',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),

          // 1. Pago a Proveedores (RECUPERABLE - Inversión)
          BotonIngresoRapido(
            titulo: 'Pago a Proveedores',
            icono: Icons.local_shipping,
            color: Colors.blue,
            monto: pagoProveedores,
            onTap:
                () => _mostrarDialogoDetalle(
                  context,
                  titulo: 'Pago a Proveedores',
                  icono: Icons.local_shipping,
                  color: Colors.blue,
                  subtitulo: '💡 Recuperable (se convierte en productos)',
                  valorInicial: pagoProveedores,
                  onCambiar: onPagoProveedoresChanged,
                ),
            formatoMoneda: formatoMoneda,
            esGasto: true,
            subtitulo: '💡 Recuperable (se convierte en productos)',
          ),
          const SizedBox(height: 12),

          // 2. Gastos Operativos (NO RECUPERABLE)
          BotonIngresoRapido(
            titulo: 'Gastos Operativos',
            icono: Icons.receipt_long,
            color: Colors.orange,
            monto: gastosOperativos,
            onTap:
                () => _mostrarDialogoDetalle(
                  context,
                  titulo: 'Gastos Operativos',
                  icono: Icons.receipt_long,
                  color: Colors.orange,
                  subtitulo: '⚠️ No recuperable (luz, agua, alquiler)',
                  valorInicial: gastosOperativos,
                  onCambiar: onGastosOperativosChanged,
                ),
            formatoMoneda: formatoMoneda,
            esGasto: true,
            subtitulo: '⚠️ No recuperable (luz, agua, alquiler)',
          ),
          const SizedBox(height: 12),

          // 3. Retiro Personal (NO RECUPERABLE)
          BotonIngresoRapido(
            titulo: 'Retiro Personal',
            icono: Icons.person_outline,
            color: Colors.purple,
            monto: retiroDuenio,
            onTap:
                () => _mostrarDialogoDetalle(
                  context,
                  titulo: 'Retiro Personal',
                  icono: Icons.person_outline,
                  color: Colors.purple,
                  subtitulo: '💰 Uso personal del dueño',
                  valorInicial: retiroDuenio,
                  onCambiar: onRetiroDuenioChanged,
                ),
            formatoMoneda: formatoMoneda,
            esGasto: true,
            subtitulo: '💰 Uso personal del dueño',
          ),

          const SizedBox(height: 24),

          if (_totalSalidas > 0)
            Card(
              color: Colors.red.shade50,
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
                      formatoMoneda.format(_totalSalidas),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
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
                    backgroundColor: Colors.red,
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
