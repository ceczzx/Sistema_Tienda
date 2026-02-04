import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/finanzas_service.dart';

/// Pantalla para ver el historial de cierres de caja
class HistorialCierresPage extends StatelessWidget {
  const HistorialCierresPage({super.key});

  @override
  Widget build(BuildContext context) {
    final finanzas = FinanzasService();
    final cierres = finanzas.getCierresCaja();
    final formatoMoneda = NumberFormat.currency(
      symbol: 'S/ ',
      decimalDigits: 2,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Cierres'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body:
          cierres.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox, size: 80, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'No hay cierres registrados',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: cierres.length,
                itemBuilder: (context, index) {
                  final cierre = cierres[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(
                        DateFormat(
                          'EEEE, d MMMM yyyy',
                          'es_ES',
                        ).format(cierre.fecha),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Ingreso Total: ${formatoMoneda.format(cierre.ingresoBrutoTotal)}',
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDetalleItem(
                                '💵 Efectivo',
                                cierre.efectivoTotal,
                                formatoMoneda,
                              ),
                              _buildDetalleItem(
                                '📱 Yape',
                                cierre.montoYape,
                                formatoMoneda,
                              ),
                              _buildDetalleItem(
                                '🏦 Transferencia',
                                cierre.montoTransferencia,
                                formatoMoneda,
                              ),
                              const Divider(height: 24),
                              _buildDetalleItem(
                                '🛒 Gastos Negocio',
                                cierre.gastosNegocio,
                                formatoMoneda,
                              ),
                              _buildDetalleItem(
                                '👤 Retiro Personal',
                                cierre.retiroDuenio,
                                formatoMoneda,
                              ),
                              const Divider(height: 24),
                              _buildDetalleItem(
                                '🏪 Capital Reinversión (70%)',
                                cierre.capitalReinversion,
                                formatoMoneda,
                              ),
                              _buildDetalleItem(
                                '💰 Utilidad (30%)',
                                cierre.utilidadGenerada,
                                formatoMoneda,
                              ),
                              _buildDetalleItem(
                                '💼 Balance Personal',
                                cierre.balancePersonal,
                                formatoMoneda,
                                color:
                                    cierre.excesoRetiro
                                        ? Colors.red
                                        : Colors.green,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
    );
  }

  static Widget _buildDetalleItem(
    String label,
    double valor,
    NumberFormat formato, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          Text(
            formato.format(valor),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
