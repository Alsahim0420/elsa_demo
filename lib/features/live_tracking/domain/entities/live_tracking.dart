/// Contacto de emergencia del perfil (p. ej. «Marta Gómez · 300 123 4567»).
class TrackingContact {
  const TrackingContact({
    required this.id,
    required this.name,
    required this.phone,
  });

  final String id;
  final String name;

  /// Celular de 10 dígitos, sin espacios.
  final String phone;
}

/// A quién le llega el enlace por WhatsApp.
class TrackingRecipient {
  const TrackingRecipient({
    required this.phone,
    this.name,
    this.failed = false,
  });

  /// Sin nombre es «Otro número».
  final String? name;
  final String phone;

  /// No se pudo enviar: el número no tiene WhatsApp o está mal (ACT-008).
  final bool failed;
}

/// Seguimiento en vivo: se comparte hasta que la persona termina o pasan
/// [maxDuration].
class LiveTracking {
  const LiveTracking({
    required this.id,
    required this.recipients,
    required this.startedAt,
    this.heightM,
  });

  static const maxDuration = Duration(hours: 10);

  final String id;
  final List<TrackingRecipient> recipients;
  final DateTime startedAt;

  /// Estatura del perfil («Altura» en «Datos del perfil»).
  final double? heightM;

  DateTime get endsAt => startedAt.add(maxDuration);
  bool get hasFailures => recipients.any((r) => r.failed);
}

/// Lo que se necesita para armar la pantalla: contactos y, si lo hay, el
/// seguimiento activo.
class TrackingSetup {
  const TrackingSetup({required this.contacts, this.active});

  final List<TrackingContact> contacts;
  final LiveTracking? active;
}
