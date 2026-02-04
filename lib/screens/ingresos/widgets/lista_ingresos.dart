import 'package:flutter/material.dart';
import '../../../models/ingreso.dart';
import '../../../widgets/ingresos/ingreso_card.dart';

/// Lista de ingresos con estado vacío
class ListaIngresos extends StatelessWidget {
  final List<Ingreso> ingresos;

  const ListaIngresos({super.key, required this.ingresos});

  @override
  Widget build(BuildContext context) {
    if (ingresos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.attach_money, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No hay ingresos registrados',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              'Los ingresos se registran en Cierre de Caja',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ingresos.length,
      itemBuilder: (context, index) {
        return IngresoCard(ingreso: ingresos[index]);
      },
    );
  }
}
