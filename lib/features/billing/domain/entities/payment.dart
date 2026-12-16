/// Medio de pago inscrito. La app nunca guarda el número de la tarjeta:
/// solo lo que muestra (los 4 últimos o el Nequi enmascarado).
enum PaymentMethodKind { card, nequi }

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.kind,
    required this.label,
  });

  final String id;
  final PaymentMethodKind kind;

  /// «Nequi» o «Tarjeta •••• 4242».
  final String label;

  @override
  bool operator ==(Object other) =>
      other is PaymentMethod && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}

/// Contratos que se aceptan antes de inscribir el medio (PAG-008): los da
/// la pasarela.
class PaymentContracts {
  const PaymentContracts({
    required this.regulationUrl,
    required this.dataPolicyUrl,
    required this.processor,
  });

  final String regulationUrl;
  final String dataPolicyUrl;

  /// «Wompi» (Procesado por …).
  final String processor;
}

/// Lo que se escribe en «Tarjeta» (PAG-008). Va directo a la pasarela; la
/// app no lo guarda.
class CardDetails {
  const CardDetails({
    required this.number,
    required this.holder,
    required this.expiry,
    required this.cvc,
  });

  final String number;
  final String holder;

  /// «MM/AA».
  final String expiry;
  final String cvc;
}

/// Solicitud enviada a Nequi: se aprueba en la app de Nequi.
class NequiRequest {
  const NequiRequest({required this.id, required this.phone});
  final String id;
  final String phone;
}

/// Un código de descuento aplicado (PAG-007).
class DiscountQuote {
  const DiscountQuote({
    required this.code,
    required this.planId,
    required this.priceToday,
    this.free = false,
  });

  final String code;
  final String planId;

  /// Lo que se paga hoy con el código («$ 44.100»).
  final String priceToday;

  /// Deja el cobro en cero: se activa sin medio de pago.
  final bool free;
}

/// Cómo se continúa (PAG-006).
enum CheckoutMode {
  /// «Inscribir mi medio de pago»: se renueva solo.
  subscribe,

  /// «Pagar un plan ahora»: pago único, no se renueva.
  oneTime,

  /// «Extender mi prueba» con el medio inscrito (PAG-012).
  extendTrial,

  /// «Actualizar método de pago» desde Mi plan (propuesto).
  updateMethod,
}

/// Cómo terminó una compra.
enum PurchaseOutcome {
  /// Pro activo desde hoy.
  active,

  /// En cola: empieza cuando termina la prueba o el plan actual.
  queued,

  /// La pasarela aún no confirma (pago único «Validando», PAG-010).
  validating,

  /// El banco o la pasarela no lo autorizaron; no se cobró nada.
  declined,

  /// La persona lo canceló (rechazó la solicitud o cerró la pasarela).
  cancelled,
}

/// Restaurar suscripción (PAG-017).
enum RestoreOutcome { restored, nothing }
