import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Widget que muestra un gráfico de barras horizontal
class GraficoBarras extends StatelessWidget {
  final double totalIngresosHoy;
  final double totalPagoProveedoresHoy;
  final double totalGastosOperativosHoy;
  final double totalRetirosHoy;
  final NumberFormat formatoMoneda;

  const GraficoBarras({
    super.key,
    required this.totalIngresosHoy,
    required this.totalPagoProveedoresHoy,
    required this.totalGastosOperativosHoy,
    required this.totalRetirosHoy,
    required this.formatoMoneda,
  });

  @override
  Widget build(BuildContext context) {
    final maxValor = [
      totalIngresosHoy,
      totalPagoProveedoresHoy,
      totalGastosOperativosHoy,
      totalRetirosHoy,
    ].reduce((a, b) => a > b ? a : b);

    if (maxValor == 0) {
      return Container(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Sin movimientos aún',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
        ),
      );
    }

    return Column(
      children: [
        _BarraHorizontal(
          label: 'Ingresos',
          valor: totalIngresosHoy,
          maxValor: maxValor,
          color: Colors.green,
          formato: formatoMoneda,
        ),
        const SizedBox(height: 12),
        _BarraHorizontal(
          label: 'Proveedores',
          valor: totalPagoProveedoresHoy,
          maxValor: maxValor,
          color: Colors.blue,
          formato: formatoMoneda,
        ),
        const SizedBox(height: 12),
        _BarraHorizontal(
          label: 'Gastos Op.',
          valor: totalGastosOperativosHoy,
          maxValor: maxValor,
          color: Colors.orange,
          formato: formatoMoneda,
        ),
        const SizedBox(height: 12),
        _BarraHorizontal(
          label: 'Retiros',
          valor: totalRetirosHoy,
          maxValor: maxValor,
          color: Colors.purple,
          formato: formatoMoneda,
        ),
      ],
    );
  }
}

class _BarraHorizontal extends StatelessWidget {
  final String label;
  final double valor;
  final double maxValor;
  final Color color;
  final NumberFormat formato;

  const _BarraHorizontal({
    required this.label,
    required this.valor,
    required this.maxValor,
    required this.color,
    required this.formato,
  });

  @override
  Widget build(BuildContext context) {
    final porcentaje = maxValor > 0 ? (valor / maxValor) : 0.0;

    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: porcentaje,
                child: Container(
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.7), color],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(
            formato.format(valor),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
