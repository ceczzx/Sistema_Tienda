import 'package:flutter/material.dart';
import '../../../models/gasto.dart';
import '../../../widgets/gastos/gasto_card.dart';

/// Lista de gastos con estado vacío
class ListaGastos extends StatelessWidget {
  final List<Gasto> gastos;
  final String filtroActual;
  final Function(Gasto) onPagar;

  const ListaGastos({
    super.key,
    required this.gastos,
    required this.filtroActual,
    required this.onPagar,
  });

  @override
  Widget build(BuildContext context) {
    if (gastos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              filtroActual == 'todos'
                  ? 'No hay gastos registrados'
                  : 'No hay gastos en esta categoría',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gastos.length,
      itemBuilder: (context, index) {
        final gasto = gastos[index];
        return GastoCard(
          gasto: gasto,
          onPagar: gasto.pagado ? null : () => onPagar(gasto),
        );
      },
    );
  }
}
