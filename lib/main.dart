import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/gasto.dart';
import 'models/proveedor.dart';
import 'repositories/gasto_repository.dart';
import 'repositories/proveedor_repository.dart';
import 'screens/home_page.dart';

void main() async {
  // Asegurar que los bindings de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Hive
  await Hive.initFlutter();

  // Registrar adaptadores de tipo generados por Hive
  Hive.registerAdapter(GastoAdapter());
  Hive.registerAdapter(TipoMovimientoAdapter());
  Hive.registerAdapter(CategoriaGastoAdapter());
  Hive.registerAdapter(ProveedorAdapter());
  Hive.registerAdapter(NivelUrgenciaAdapter());

  // Limpiar TODA la base de datos Hive para evitar conflictos con el nuevo esquema
  // NOTA: Esto borrará TODOS los datos. Comentar después de la primera ejecución exitosa.
  // DESCOMENTA ESTAS LÍNEAS SOLO SI NECESITAS REINICIAR LA BASE DE DATOS
  /*
  try {
    await Hive.deleteBoxFromDisk('gastos');
    await Hive.deleteBoxFromDisk('proveedores');
    print('Base de datos Hive limpiada exitosamente');
  } catch (e) {
    print('Error limpiando Hive: $e');
  }
  */

  // Inicializar repositorios (abrir cajas de Hive)
  await GastoRepository().inicializar();
  await ProveedorRepository().inicializar();

  runApp(const MiTiendaApp());
}

class MiTiendaApp extends StatelessWidget {
  const MiTiendaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistema de Abarrotes',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),

      // Configuración de idioma español
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'), // Español
        Locale('en', 'US'), // Inglés (por si acaso)
      ],
      locale: const Locale('es', 'ES'),

      home: const HomePage(),
    );
  }
}
