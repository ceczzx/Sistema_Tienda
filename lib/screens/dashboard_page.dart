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
      body: FutureBuilder<DashboardData>(
        future: _cargarDatos(finanzas),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data!;

          return SingleChildScrollView(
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

                // Título de pendientes de pago (sin ingresos por ahora)
                const Text(
                  'Estado Actual',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 24),

                // Pendientes de pago
                const Text(
                  'Pendientes de Pago',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Proveedores\n(Reposición)',
                        value:
                            'S/ ${data.proveedoresPendientes.toStringAsFixed(2)}',
                        color: Colors.orange,
                        icon: Icons.people,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        title: 'Gastos\n(Servicios)',
                        value: 'S/ ${data.gastosPendientes.toStringAsFixed(2)}',
                        color: Colors.red,
                        icon: Icons.receipt,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Alertas
                if (data.proveedoresUrgentes > 0 ||
                    data.gastosVencidos > 0) ...[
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
                        if (data.proveedoresUrgentes > 0)
                          Text(
                            '⚠️ ${data.proveedoresUrgentes} proveedor${data.proveedoresUrgentes > 1 ? 'es' : ''} urgente${data.proveedoresUrgentes > 1 ? 's' : ''}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        if (data.gastosVencidos > 0)
                          Text(
                            '⚠️ ${data.gastosVencidos} gasto${data.gastosVencidos > 1 ? 's' : ''} vencido${data.gastosVencidos > 1 ? 's' : ''}',
                            style: const TextStyle(fontSize: 14),
                          ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Total de deudas pendientes
                const Text(
                  'Total de Deudas Pendientes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                Card(
                  elevation: 3,
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: Colors.red,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Total por Pagar',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'S/ ${data.totalDeudas.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<DashboardData> _cargarDatos(FinanzasService finanzas) async {
    final proveedoresPendientes = await finanzas.getProveedoresPendientes();
    final gastosPendientes = await finanzas.getGastosPendientes();
    final proveedoresUrgentes = await finanzas.getProveedoresUrgentes();
    final gastosVencidos = await finanzas.getGastosVencidos();
    final totalDeudas = await finanzas.getTotalDeudasPendientes();

    return DashboardData(
      proveedoresPendientes: proveedoresPendientes,
      gastosPendientes: gastosPendientes,
      proveedoresUrgentes: proveedoresUrgentes,
      gastosVencidos: gastosVencidos,
      totalDeudas: totalDeudas,
    );
  }
}

class DashboardData {
  final double proveedoresPendientes;
  final double gastosPendientes;
  final int proveedoresUrgentes;
  final int gastosVencidos;
  final double totalDeudas;

  DashboardData({
    required this.proveedoresPendientes,
    required this.gastosPendientes,
    required this.proveedoresUrgentes,
    required this.gastosVencidos,
    required this.totalDeudas,
  });
}
