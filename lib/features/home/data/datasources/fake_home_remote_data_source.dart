import '../models/home_highlights_model.dart';
import 'home_exception.dart';
import 'home_remote_data_source.dart';

/// Servidor simulado de Inicio, con los datos de Penpot (INI-002):
///
/// - El plan (chip) sale de `features/billing` y las notificaciones sin leer
///   de `features/notifications`.
/// - Próximo evento «Gran Fondo Medellín» en 12 días ([eventInDays];
///   `null` sin evento). Con [eventInRaceWindow] la carrera ya está en la
///   ventana del plan de carrera.
/// - «Tu coach dice»: [coachMessage].
/// - [failHighlights] hace fallar los destacados, para ver el error de la
///   sección. El feed tiene su propio servidor (`social`).
class FakeHomeRemoteDataSource implements HomeRemoteDataSource {
  FakeHomeRemoteDataSource({
    this.latency = const Duration(milliseconds: 600),
    this.eventInDays = 12,
    this.eventInRaceWindow = false,
    this.coachMessage = '¡Vamos con todo! Vas al día con tu plan…',
    this.failHighlights = false,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration latency;
  int? eventInDays;
  bool eventInRaceWindow;
  String coachMessage;
  bool failHighlights;
  final DateTime Function() _now;

  Future<void> _load(bool fail) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (fail) throw const HomeException(HomeException.network);
  }

  @override
  Future<HomeHighlightsModel> fetchHighlights() async {
    await _load(failHighlights);
    final days = eventInDays;
    final now = _now();
    return HomeHighlightsModel(
      coachMessage: coachMessage,
      event: days == null
          ? null
          : CommunityEventModel(
              id: 'e-gran-fondo-medellin',
              name: 'Gran Fondo Medellín',
              date: DateTime(now.year, now.month, now.day + days),
              inRaceWindow: eventInRaceWindow,
            ),
    );
  }
}
