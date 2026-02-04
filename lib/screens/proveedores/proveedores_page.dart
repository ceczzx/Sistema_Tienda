import 'package:flutter/material.dart';
import '../../models/proveedor.dart';
import '../../services/finanzas_service.dart';
import '../../widgets/proveedores/agregar_proveedor_dialog.dart';
import 'widgets/resumen_proveedores.dart';
import 'widgets/filtros_proveedores.dart';
import 'widgets/lista_proveedores.dart';
import 'widgets/dialogo_pagar_proveedor.dart';

/// Pantalla principal para gestionar proveedores y sus pagos
///
/// Funcionalidades:
/// - Listado de proveedores con filtros (todos, urgentes, pendientes, pagados)
/// - Agregar nuevos proveedores
/// - Marcar pagos como realizados
/// - Alertas de pagos urgentes o vencidos
/// - Resumen de total pendiente
class ProveedoresPage extends StatefulWidget {
  const ProveedoresPage({super.key});

  @override
  State<ProveedoresPage> createState() => _ProveedoresPageState();
}

class _ProveedoresPageState extends State<ProveedoresPage> {
  final _finanzas = FinanzasService();
  String _filtroSeleccionado = 'todos';

  // ========== GETTERS ==========

  List<Proveedor> get _proveedores => _finanzas.proveedores;

  List<Proveedor> get _proveedoresFiltrados {
    switch (_filtroSeleccionado) {
      case 'urgentes':
        return _proveedores
            .where(
              (p) =>
                  !p.pagado &&
                  (p.urgenciaCalculada == NivelUrgencia.vencido ||
                      p.urgenciaCalculada == NivelUrgencia.urgente),
            )
            .toList();
      case 'pendientes':
        return _proveedores.where((p) => !p.pagado).toList();
      case 'pagados':
        return _proveedores.where((p) => p.pagado).toList();
      default:
        return _proveedores;
    }
  }

  List<Proveedor> get _proveedoresOrdenados {
    final proveedores = _proveedoresFiltrados;
    proveedores.sort((a, b) {
      if (a.pagado != b.pagado) return a.pagado ? 1 : -1;
      return a.urgenciaCalculada.index.compareTo(b.urgenciaCalculada.index);
    });
    return proveedores;
  }

  int get _cantidadUrgentes {
    return _proveedores
        .where(
          (p) =>
              !p.pagado &&
              (p.urgenciaCalculada == NivelUrgencia.vencido ||
                  p.urgenciaCalculada == NivelUrgencia.urgente),
        )
        .length;
  }

  double get _totalPendiente {
    return _proveedores
        .where((p) => !p.pagado)
        .fold(0.0, (sum, p) => sum + p.montoDeuda);
  }

  // ========== MÉTODOS DE NEGOCIO ==========

  void _agregarProveedor() async {
    final proveedor = await showDialog<Proveedor>(
      context: context,
      builder: (context) => const AgregarProveedorDialog(),
    );

    if (proveedor != null) {
      setState(() {
        _finanzas.proveedores.insert(0, proveedor);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Proveedor agregado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _marcarComoPagado(Proveedor proveedor) async {
    final confirmado = await DialogoPagarProveedor.mostrar(context, proveedor);

    if (confirmado) {
      setState(() {
        final index = _finanzas.proveedores.indexOf(proveedor);
        _finanzas.proveedores[index] = proveedor.copyWith(pagado: true);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pago registrado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  // ========== BUILD ==========

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proveedores'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          if (_cantidadUrgentes > 0)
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
                        '$_cantidadUrgentes Urgente${_cantidadUrgentes > 1 ? 's' : ''}',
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
          ResumenProveedores(
            totalPendiente: _totalPendiente,
            cantidadUrgentes: _cantidadUrgentes,
          ),
          const SizedBox(height: 12),
          FiltrosProveedores(
            filtroSeleccionado: _filtroSeleccionado,
            onFiltroChanged: (filtro) {
              setState(() {
                _filtroSeleccionado = filtro;
              });
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListaProveedores(
              proveedores: _proveedoresOrdenados,
              filtroActual: _filtroSeleccionado,
              onPagar: _marcarComoPagado,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarProveedor,
        backgroundColor: Colors.purple,
        icon: const Icon(Icons.add),
        label: const Text('Agregar Proveedor'),
      ),
    );
  }
}
