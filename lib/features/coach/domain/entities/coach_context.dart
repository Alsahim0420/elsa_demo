import 'coach_agent.dart';

/// Sesión del plan que el coach puede ajustar.
class CoachSessionSnapshot {
  const CoachSessionSnapshot({
    required this.id,
    required this.date,
    required this.minutes,
    required this.tss,
    this.name,
  });

  final String id;
  final DateTime date;
  final int minutes;
  final int tss;
  final String? name;
}

/// Contexto mínimo que la app manda con cada mensaje. El backend ya tiene
/// los datos de la persona (perfil, zonas, plan, actividades): esto solo
/// dice desde dónde se abrió el chat y qué sesión está en juego.
class CoachContext {
  const CoachContext({
    this.origin = CoachOrigin.tab,
    this.premium = false,
    this.firstName,
    this.session,
  });

  final CoachOrigin origin;
  final bool premium;
  final String? firstName;

  /// La sesión abierta (`/sesion`) o la de hoy (o la siguiente).
  final CoachSessionSnapshot? session;
}

/// Lee el contexto desde los dominios de perfil y plan (lo arma la
/// inyección de dependencias; el coach no importa sus capas de datos).
typedef CoachContextReader = Future<CoachContext> Function(
  CoachOrigin origin,
  String? sessionId,
);
