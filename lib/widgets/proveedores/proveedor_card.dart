import 'package:flutter/material.dart';
import '../../models/proveedor.dart';

/// Widget para mostrar un proveedor en la lista
class ProveedorCard extends StatelessWidget {
  final Proveedor proveedor;
  final VoidCallback? onTap;
  final VoidCallback? onPagar;

  const ProveedorCard({
    super.key,
    required this.proveedor,
    this.onTap,
    this.onPagar,
  });

  Color _getUrgenciaColor() {
    switch (proveedor.urgenciaCalculada) {
      case NivelUrgencia.vencido:
        return Colors.red;
      case NivelUrgencia.urgente:
        return Colors.orange;
      case NivelUrgencia.alta:
        return Colors.amber;
      case NivelUrgencia.media:
        return Colors.blue;
      case NivelUrgencia.normal:
        return Colors.green;
      case NivelUrgencia.pagado:
        return Colors.grey;
      case NivelUrgencia.proximo:
        throw UnimplementedError();
    }
  }

  String _getUrgenciaTexto() {
    switch (proveedor.urgenciaCalculada) {
      case NivelUrgencia.vencido:
        return 'VENCIDO';
      case NivelUrgencia.urgente:
        return 'URGENTE';
      case NivelUrgencia.alta:
        return 'Alta Prioridad';
      case NivelUrgencia.media:
        return 'Media Prioridad';
      case NivelUrgencia.normal:
        return 'Normal';
      case NivelUrgencia.pagado:
        return 'Pagado';
      case NivelUrgencia.proximo:
        throw UnimplementedError();
    }
  }

  String _getDiasRestantesTexto() {
    if (proveedor.pagado) return 'Completado';
    if (proveedor.diasRestantes == null) return 'Sin fecha límite';

    final dias = proveedor.diasRestantes!;
    if (dias < 0) return 'Vencido hace ${-dias} días';
    if (dias == 0) return 'Vence hoy';
    if (dias == 1) return 'Vence mañana';
    return 'Vence en $dias días';
  }

  @override
  Widget build(BuildContext context) {
    final esInfoSolo = proveedor.montoDeuda == 0 && proveedor.pagado;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation:
          proveedor.urgenciaCalculada == NivelUrgencia.vencido ||
                  proveedor.urgenciaCalculada == NivelUrgencia.urgente
              ? 6
              : 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: esInfoSolo ? Colors.purple.shade200 : _getUrgenciaColor(),
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          proveedor.nombre,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (proveedor.descripcionProducto != null)
                          Text(
                            proveedor.descripcionProducto!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (proveedor.telefono != null)
                          Row(
                            children: [
                              Icon(
                                Icons.phone,
                                size: 14,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                proveedor.telefono!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: esInfoSolo ? Colors.purple : _getUrgenciaColor(),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      esInfoSolo ? 'Registrado' : _getUrgenciaTexto(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (!esInfoSolo) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Deuda',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          'S/ ${proveedor.montoDeuda.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        Text(
                          _getDiasRestantesTexto(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _getUrgenciaColor(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (!proveedor.pagado && onPagar != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onPagar,
                      icon: const Icon(Icons.check),
                      label: const Text('Marcar como Pagado'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
