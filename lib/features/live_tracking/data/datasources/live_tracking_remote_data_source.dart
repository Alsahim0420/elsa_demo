import '../models/tracking_models.dart';
import 'tracking_exception.dart';

/// Servidor del seguimiento: contactos del perfil, seguimiento activo y el
/// envío del enlace por WhatsApp (lo hace el servidor con la API de
/// WhatsApp Business; la app no envía nada).
abstract interface class LiveTrackingRemoteDataSource {
  Future<List<TrackingContactModel>> fetchContacts();
  Future<LiveTrackingModel?> fetchActive();

  /// Lanza [TrackingException.alreadyActive] si hay otro activo y no se
  /// pide [replace].
  Future<LiveTrackingModel> start(
    List<TrackingRecipientModel> recipients, {
    bool replace = false,
  });
  Future<void> stop(String id);
}

/// Servidor simulado (ACT-007/008):
///
/// - Contacto «Marta Gómez · 300 123 4567» y estatura 1,74 m (solo sin
///   perfil: en la app salen del perfil, ver `TrackingRepositoryImpl`).
/// - [activeElsewhere]: hay un seguimiento abierto en otro lado (modal «Ya
///   tienes un seguimiento activo»).
/// - [failingPhones]: números sin WhatsApp (envío fallido).
class FakeLiveTrackingRemoteDataSource implements LiveTrackingRemoteDataSource {
  FakeLiveTrackingRemoteDataSource({
    this.latency = const Duration(milliseconds: 400),
    this.activeElsewhere = false,
    Set<String>? failingPhones,
    this.failLoads = false,
    DateTime Function()? now,
  }) : failingPhones = failingPhones ?? {},
       _now = now ?? DateTime.now;

  final Duration latency;
  bool activeElsewhere;
  final Set<String> failingPhones;
  bool failLoads;
  final DateTime Function() _now;

  LiveTrackingModel? _active;
  var _count = 0;

  static const contacts = [
    TrackingContactModel(id: 'c1', name: 'Marta Gómez', phone: '3001234567'),
  ];

  static const heightM = 1.74;

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
  }

  @override
  Future<List<TrackingContactModel>> fetchContacts() async {
    await _wait();
    if (failLoads) throw const TrackingException(TrackingException.network);
    return contacts;
  }

  @override
  Future<LiveTrackingModel?> fetchActive() async {
    await _wait();
    return _active;
  }

  @override
  Future<LiveTrackingModel> start(
    List<TrackingRecipientModel> recipients, {
    bool replace = false,
  }) async {
    await _wait();
    if ((activeElsewhere || _active != null) && !replace) {
      throw const TrackingException(TrackingException.alreadyActive);
    }
    activeElsewhere = false;
    return _active = LiveTrackingModel(
      id: 'seguimiento-${++_count}',
      startedAt: _now(),
      heightM: heightM,
      recipients: [
        for (final r in recipients)
          TrackingRecipientModel(
            name: r.name,
            phone: r.phone,
            failed: failingPhones.contains(r.phone),
          ),
      ],
    );
  }

  @override
  Future<void> stop(String id) async {
    await _wait();
    if (_active?.id == id) _active = null;
  }
}
