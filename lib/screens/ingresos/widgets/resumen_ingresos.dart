import 'package:flutter/material.dart';

/// Card pequeño para mostrar desglose negocio/personal
class MiniCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const MiniCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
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
}

/// Card de resumen para periodos (semana, mes)
class ResumenCard extends StatelessWidget {
  final String periodo;
  final double total;
  final double negocio;
  final double personal;
  final Color color;
  final IconData icon;

  const ResumenCard({
    super.key,
    required this.periodo,
    required this.total,
    required this.negocio,
    required this.personal,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  periodo,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'S/ ${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text(
                      'Negocio',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      'S/ ${negocio.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                Container(width: 1, height: 30, color: Colors.grey.shade300),
                Column(
                  children: [
                    const Text(
                      'Personal',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      'S/ ${personal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Sección de resumen completo con totales del día, semana y mes
class ResumenIngresos extends StatelessWidget {
  final double totalHoy;
  final double totalHoyNegocio;
  final double totalHoyPersonal;
  final double totalSemana;
  final double totalSemanaNegocio;
  final double totalSemanaPersonal;
  final double totalMes;
  final double totalMesNegocio;
  final double totalMesPersonal;

  const ResumenIngresos({
    super.key,
    required this.totalHoy,
    required this.totalHoyNegocio,
    required this.totalHoyPersonal,
    required this.totalSemana,
    required this.totalSemanaNegocio,
    required this.totalSemanaPersonal,
    required this.totalMes,
    required this.totalMesNegocio,
    required this.totalMesPersonal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.green.shade50,
      child: Column(
        children: [
          // Total del día
          Card(
            elevation: 4,
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Ganancias de Hoy',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'S/ ${totalHoy.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: MiniCard(
                          title: 'Negocio',
                          value: 'S/ ${totalHoyNegocio.toStringAsFixed(2)}',
                          color: Colors.blue,
                          icon: Icons.store,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MiniCard(
                          title: 'Personal',
                          value: 'S/ ${totalHoyPersonal.toStringAsFixed(2)}',
                          color: Colors.purple,
                          icon: Icons.person,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Esta semana
          ResumenCard(
            periodo: 'Esta Semana',
            total: totalSemana,
            negocio: totalSemanaNegocio,
            personal: totalSemanaPersonal,
            color: Colors.teal,
            icon: Icons.calendar_view_week,
          ),
          const SizedBox(height: 10),
          // Este mes
          ResumenCard(
            periodo: 'Este Mes',
            total: totalMes,
            negocio: totalMesNegocio,
            personal: totalMesPersonal,
            color: Colors.indigo,
            icon: Icons.calendar_month,
          ),
        ],
      ),
    );
  }
}
