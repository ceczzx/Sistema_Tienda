/// Validadores reutilizables para formularios
class FormValidators {
  /// Valida que un campo no esté vacío
  static String? validarCampoRequerido(String? value, String nombreCampo) {
    if (value == null || value.trim().isEmpty) {
      return 'Por favor ingresa $nombreCampo';
    }
    return null;
  }

  /// Valida que un campo numérico sea válido y positivo
  static String? validarMonto(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa la cantidad';
    }

    final monto = double.tryParse(value);
    if (monto == null || monto <= 0) {
      return 'Ingresa una cantidad válida';
    }

    return null;
  }

  /// Valida que un número de teléfono tenga un formato básico
  static String? validarTelefono(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // El teléfono es opcional
    }

    // Validación básica: solo números y algunos caracteres permitidos
    final phoneRegex = RegExp(r'^[\d\s\-\+\(\)]+$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Ingresa un número de teléfono válido';
    }

    return null;
  }

  /// Valida que un texto no exceda una longitud máxima
  static String? validarLongitudMaxima(
    String? value,
    int maxLength,
    String nombreCampo,
  ) {
    if (value != null && value.length > maxLength) {
      return '$nombreCampo no puede exceder $maxLength caracteres';
    }
    return null;
  }
}
