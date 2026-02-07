import 'package:flutter/material.dart';
import '../../models/proveedor.dart';
import '../../services/proveedor_service.dart';
import '../../repositories/proveedor_repository.dart';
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
  final _proveedorService = ProveedorService.defaultInstance();
  String _filtroSeleccionado = 'todos';

  // ========== MÉTODOS PARA CARGAR DATOS ==========

  Future<List<Proveedor>> _cargarProveedores() async {
    final proveedores = await _proveedorService.obtenerTodos();

    // Aplicar filtro
    List<Proveedor> proveedoresFiltrados;
    switch (_filtroSeleccionado) {
      case 'urgentes':
        proveedoresFiltrados =
            proveedores
                .where(
                  (p) =>
                      !p.pagado &&
                      (p.urgenciaCalculada == NivelUrgencia.vencido ||
                          p.urgenciaCalculada == NivelUrgencia.urgente),
                )
                .toList();
        break;
      case 'pendientes':
        proveedoresFiltrados = proveedores.where((p) => !p.pagado).toList();
        break;
      case 'pagados':
        proveedoresFiltrados = proveedores.where((p) => p.pagado).toList();
        break;
      default:
        proveedoresFiltrados = proveedores;
    }

    // Ordenar por urgencia
    proveedoresFiltrados.sort((a, b) {
      if (a.pagado != b.pagado) return a.pagado ? 1 : -1;

      final urgenciaOrden = {
        NivelUrgencia.vencido: 0,
        NivelUrgencia.urgente: 1,
        NivelUrgencia.alta: 2,
        NivelUrgencia.media: 3,
        NivelUrgencia.normal: 4,
        NivelUrgencia.proximo: 5,
      };

      final ordenA = urgenciaOrden[a.urgenciaCalculada] ?? 999;
      final ordenB = urgenciaOrden[b.urgenciaCalculada] ?? 999;

      if (ordenA != ordenB) return ordenA.compareTo(ordenB);

      return b.fechaCompra.compareTo(a.fechaCompra);
    });

    return proveedoresFiltrados;
  }

  Future<ProveedoresResumen> _cargarResumen() async {
    final proveedores = await _proveedorService.obtenerTodos();
    final totalPendiente = proveedores
        .where((p) => !p.pagado)
        .fold(0.0, (sum, p) => sum + p.montoDeuda);
    final cantidadUrgentes =
        proveedores
            .where(
              (p) =>
                  !p.pagado &&
                  (p.urgenciaCalculada == NivelUrgencia.vencido ||
                      p.urgenciaCalculada == NivelUrgencia.urgente),
            )
            .length;

    return ProveedoresResumen(
      totalPendiente: totalPendiente,
      cantidadUrgentes: cantidadUrgentes,
      totalProveedores: proveedores.length,
    );
  }

  // ========== MÉTODOS DE NEGOCIO ==========

  void _agregarProveedor() async {
    final proveedor = await showDialog<Proveedor>(
      context: context,
      builder: (context) => const AgregarProveedorDialog(),
    );

    if (proveedor != null) {
      // Agregar usando el repositorio
      await ProveedorRepository().agregar(proveedor);

      setState(() {
        // Forzar recarga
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
      // Actualizar usando el repositorio
      final proveedorActualizado = proveedor.copyWith(pagado: true);
      await ProveedorRepository().actualizar(proveedorActualizado);

      setState(() {
        // Forzar recarga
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
          FutureBuilder<ProveedoresResumen>(
            future: _cargarResumen(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.cantidadUrgentes == 0) {
                return const SizedBox();
              }

              final cantidadUrgentes = snapshot.data!.cantidadUrgentes;

              return Padding(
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
                          '$cantidadUrgentes Urgente${cantidadUrgentes > 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          FutureBuilder<ProveedoresResumen>(
            future: _cargarResumen(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final resumen = snapshot.data!;
              return ResumenProveedores(
                totalPendiente: resumen.totalPendiente,
                cantidadUrgentes: resumen.cantidadUrgentes,
              );
            },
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
            child: FutureBuilder<List<Proveedor>>(
              future: _cargarProveedores(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final proveedores = snapshot.data ?? [];

                return ListaProveedores(
                  proveedores: proveedores,
                  filtroActual: _filtroSeleccionado,
                  onPagar: _marcarComoPagado,
                );
              },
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

class ProveedoresResumen {
  final double totalPendiente;
  final int cantidadUrgentes;
  final int totalProveedores;

  ProveedoresResumen({
    required this.totalPendiente,
    required this.cantidadUrgentes,
    required this.totalProveedores,
  });
}
