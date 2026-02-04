import 'package:flutter/material.dart';
import '../../models/ingreso.dart';
import '../../services/finanzas_service.dart';
import 'widgets/resumen_ingresos.dart';
import 'widgets/lista_ingresos.dart';

/// Pantalla de historial y consulta de ingresos
///
/// Funcionalidades:
/// - Visualización de ingresos históricos
/// - Resumen de totales por periodo (hoy, semana, mes)
/// - Desglose por destino (negocio/personal)
///
/// NOTA: Los ingresos se registran en la página de Cierre de Caja,
/// esta página es solo para consulta y seguimiento.
class IngresosPage extends StatefulWidget {
  const IngresosPage({super.key});

  @override
  State<IngresosPage> createState() => _IngresosPageState();
}

class _IngresosPageState extends State<IngresosPage> {
  final _finanzas = FinanzasService();

  // ========== GETTERS ==========

  List<Ingreso> get _ingresos => _finanzas.ingresos;

  // Totales de hoy
  double get _totalHoy {
    final hoy = DateTime.now();
    final hoyInicio = DateTime(hoy.year, hoy.month, hoy.day);
    return _ingresos
        .where((i) => i.fecha.isAfter(hoyInicio))
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  double get _totalHoyNegocio {
    final hoy = DateTime.now();
    final hoyInicio = DateTime(hoy.year, hoy.month, hoy.day);
    return _ingresos
        .where(
          (i) =>
              i.fecha.isAfter(hoyInicio) && i.destino == DestinoIngreso.negocio,
        )
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  double get _totalHoyPersonal {
    final hoy = DateTime.now();
    final hoyInicio = DateTime(hoy.year, hoy.month, hoy.day);
    return _ingresos
        .where(
          (i) =>
              i.fecha.isAfter(hoyInicio) &&
              i.destino == DestinoIngreso.personal,
        )
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  // Totales de la semana
  double get _totalSemana {
    final hoy = DateTime.now();
    final inicioSemana = hoy.subtract(const Duration(days: 7));
    return _ingresos
        .where((i) => i.fecha.isAfter(inicioSemana))
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  double get _totalSemanaNegocio {
    final hoy = DateTime.now();
    final inicioSemana = hoy.subtract(const Duration(days: 7));
    return _ingresos
        .where(
          (i) =>
              i.fecha.isAfter(inicioSemana) &&
              i.destino == DestinoIngreso.negocio,
        )
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  double get _totalSemanaPersonal {
    final hoy = DateTime.now();
    final inicioSemana = hoy.subtract(const Duration(days: 7));
    return _ingresos
        .where(
          (i) =>
              i.fecha.isAfter(inicioSemana) &&
              i.destino == DestinoIngreso.personal,
        )
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  // Totales del mes
  double get _totalMes {
    final hoy = DateTime.now();
    return _ingresos
        .where((i) => i.fecha.month == hoy.month && i.fecha.year == hoy.year)
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  double get _totalMesNegocio {
    final hoy = DateTime.now();
    return _ingresos
        .where(
          (i) =>
              i.fecha.month == hoy.month &&
              i.fecha.year == hoy.year &&
              i.destino == DestinoIngreso.negocio,
        )
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  double get _totalMesPersonal {
    final hoy = DateTime.now();
    return _ingresos
        .where(
          (i) =>
              i.fecha.month == hoy.month &&
              i.fecha.year == hoy.year &&
              i.destino == DestinoIngreso.personal,
        )
        .fold(0.0, (sum, i) => sum + i.monto);
  }

  // ========== BUILD ==========

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Ingresos'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          ResumenIngresos(
            totalHoy: _totalHoy,
            totalHoyNegocio: _totalHoyNegocio,
            totalHoyPersonal: _totalHoyPersonal,
            totalSemana: _totalSemana,
            totalSemanaNegocio: _totalSemanaNegocio,
            totalSemanaPersonal: _totalSemanaPersonal,
            totalMes: _totalMes,
            totalMesNegocio: _totalMesNegocio,
            totalMesPersonal: _totalMesPersonal,
          ),
          Expanded(child: ListaIngresos(ingresos: _ingresos)),
        ],
      ),
    );
  }
}
