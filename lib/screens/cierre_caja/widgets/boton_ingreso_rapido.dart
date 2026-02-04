import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Botón para ingresar montos rápidamente
class BotonIngresoRapido extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Color color;
  final double monto;
  final VoidCallback onTap;
  final NumberFormat formatoMoneda;
  final bool esGasto;
  final String? subtitulo;

  const BotonIngresoRapido({
    super.key,
    required this.titulo,
    required this.icono,
    required this.color,
    required this.monto,
    required this.onTap,
    required this.formatoMoneda,
    this.esGasto = false,
    this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    final tieneValor = monto > 0;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: tieneValor ? color.withOpacity(0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: tieneValor ? color : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tieneValor ? color : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: tieneValor ? Colors.black87 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (subtitulo != null)
                    Text(
                      subtitulo!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  if (subtitulo != null) const SizedBox(height: 4),
                  Text(
                    tieneValor
                        ? formatoMoneda.format(monto)
                        : 'Toca para ingresar',
                    style: TextStyle(
                      fontSize: tieneValor ? 20 : 14,
                      fontWeight:
                          tieneValor ? FontWeight.bold : FontWeight.normal,
                      color: tieneValor ? color : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              tieneValor ? Icons.edit : Icons.add_circle_outline,
              color: tieneValor ? color : Colors.grey.shade400,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
