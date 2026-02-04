import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/cierre_caja.dart';

/// Pantalla de resumen final con cálculos 70/30
class ResumenFinal extends StatelessWidget {
  final CierreCaja? cierreCalculado;
  final double pagoProveedores;
  final double gastosOperativos;
  final double retiros;
  final VoidCallback onNuevoDia;
  final VoidCallback onGuardar;
  final NumberFormat formatoMoneda;

  const ResumenFinal({
    super.key,
    required this.cierreCalculado,
    required this.pagoProveedores,
    required this.gastosOperativos,
    required this.retiros,
    required this.onNuevoDia,
    required this.onGuardar,
    required this.formatoMoneda,
  });

  @override
  Widget build(BuildContext context) {
    if (cierreCalculado == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Resumen Final del Día',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 24),

          // 1. Dinero LÍQUIDO disponible
          _TarjetaResultado(
            titulo: 'Dinero Disponible en Efectivo',
            monto: cierreCalculado!.capitalReinversion,
            color: Colors.green,
            icon: Icons.account_balance_wallet,
            detalles: [
              '💰 Capital de Reinversión (70%): ${formatoMoneda.format(cierreCalculado!.capitalReinversion)}',
              '✅ Disponible ahora para usar',
              '📊 Este es tu dinero líquido',
            ],
            formatoMoneda: formatoMoneda,
          ),

          const SizedBox(height: 16),

          // 2. Dinero INVERTIDO (se recuperará)
          if (pagoProveedores > 0)
            _TarjetaResultado(
              titulo: 'Invertido en Inventario',
              monto: pagoProveedores,
              color: Colors.blue,
              icon: Icons.inventory_2,
              detalles: [
                '📦 Pagado a proveedores: ${formatoMoneda.format(pagoProveedores)}',
                '🔄 Convertido en mercadería',
                '💡 Se recuperará al vender los productos',
                '⚠️ No disponible en efectivo ahora',
              ],
              formatoMoneda: formatoMoneda,
            ),

          if (pagoProveedores > 0) const SizedBox(height: 16),

          // 3. Mi Ganancia del Día (30%)
          _TarjetaResultado(
            titulo: 'Tu Ganancia del Día (30%)',
            monto: cierreCalculado!.utilidadGenerada,
            color: Colors.orange,
            icon: Icons.payments,
            detalles: [
              '💵 Utilidad generada hoy',
              '📊 Usaste en gastos operativos: ${formatoMoneda.format(gastosOperativos)}',
              '👤 Retiraste para uso personal: ${formatoMoneda.format(retiros)}',
              '💡 Total usado: ${formatoMoneda.format(gastosOperativos + retiros)}',
              gastosOperativos + retiros > 0
                  ? '💰 Te quedan: ${formatoMoneda.format(cierreCalculado!.utilidadGenerada - gastosOperativos - retiros)}'
                  : '✅ Ganancia completa disponible',
            ],
            formatoMoneda: formatoMoneda,
          ),

          const SizedBox(height: 16),

          // 4. Gastos que NO generan dinero
          if (gastosOperativos + retiros > 0)
            _TarjetaResultado(
              titulo: 'Gastos sin Retorno',
              monto: gastosOperativos + retiros,
              color: Colors.red,
              icon: Icons.trending_down,
              detalles: [
                '⚡ Gastos Operativos: ${formatoMoneda.format(gastosOperativos)}',
                '👤 Retiros Personales: ${formatoMoneda.format(retiros)}',
                '❌ Este dinero no regresará al negocio',
                gastosOperativos + retiros > cierreCalculado!.utilidadGenerada
                    ? '⚠️ Excediste tu ganancia del 30%'
                    : '✅ Dentro de tu ganancia permitida',
              ],
              formatoMoneda: formatoMoneda,
            ),

          if (gastosOperativos + retiros > 0) const SizedBox(height: 16),

          const SizedBox(height: 32),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onNuevoDia,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Nuevo Día'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onGuardar,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _TarjetaResultado extends StatelessWidget {
  final String titulo;
  final double monto;
  final Color color;
  final IconData icon;
  final List<String> detalles;
  final NumberFormat formatoMoneda;

  const _TarjetaResultado({
    required this.titulo,
    required this.monto,
    required this.color,
    required this.icon,
    required this.detalles,
    required this.formatoMoneda,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.7), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              formatoMoneda.format(monto),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: Colors.white70),
            const SizedBox(height: 8),
            ...detalles.map(
              (detalle) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  detalle,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
