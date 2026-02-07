import 'package:flutter/material.dart';

/// Diálogo para seleccionar el rango de fechas a exportar
class DialogoSeleccionarFechasExportacion extends StatefulWidget {
  const DialogoSeleccionarFechasExportacion({super.key});

  static Future<RangoFechasExportacion?> mostrar(BuildContext context) {
    return showDialog<RangoFechasExportacion>(
      context: context,
      builder: (context) => const DialogoSeleccionarFechasExportacion(),
    );
  }

  @override
  State<DialogoSeleccionarFechasExportacion> createState() =>
      _DialogoSeleccionarFechasExportacionState();
}

class _DialogoSeleccionarFechasExportacionState
    extends State<DialogoSeleccionarFechasExportacion> {
  String _opcionSeleccionada =
      'todo'; // 'todo', 'hoy', 'semana', 'mes', 'personalizado'
  DateTime? _fechaDesde;
  DateTime? _fechaHasta;

  void _seleccionarFechaDesde() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaDesde ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('es', 'ES'),
    );

    if (fecha != null) {
      setState(() {
        _fechaDesde = _inicioDelDia(fecha);
      });
    }
  }

  void _seleccionarFechaHasta() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaHasta ?? DateTime.now(),
      firstDate: _fechaDesde ?? DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('es', 'ES'),
    );

    if (fecha != null) {
      setState(() {
        _fechaHasta = _finDelDia(fecha);
      });
    }
  }

  DateTime _inicioDelDia(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day, 0, 0, 0);
  }

  DateTime _finDelDia(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day, 23, 59, 59);
  }

  void _exportar() {
    RangoFechasExportacion rango;

    switch (_opcionSeleccionada) {
      case 'todo':
        rango = RangoFechasExportacion(fechaDesde: null, fechaHasta: null);
        break;

      case 'hoy':
        final hoy = DateTime.now();
        rango = RangoFechasExportacion(
          fechaDesde: _inicioDelDia(hoy),
          fechaHasta: _finDelDia(hoy),
        );
        break;

      case 'semana':
        final hoy = DateTime.now();
        final hace7Dias = hoy.subtract(const Duration(days: 7));
        rango = RangoFechasExportacion(
          fechaDesde: _inicioDelDia(hace7Dias),
          fechaHasta: _finDelDia(hoy),
        );
        break;

      case 'mes':
        final hoy = DateTime.now();
        final inicioMes = DateTime(hoy.year, hoy.month, 1);
        rango = RangoFechasExportacion(
          fechaDesde: _inicioDelDia(inicioMes),
          fechaHasta: _finDelDia(hoy),
        );
        break;

      case 'personalizado':
        if (_fechaDesde == null && _fechaHasta == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Selecciona al menos una fecha'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }
        rango = RangoFechasExportacion(
          fechaDesde: _fechaDesde,
          fechaHasta: _fechaHasta,
        );
        break;

      default:
        rango = RangoFechasExportacion(fechaDesde: null, fechaHasta: null);
    }

    Navigator.of(context).pop(rango);
  }

  String _formatearFecha(DateTime? fecha) {
    if (fecha == null) return 'No seleccionada';
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.calendar_today, color: Colors.indigo),
          SizedBox(width: 8),
          Text('Seleccionar Período'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Qué datos deseas exportar?',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Opción: Todo
            RadioListTile<String>(
              title: const Text('Todo el historial'),
              subtitle: const Text('Todos los registros'),
              value: 'todo',
              groupValue: _opcionSeleccionada,
              onChanged: (value) {
                setState(() {
                  _opcionSeleccionada = value!;
                });
              },
              activeColor: Colors.indigo,
            ),

            // Opción: Hoy
            RadioListTile<String>(
              title: const Text('Solo hoy'),
              subtitle: Text(_formatearFecha(DateTime.now())),
              value: 'hoy',
              groupValue: _opcionSeleccionada,
              onChanged: (value) {
                setState(() {
                  _opcionSeleccionada = value!;
                });
              },
              activeColor: Colors.indigo,
            ),

            // Opción: Última semana
            RadioListTile<String>(
              title: const Text('Últimos 7 días'),
              subtitle: const Text('Semana actual'),
              value: 'semana',
              groupValue: _opcionSeleccionada,
              onChanged: (value) {
                setState(() {
                  _opcionSeleccionada = value!;
                });
              },
              activeColor: Colors.indigo,
            ),

            // Opción: Este mes
            RadioListTile<String>(
              title: const Text('Este mes'),
              subtitle: Text(
                'Desde ${DateTime.now().month}/${DateTime.now().year}',
              ),
              value: 'mes',
              groupValue: _opcionSeleccionada,
              onChanged: (value) {
                setState(() {
                  _opcionSeleccionada = value!;
                });
              },
              activeColor: Colors.indigo,
            ),

            // Opción: Personalizado
            RadioListTile<String>(
              title: const Text('Rango personalizado'),
              subtitle: const Text('Elige las fechas'),
              value: 'personalizado',
              groupValue: _opcionSeleccionada,
              onChanged: (value) {
                setState(() {
                  _opcionSeleccionada = value!;
                });
              },
              activeColor: Colors.indigo,
            ),

            // Campos de fecha personalizada
            if (_opcionSeleccionada == 'personalizado') ...[
              const Divider(),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Desde'),
                subtitle: Text(_formatearFecha(_fechaDesde)),
                trailing: const Icon(Icons.edit),
                onTap: _seleccionarFechaDesde,
                tileColor: Colors.grey.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Hasta'),
                subtitle: Text(_formatearFecha(_fechaHasta)),
                trailing: const Icon(Icons.edit),
                onTap: _seleccionarFechaHasta,
                tileColor: Colors.grey.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton.icon(
          onPressed: _exportar,
          icon: const Icon(Icons.download),
          label: const Text('Exportar'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

/// Clase para representar el rango de fechas seleccionado
class RangoFechasExportacion {
  final DateTime? fechaDesde;
  final DateTime? fechaHasta;

  RangoFechasExportacion({this.fechaDesde, this.fechaHasta});
}
