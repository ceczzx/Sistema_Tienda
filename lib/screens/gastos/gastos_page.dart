import 'package:flutter/material.dart';
import '../../models/gasto.dart';
import '../../widgets/gastos/agregar_gasto_dialog.dart';
import '../../services/finanzas_service.dart';
import 'widgets/resumen_gastos.dart';
import 'widgets/filtros_gastos.dart';
import 'widgets/lista_gastos.dart';
import 'widgets/dialogo_pagar_gasto.dart';

/// Pantalla principal para gestionar gastos personales y del negocio
class GastosPage extends StatefulWidget {
  const GastosPage({super.key});

  @override
  State<GastosPage> createState() => _GastosPageState();
}

class _GastosPageState extends State<GastosPage> {
  final _finanzas = FinanzasService();
  String _filtroSeleccionado = 'todos'; // todos, vencidos, pendientes, pagados

  // Getters para datos
  List<Gasto> get _gastos => _finanzas.gastos;

  List<Gasto> get _gastosFiltrados {
    switch (_filtroSeleccionado) {
      case 'vencidos':
        return _gastos.where((g) => g.estaVencido && !g.pagado).toList();
      case 'pendientes':
        return _gastos.where((g) => !g.pagado).toList();
      case 'pagados':
        return _gastos.where((g) => g.pagado).toList();
      default:
        return _gastos;
    }
  }

  List<Gasto> get _gastosOrdenados {
    final gastos = _gastosFiltrados;
    gastos.sort((a, b) {
      if (a.pagado != b.pagado) return a.pagado ? 1 : -1;
      if (a.estaVencido != b.estaVencido) return a.estaVencido ? -1 : 1;
      if (a.porVencer != b.porVencer) return a.porVencer ? -1 : 1;
      return b.fecha.compareTo(a.fecha);
    });
    return gastos;
  }

  int get _cantidadVencidos {
    return _gastos.where((g) => g.estaVencido && !g.pagado).length;
  }

  int get _cantidadPorVencer {
    return _gastos.where((g) => g.porVencer && !g.pagado).length;
  }

  double get _totalPendiente {
    return _gastos.where((g) => !g.pagado).fold(0.0, (sum, g) => sum + g.monto);
  }

  // Acciones
  void _agregarGasto() async {
    final gasto = await showDialog<Gasto>(
      context: context,
      builder: (context) => const AgregarGastoDialog(),
    );

    if (gasto != null) {
      setState(() {
        _finanzas.gastos.insert(0, gasto);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gasto registrado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _marcarComoPagado(Gasto gasto) async {
    final confirmar = await DialogoPagarGasto.mostrar(context, gasto);

    if (confirmar == true && mounted) {
      setState(() {
        final index = _finanzas.gastos.indexOf(gasto);
        _finanzas.gastos[index] = gasto.copyWith(pagado: true);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pago registrado correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Gastos'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          if (_cantidadVencidos > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '$_cantidadVencidos Vencido${_cantidadVencidos > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Resumen
          ResumenGastos(
            totalPendiente: _totalPendiente,
            cantidadPorVencer: _cantidadPorVencer,
          ),

          // Filtros
          FiltrosGastos(
            filtroSeleccionado: _filtroSeleccionado,
            onFiltroChanged: (valor) {
              setState(() {
                _filtroSeleccionado = valor;
              });
            },
          ),

          // Lista de gastos
          Expanded(
            child: ListaGastos(
              gastos: _gastosOrdenados,
              filtroActual: _filtroSeleccionado,
              onPagar: _marcarComoPagado,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarGasto,
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.add),
        label: const Text('Agregar Gasto'),
      ),
    );
  }
}
