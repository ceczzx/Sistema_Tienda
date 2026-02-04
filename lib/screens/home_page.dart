import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'ingresos/ingresos_page.dart';
import 'proveedores/proveedores_page.dart';
import 'gastos/gastos_page.dart';
import 'cierre_caja/cierre_caja_page.dart';
import '../services/finanzas_service.dart';

/// Pantalla principal con navegación entre secciones
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final _finanzas = FinanzasService();

  // Lista de pantallas
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _cargarDatosDePrueba();
    _pages = const [
      DashboardPage(),
      IngresosPage(),
      ProveedoresPage(),
      GastosPage(),
      CierreCajaPage(),
    ];
  }

  void _cargarDatosDePrueba() {
    // Cargar datos de prueba en el servicio
    _finanzas.ingresos.clear();
    _finanzas.gastos.clear();
    _finanzas.proveedores.clear();
    // Los datos se cargarán directamente desde cada pantalla
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Inicio'),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Ingresos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Proveedores',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Gastos',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'Cierre'),
        ],
      ),
    );
  }
}
