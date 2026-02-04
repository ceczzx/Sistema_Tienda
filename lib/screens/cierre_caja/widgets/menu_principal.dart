import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'boton_accion.dart';
import 'grafico_barras.dart';
import 'alerta_inteligente.dart';

/// Menú principal del cierre de caja
class MenuPrincipal extends StatelessWidget {
  final double totalIngresosHoy;
  final double totalPagoProveedoresHoy;
  final double totalGastosOperativosHoy;
  final double totalRetirosHoy;
  final double balanceDeCaja;
  final double balanceReal;
  final double gastosNoRecuperables;
  final VoidCallback onRegistrarIngresos;
  final VoidCallback onRegistrarSalidas;
  final VoidCallback? onVerResumenFinal;
  final NumberFormat formatoMoneda;

  const MenuPrincipal({
    super.key,
    required this.totalIngresosHoy,
    required this.totalPagoProveedoresHoy,
    required this.totalGastosOperativosHoy,
    required this.totalRetirosHoy,
    required this.balanceDeCaja,
    required this.balanceReal,
    required this.gastosNoRecuperables,
    required this.onRegistrarIngresos,
    required this.onRegistrarSalidas,
    required this.formatoMoneda,
    this.onVerResumenFinal,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Información del día
          Card(
            color: Colors.indigo.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 32,
                    color: Colors.indigo,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat(
                      'EEEE, d MMMM yyyy',
                      'es_ES',
                    ).format(DateTime.now()),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    DateFormat('HH:mm').format(DateTime.now()),
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Balance acumulado del día CON GRÁFICO
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Resumen del Día',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Gráfico de barras
                  GraficoBarras(
                    totalIngresosHoy: totalIngresosHoy,
                    totalPagoProveedoresHoy: totalPagoProveedoresHoy,
                    totalGastosOperativosHoy: totalGastosOperativosHoy,
                    totalRetirosHoy: totalRetirosHoy,
                    formatoMoneda: formatoMoneda,
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Balance de Caja vs Balance Real
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet,
                            color: Colors.blue,
                            size: 28,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Balance Caja',
                            style: TextStyle(fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatoMoneda.format(balanceDeCaja),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color:
                                  balanceDeCaja >= 0
                                      ? Colors.green
                                      : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        height: 50,
                        width: 1,
                        color: Colors.grey.shade300,
                      ),
                      Column(
                        children: [
                          const Icon(
                            Icons.trending_up,
                            color: Colors.indigo,
                            size: 28,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Balance Real',
                            style: TextStyle(fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatoMoneda.format(balanceReal),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color:
                                  balanceReal >= 0 ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ALERTA INTELIGENTE
          if (balanceDeCaja < 0)
            AlertaInteligente(
              totalPagoProveedoresHoy: totalPagoProveedoresHoy,
              balanceReal: balanceReal,
              gastosNoRecuperables: gastosNoRecuperables,
              formatoMoneda: formatoMoneda,
            ),

          const SizedBox(height: 24),

          // Título
          Text(
            '¿Qué deseas registrar?',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.indigo,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          // Botón Registrar Ingresos
          BotonAccion(
            titulo: 'Registrar Ingresos',
            subtitulo: 'Efectivo, Yape, Transferencias del día',
            icono: Icons.attach_money,
            color: Colors.green,
            onTap: onRegistrarIngresos,
          ),

          const SizedBox(height: 12),

          // Botón Registrar Salidas
          BotonAccion(
            titulo: 'Registrar Salidas',
            subtitulo: 'Gastos urgentes o retiros personales',
            icono: Icons.remove_circle,
            color: Colors.red,
            onTap: onRegistrarSalidas,
          ),

          const SizedBox(height: 32),

          // Botón de resumen final
          if (onVerResumenFinal != null)
            ElevatedButton.icon(
              onPressed: onVerResumenFinal,
              icon: const Icon(Icons.summarize),
              label: const Text(
                'Ver Resumen Final (70/30)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
