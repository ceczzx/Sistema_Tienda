import 'package:flutter/material.dart';
import '../../../models/proveedor.dart';
import '../../../widgets/proveedores/proveedor_card.dart';

/// Lista de proveedores con estado vacío
class ListaProveedores extends StatelessWidget {
  final List<Proveedor> proveedores;
  final String filtroActual;
  final void Function(Proveedor) onPagar;

  const ListaProveedores({
    super.key,
    required this.proveedores,
    required this.filtroActual,
    required this.onPagar,
  });

  @override
  Widget build(BuildContext context) {
    if (proveedores.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              filtroActual == 'todos'
                  ? 'No hay proveedores registrados'
                  : 'No hay proveedores en esta categoría',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: proveedores.length,
      itemBuilder: (context, index) {
        final proveedor = proveedores[index];
        return ProveedorCard(
          proveedor: proveedor,
          onPagar: proveedor.pagado ? null : () => onPagar(proveedor),
        );
      },
    );
  }
}
