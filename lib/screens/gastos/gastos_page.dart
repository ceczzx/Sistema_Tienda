import 'package:flutter/material.dart';
import '../../models/gasto.dart';
import '../../services/gasto_service.dart';
import '../../services/export_service.dart';
import '../../repositories/gasto_repository.dart';
import '../../widgets/dialogo_seleccionar_fechas_exportacion.dart';
import 'widgets/dialogo_pagar_gasto.dart';

/// Pantalla para visualizar el listado de gastos registrados
class GastosPage extends StatefulWidget {
  const GastosPage({super.key});

  @override
  State<GastosPage> createState() => _GastosPageState();
}

class _GastosPageState extends State<GastosPage> {
  final _gastoService = GastoService.defaultInstance();
  final _exportService = ExportService.defaultInstance();
  String _filtroSeleccionado = 'todos'; // todos, vencidos, pendientes, pagados

  Future<List<Gasto>> _cargarGastos() async {
    final gastos = await _gastoService.obtenerTodos();

    // Aplicar filtro
    List<Gasto> gastosFiltrados;
    switch (_filtroSeleccionado) {
      case 'vencidos':
        gastosFiltrados =
            gastos.where((g) => g.estaVencido && !g.pagado).toList();
        break;
      case 'pendientes':
        gastosFiltrados = gastos.where((g) => !g.pagado).toList();
        break;
      case 'pagados':
        gastosFiltrados = gastos.where((g) => g.pagado).toList();
        break;
      default:
        gastosFiltrados = gastos;
    }

    // Ordenar
    gastosFiltrados.sort((a, b) {
      if (a.pagado != b.pagado) return a.pagado ? 1 : -1;
      if (a.estaVencido != b.estaVencido) return a.estaVencido ? -1 : 1;
      if (a.porVencer != b.porVencer) return a.porVencer ? -1 : 1;
      return b.fecha.compareTo(a.fecha);
    });

    return gastosFiltrados;
  }

  Future<int> _contarVencidos() async {
    final gastos = await _gastoService.obtenerTodos();
    return gastos.where((g) => g.estaVencido && !g.pagado).length;
  }

  void _marcarComoPagado(Gasto gasto) async {
    final confirmar = await DialogoPagarGasto.mostrar(context, gasto);

    if (confirmar == true && mounted) {
      // Actualizar usando el repositorio
      final gastoActualizado = gasto.copyWith(pagado: true);
      await GastoRepository().actualizar(gastoActualizado);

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

  String _getNombreCategoria(CategoriaGasto categoria) {
    switch (categoria) {
      case CategoriaGasto.agua:
        return 'Agua';
      case CategoriaGasto.luz:
        return 'Luz';
      case CategoriaGasto.internet:
        return 'Internet';
      case CategoriaGasto.telefono:
        return 'Teléfono';
      case CategoriaGasto.alquiler:
        return 'Alquiler';
      case CategoriaGasto.banco:
        return 'Banco';
      case CategoriaGasto.personal:
        return 'Personal';
      case CategoriaGasto.negocio:
        return 'Negocio';
      case CategoriaGasto.otro:
        return 'Otro';
    }
  }

  Future<void> _exportarDatos() async {
    // Mostrar diálogo para seleccionar rango de fechas
    final rango = await DialogoSeleccionarFechasExportacion.mostrar(context);

    if (rango == null) return; // Usuario canceló

    try {
      // Mostrar indicador de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Exportar datos con el rango seleccionado
      final mensaje = await _exportService.exportarParaExcel(
        fechaDesde: rango.fechaDesde,
        fechaHasta: rango.fechaHasta,
      );

      // Cerrar indicador de carga
      if (mounted) {
        Navigator.pop(context);
      }

      // Mostrar mensaje de éxito
      if (mounted) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Exportación Exitosa'),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mensaje,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '💡 El archivo CSV se ha descargado. Puedes abrirlo con Excel o cualquier programa de hojas de cálculo.',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
        );
      }
    } catch (e) {
      // Cerrar indicador de carga si está abierto
      if (mounted) Navigator.pop(context);

      // Mostrar mensaje de error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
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
          // Botón de exportar
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Exportar a CSV',
            onPressed: _exportarDatos,
          ),
          FutureBuilder<int>(
            future: _contarVencidos(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data == 0) {
                return const SizedBox();
              }
              final cantidadVencidos = snapshot.data!;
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
                          '$cantidadVencidos Vencido${cantidadVencidos > 1 ? 's' : ''}',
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
          // Resumen de gastos
          FutureBuilder<GastosResumen>(
            future: _cargarResumen(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.orange.shade50,
                  child: const Center(child: CircularProgressIndicator()),
                );
              }

              final resumen = snapshot.data!;

              return Container(
                padding: const EdgeInsets.all(16),
                color: Colors.orange.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text(
                          'Total Pendiente',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'S/ ${resumen.totalPendiente.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text(
                          'Total Gastos',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${resumen.totalGastos}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          // Filtros
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFiltroChip('Todos', 'todos'),
                  const SizedBox(width: 8),
                  _buildFiltroChip('Vencidos', 'vencidos'),
                  const SizedBox(width: 8),
                  _buildFiltroChip('Pendientes', 'pendientes'),
                  const SizedBox(width: 8),
                  _buildFiltroChip('Pagados', 'pagados'),
                ],
              ),
            ),
          ),

          // Lista de gastos
          Expanded(
            child: FutureBuilder<List<Gasto>>(
              future: _cargarGastos(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final gastos = snapshot.data ?? [];

                if (gastos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay gastos registrados',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: gastos.length,
                  itemBuilder: (context, index) {
                    final gasto = gastos[index];
                    return _buildGastoCard(gasto);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<GastosResumen> _cargarResumen() async {
    final gastos = await _gastoService.obtenerTodos();
    final totalPendiente = gastos
        .where((g) => !g.pagado)
        .fold<double>(0.0, (sum, g) => sum + g.monto);

    return GastosResumen(
      totalPendiente: totalPendiente,
      totalGastos: gastos.length,
    );
  }

  Widget _buildFiltroChip(String label, String valor) {
    final isSelected = _filtroSeleccionado == valor;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filtroSeleccionado = valor;
        });
      },
      selectedColor: Colors.orange,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildGastoCard(Gasto gasto) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              gasto.pagado
                  ? Colors.green
                  : gasto.estaVencido
                  ? Colors.red
                  : Colors.orange,
          child: Icon(
            gasto.pagado
                ? Icons.check
                : gasto.estaVencido
                ? Icons.warning
                : Icons.receipt,
            color: Colors.white,
          ),
        ),
        title: Text(
          gasto.descripcion,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: gasto.pagado ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_getNombreCategoria(gasto.categoria)),
            Text(
              '${gasto.fecha.day}/${gasto.fecha.month}/${gasto.fecha.year}',
              style: const TextStyle(fontSize: 12),
            ),
            if (gasto.fechaVencimiento != null)
              Text(
                'Vence: ${gasto.fechaVencimiento!.day}/${gasto.fechaVencimiento!.month}/${gasto.fechaVencimiento!.year}',
                style: TextStyle(
                  fontSize: 12,
                  color: gasto.estaVencido ? Colors.red : Colors.grey,
                ),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'S/ ${gasto.monto.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            if (!gasto.pagado)
              TextButton(
                onPressed: () => _marcarComoPagado(gasto),
                child: const Text('Pagar'),
              ),
          ],
        ),
      ),
    );
  }
}

class GastosResumen {
  final double totalPendiente;
  final int totalGastos;

  GastosResumen({required this.totalPendiente, required this.totalGastos});
}
