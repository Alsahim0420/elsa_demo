import '../../../../core/error/failure.dart';

enum ClubElsaFailureType {
  offline,
  loadFailed,
  saveFailed,
  notFound,

  /// El plan o el nivel no lo permite (lo dice el backend).
  notEligible,

  /// No alcanzan los puntos.
  insufficientPoints,

  /// La tienda aún no está activa.
  storeDisabled,
  outOfStock,

  /// Se acabó el cupo del mes (bonos y salidas gratis).
  quotaExhausted,

  /// Ya se usó en este periodo (bono cada 6 meses, salida cada 3).
  alreadyClaimed,

  /// Pasó el plazo de devolución.
  returnWindowClosed,

  /// El backend cambió el precio o los puntos: hay que revisar el carrito.
  priceChanged,

  /// La pasarela no pudo abrir.
  gatewayFailed,

  /// Ya hay un pago o canje en curso.
  busy,

  /// Formulario no válido (no sale de la app).
  invalid,
  shareUnavailable,

  /// Sin perfil cargado (sin sesión).
  notLoaded,
  unknown,
}

class ClubElsaFailure extends Failure {
  const ClubElsaFailure(this.type);

  final ClubElsaFailureType type;

  @override
  bool operator ==(Object other) =>
      other is ClubElsaFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'ClubElsaFailure($type)';
}
