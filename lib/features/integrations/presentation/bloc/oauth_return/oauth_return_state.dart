part of 'oauth_return_bloc.dart';

enum OAuthReturnStatus {
  /// «STRAVA CONECTADO!» mientras trae las actividades.
  syncing,

  /// Terminó de sincronizar: la pantalla vuelve sola (propuesto).
  synced,

  /// La sincronización falló: también vuelve, y Dispositivos muestra «Error».
  syncFailed,

  /// «ERROR DE CONEXION».
  error,

  /// Reintentando la autorización.
  retrying,
}

final class OAuthReturnState {
  const OAuthReturnState({
    required this.provider,
    required this.status,
    this.linkedElsewhere = false,
    this.completedSessions = 0,
  });

  final IntegrationProvider provider;
  final OAuthReturnStatus status;

  /// El error es «cuenta ligada a otro perfil» (si no, uno genérico).
  final bool linkedElsewhere;
  final int completedSessions;

  bool get isSuccess =>
      status == OAuthReturnStatus.syncing ||
      status == OAuthReturnStatus.synced ||
      status == OAuthReturnStatus.syncFailed;

  OAuthReturnState copyWith({
    OAuthReturnStatus? status,
    bool? linkedElsewhere,
    int? completedSessions,
  }) => OAuthReturnState(
    provider: provider,
    status: status ?? this.status,
    linkedElsewhere: linkedElsewhere ?? this.linkedElsewhere,
    completedSessions: completedSessions ?? this.completedSessions,
  );
}
