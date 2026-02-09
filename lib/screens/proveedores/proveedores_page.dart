import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/gasto.dart';
import '../../models/proveedor.dart';
import '../../repositories/gasto_repository.dart';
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

  // ========== INGRESAR PAGO (INVERSIÓN) ==========

  void _ingresarPago() async {
    final resultado = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const _IngresarPagoProveedorDialog(),
    );

    if (resultado != null) {
      final gasto = resultado['gasto'] as Gasto;
      final proveedor = resultado['proveedor'] as Proveedor;

      // Guardar el gasto
      await GastoRepository().agregar(gasto);

      // Actualizar el proveedor con el monto y fecha de vencimiento
      final proveedorActualizado = proveedor.copyWith(
        montoDeuda: gasto.monto,
        pagado: false,
        fechaVencimiento: gasto.fechaVencimiento,
      );
      await ProveedorRepository().actualizar(proveedorActualizado);

      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pago/Inversión registrado correctamente'),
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
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'btn_pago',
            onPressed: _ingresarPago,
            backgroundColor: Colors.indigo,
            icon: const Icon(Icons.payment),
            label: const Text('Ingresar Pago'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'btn_proveedor',
            onPressed: _agregarProveedor,
            backgroundColor: Colors.purple,
            icon: const Icon(Icons.add),
            label: const Text('Agregar Proveedor'),
          ),
        ],
      ),
    );
  }
}

// ========== DIÁLOGO INGRESAR PAGO/INVERSIÓN ==========

class _IngresarPagoProveedorDialog extends StatefulWidget {
  const _IngresarPagoProveedorDialog();

  @override
  State<_IngresarPagoProveedorDialog> createState() =>
      _IngresarPagoProveedorDialogState();
}

class _IngresarPagoProveedorDialogState
    extends State<_IngresarPagoProveedorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _montoController = TextEditingController();
  final _presupuestoController = TextEditingController();
  DateTime? _fechaVencimiento;
  Proveedor? _proveedorSeleccionado;
  List<Proveedor> _proveedores = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarProveedores();
  }

  Future<void> _cargarProveedores() async {
    final proveedores = await ProveedorRepository().obtenerTodos();
    setState(() {
      _proveedores = proveedores;
      _cargando = false;
    });
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _montoController.dispose();
    _presupuestoController.dispose();
    super.dispose();
  }

  void _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (fecha != null) {
      setState(() => _fechaVencimiento = fecha);
    }
  }

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      if (_proveedorSeleccionado == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selecciona un proveedor'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final nombreProv = _proveedorSeleccionado!.nombre;
      final desc =
          _descripcionController.text.isNotEmpty
              ? _descripcionController.text
              : 'Pago a $nombreProv';

      final gasto = Gasto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        monto: double.parse(_montoController.text),
        fecha: DateTime.now(),
        descripcion: 'Inversión - $nombreProv: $desc',
        categoria: CategoriaGasto.inversion,
        tipo: TipoMovimiento.egreso,
        pagado: false,
        fechaVencimiento: _fechaVencimiento,
        presupuesto:
            _presupuestoController.text.isNotEmpty
                ? double.parse(_presupuestoController.text)
                : null,
      );
      Navigator.of(
        context,
      ).pop({'gasto': gasto, 'proveedor': _proveedorSeleccionado});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.payment, color: Colors.indigo),
          SizedBox(width: 8),
          Flexible(child: Text('Ingresar Pago')),
        ],
      ),
      content:
          _cargando
              ? const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              )
              : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Selecciona un proveedor y registra el pago (inversión)',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      // Selector de proveedor
                      DropdownButtonFormField<Proveedor>(
                        value: _proveedorSeleccionado,
                        decoration: const InputDecoration(
                          labelText: 'Proveedor *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.people),
                        ),
                        isExpanded: true,
                        items:
                            _proveedores.map((p) {
                              return DropdownMenuItem(
                                value: p,
                                child: Text(
                                  p.nombre,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                        onChanged: (value) {
                          setState(() => _proveedorSeleccionado = value);
                        },
                        validator: (value) {
                          if (value == null) return 'Seleccione un proveedor';
                          return null;
                        },
                      ),
                      if (_proveedores.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'No hay proveedores. Agrega uno primero.',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descripcionController,
                        decoration: const InputDecoration(
                          labelText: 'Concepto *',
                          hintText: 'Ej: Pago mercancía, reposición',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 2,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingrese una descripción';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _presupuestoController,
                        decoration: const InputDecoration(
                          labelText: 'Presupuesto (opcional)',
                          hintText: 'Dinero estimado',
                          prefixText: 'S/ ',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.receipt),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (double.tryParse(value) == null) {
                              return 'Ingrese un monto válido';
                            }
                            if (double.parse(value) <= 0) {
                              return 'Debe ser mayor a 0';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _montoController,
                        decoration: const InputDecoration(
                          labelText: 'Monto Real *',
                          hintText: 'Dinero real',
                          prefixText: 'S/ ',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingrese el monto';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Ingrese un monto válido';
                          }
                          if (double.parse(value) <= 0) {
                            return 'El monto debe ser mayor a 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: _seleccionarFecha,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Fecha de Vencimiento',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            _fechaVencimiento == null
                                ? 'Seleccionar fecha (opcional)'
                                : '${_fechaVencimiento!.day}/${_fechaVencimiento!.month}/${_fechaVencimiento!.year}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton.icon(
          onPressed: _proveedores.isEmpty ? null : _guardar,
          icon: const Icon(Icons.save),
          label: const Text('Guardar'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
      ],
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
