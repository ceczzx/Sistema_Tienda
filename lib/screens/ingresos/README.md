# Módulo de Ingresos

Módulo de historial y consulta de ingresos diarios del negocio y personales.

## 📁 Estructura

```
ingresos/
├── ingresos_page.dart          # Página principal (coordinador)
└── widgets/
    ├── resumen_ingresos.dart   # Resumen de totales por periodo
    └── lista_ingresos.dart     # Lista con estado vacío
```

## 🎯 Responsabilidades

### `ingresos_page.dart` (Coordinador Principal)
- **Líneas**: ~135
- **Rol**: Página de consulta/historial (sin edición)
- **Estado**:
  * `_finanzas` - Instancia del servicio de finanzas
- **Getters calculados** (9 totales):
  * Hoy: `_totalHoy`, `_totalHoyNegocio`, `_totalHoyPersonal`
  * Semana: `_totalSemana`, `_totalSemanaNegocio`, `_totalSemanaPersonal`
  * Mes: `_totalMes`, `_totalMesNegocio`, `_totalMesPersonal`
- **Sin acciones de edición**: Los ingresos se registran en Cierre de Caja

### `resumen_ingresos.dart`
- **Líneas**: ~241
- **Componentes**: 
  * `MiniCard` - Cards pequeños para negocio/personal
  * `ResumenCard` - Cards para periodos (semana/mes)
  * `ResumenIngresos` - Contenedor principal con todos los totales
- **Propósito**: Mostrar resumen visual de ingresos por periodo
- **Props** (9 valores):
  * 3 para hoy (total, negocio, personal)
  * 3 para semana (total, negocio, personal)
  * 3 para mes (total, negocio, personal)
- **Características**:
  * Card principal grande para "Ganancias de Hoy"
  * Desglose visual azul (negocio) / púrpura (personal)
  * Cards secundarios para semana (teal) y mes (indigo)

### `lista_ingresos.dart`
- **Líneas**: ~56
- **Componente**: `ListaIngresos`
- **Propósito**: Renderiza lista de ingresos o estado vacío
- **Props**:
  * `ingresos` - Lista completa de ingresos
- **Estado vacío personalizado**: Informa que los ingresos se registran en Cierre de Caja
- **Delega a**: `IngresoCard` de `lib/widgets/ingresos/`

## 🔄 Flujo de Datos

```
Cierre de Caja → Registra Ingresos → FinanzasService
                                            ↓
                    IngresosPage (lectura) → ResumenIngresos + ListaIngresos
```

## 🎨 Código de Colores

- **Verde** (`Colors.green`): Color principal del módulo
- **Azul** (`Colors.blue`): Ingresos de negocio
- **Púrpura** (`Colors.purple`): Ingresos personales
- **Teal** (`Colors.teal`): Totales semanales
- **Indigo** (`Colors.indigo`): Totales mensuales

## 💡 Decisión de Diseño: Sin Botón "Agregar"

Esta página **NO incluye** botón para agregar ingresos porque:

1. **Flujo correcto**: Los ingresos se registran durante el cierre de caja diario
2. **Consistencia**: Evita duplicación de datos o registros fuera de contexto
3. **Integridad**: Los ingresos están vinculados al proceso de cierre
4. **Rol claro**: Esta página es solo para consulta/historial

### Dónde se registran los ingresos:
```
Cierre de Caja → Vista Ingresos → Dialogo de entrada
```

Ver: `lib/screens/cierre_caja/widgets/vista_ingresos.dart`

## 🎯 Beneficios de la Modularización

1. **Separación de Responsabilidades**
   - Page: Cálculos de totales
   - Widgets: Presentación visual

2. **Reutilización**
   - MiniCard y ResumenCard son reutilizables
   - Fácil testear componentes aislados

3. **Mantenibilidad**
   - Archivos pequeños (~56-241 líneas)
   - Fácil localizar y modificar componentes

4. **Claridad**
   - Rol claro: solo consulta, no edición
   - Estado vacío guía al usuario

## 🔧 Cómo Modificar

### Agregar nuevo periodo (ej: "Ayer")
```dart
// En ingresos_page.dart, agregar getters:
double get _totalAyer {
  final hoy = DateTime.now();
  final ayer = DateTime(hoy.year, hoy.month, hoy.day - 1);
  return _ingresos
      .where((i) => i.fecha.day == ayer.day)
      .fold(0.0, (sum, i) => sum + i.monto);
}

// En resumen_ingresos.dart, agregar prop y widget
```

### Cambiar colores por destino
```dart
// En resumen_ingresos.dart
// Buscar Colors.blue (negocio) y Colors.purple (personal)
// Reemplazar con los nuevos colores deseados
```

### Agregar filtros (ej: solo negocio)
```dart
// Crear nuevo widget FiltrosIngresos similar a FiltrosGastos
// Agregar estado de filtro en ingresos_page.dart
// Filtrar lista antes de pasar a ListaIngresos
```

## 📊 Periodos Calculados

- **Hoy**: Desde las 00:00 del día actual
- **Semana**: Últimos 7 días desde hoy
- **Mes**: Todos los ingresos del mes y año actual

## 🧪 Testing

Componentes fáciles de testear:
```dart
testWidgets('ResumenIngresos muestra totales correctos', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ResumenIngresos(
          totalHoy: 100.0,
          totalHoyNegocio: 70.0,
          totalHoyPersonal: 30.0,
          // ... otros totales
        ),
      ),
    ),
  );
  expect(find.text('S/ 100.00'), findsWidgets);
  expect(find.text('S/ 70.00'), findsOneWidget);
});
```

## 📝 Dependencias Externas

Utiliza widgets de `lib/widgets/ingresos/`:
- `IngresoCard` - Tarjeta individual de ingreso

## 🚀 Próximas Mejoras Sugeridas

1. **Gráficas**: Agregar gráfica de tendencia de ingresos
2. **Comparación**: Comparar periodos (este mes vs mes pasado)
3. **Filtros avanzados**: Por rango de fechas, monto mínimo, etc.
4. **Exportación**: Exportar reporte PDF o Excel
5. **Proyecciones**: Calcular proyecciones basadas en promedio
