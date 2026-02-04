import 'package:flutter/material.dart';
import '../widgets/stat_card.dart';
import '../services/finanzas_service.dart';

/// Pantalla principal: Resumen Financiero del Negocio
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final finanzas = FinanzasService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen Financiero'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título del día
            Text(
              'Resumen de Hoy',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            // GANANCIA NETA DEL DÍA (lo más importante)
            Card(
              elevation: 6,
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.trending_up, color: Colors.green, size: 28),
                        SizedBox(width: 8),
                        Text(
                          'Ganancia Neta del Día',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'S/ ${finanzas.getGananciaNetaHoy().toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Caja - Gastos - Reposición',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Desglose del día
            const Text(
              'Desglose de Hoy',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Caja del Día',
                    value: 'S/ ${finanzas.getIngresosHoy().toStringAsFixed(2)}',
                    color: Colors.blue,
                    icon: Icons.attach_money,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    'Negocio',
                    'S/ ${finanzas.getIngresosNegocio(desde: finanzas.inicioDia(DateTime.now())).toStringAsFixed(2)}',
                    Colors.blue.shade700,
                    Icons.store,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoCard(
                    'Personal',
                    'S/ ${finanzas.getIngresosPersonal(desde: finanzas.inicioDia(DateTime.now())).toStringAsFixed(2)}',
                    Colors.purple.shade700,
                    Icons.person,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Pendientes de pago
            const Text(
              'Pendientes de Pago',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Proveedores\n(Reposición)',
                    value: 'S/ ${finanzas.getProveedoresPendientes().toStringAsFixed(2)}',
                    color: Colors.orange,
                    icon: Icons.people,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    title: 'Gastos\n(Servicios)',
                    value: 'S/ ${finanzas.getGastosPendientes().toStringAsFixed(2)}',
                    color: Colors.red,
                    icon: Icons.receipt,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Alertas
            if (finanzas.getProveedoresUrgentes() > 0 ||
                finanzas.getGastosVencidos() > 0) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'Alertas Urgentes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (finanzas.getProveedoresUrgentes() > 0)
                      Text(
                        '⚠️ ${finanzas.getProveedoresUrgentes()} proveedor${finanzas.getProveedoresUrgentes() > 1 ? 'es' : ''} urgente${finanzas.getProveedoresUrgentes() > 1 ? 's' : ''}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    if (finanzas.getGastosVencidos() > 0)
                      Text(
                        '⚠️ ${finanzas.getGastosVencidos()} gasto${finanzas.getGastosVencidos() > 1 ? 's' : ''} vencido${finanzas.getGastosVencidos() > 1 ? 's' : ''}',
                        style: const TextStyle(fontSize: 14),
                      ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Disponible
            const Text(
              'Disponible después de pagar pendientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildDisponibleCard(
                    'Para Negocio',
                    finanzas.getDisponibleNegocio(desde: finanzas.inicioMesActual()),
                    Colors.blue,
                    Icons.store,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildDisponibleCard(
                    'Para Ti',
                    finanzas.getDisponiblePersonal(desde: finanzas.inicioMesActual()),
                    Colors.purple,
                    Icons.account_balance_wallet,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisponibleCard(
    String title,
    double monto,
    Color color,
    IconData icon,
  ) {
    final esPositivo = monto >= 0;
    return Card(
      elevation: 3,
      color: esPositivo ? color.withOpacity(0.1) : Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              color: esPositivo ? color : Colors.red,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'S/ ${monto.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: esPositivo ? color : Colors.red,
              ),
            ),
            if (!esPositivo)
              const Text(
                'Debes dinero',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
