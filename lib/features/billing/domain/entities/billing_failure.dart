import '../../../../core/error/failure.dart';

enum BillingFailureType {
  offline,
  loadFailed,
  saveFailed,

  /// No se pudieron cargar los contratos de la pasarela (PAG-008).
  contractsFailed,

  /// Código de descuento no válido (PAG-007).
  invalidCode,

  /// Regalo: no existe o no está vigente (PAG-005).
  giftInvalid,

  /// Regalo: esta cuenta o este dispositivo ya usó uno (PAG-005).
  giftUsed,

  /// El precio del plan cambió: revisar y volver a aceptar (PAG-012).
  priceChanged,

  /// Ese ya es el plan del próximo cobro (PAG-014).
  samePlan,

  /// No se pudo abrir la pasarela en dólares (PAG-011).
  gatewayFailed,

  /// La tienda no respondió al restaurar (PAG-017).
  restoreFailed,

  /// Ya hay una compra en curso.
  busy,

  /// Sin perfil cargado (sin sesión).
  notLoaded,
  unknown,
}

class BillingFailure extends Failure {
  const BillingFailure(this.type);

  final BillingFailureType type;

  @override
  bool operator ==(Object other) =>
      other is BillingFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'BillingFailure($type)';
}
