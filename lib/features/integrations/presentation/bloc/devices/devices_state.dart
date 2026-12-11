part of 'devices_bloc.dart';

enum DevicesStatus { loading, ready, failure }

/// Aviso emergente tras una acción.
enum DevicesNotice {
  none,
  synced,
  syncFailed,
  connectFailed,
  unlinked,
  permissionDenied,
}

/// Resultado de una autorización web: abre ACT-004 (vuelta de OAuth).
class OAuthOutcome {
  const OAuthOutcome(this.provider, {this.linkedElsewhere = false});
  final IntegrationProvider provider;

  /// La cuenta ya está en otro perfil de ELSA.
  final bool linkedElsewhere;
}

final class DevicesState {
  const DevicesState({
    this.status = DevicesStatus.loading,
    this.connections = const [],
    this.notice = DevicesNotice.none,
    this.noticeProvider,
    this.completedSessions = 0,
    this.noticeId = 0,
    this.oauth,
    this.oauthId = 0,
  });

  final DevicesStatus status;
  final List<IntegrationConnection> connections;
  final DevicesNotice notice;
  final IntegrationProvider? noticeProvider;

  /// Sesiones del plan que completó la última sincronización.
  final int completedSessions;

  /// Sube con cada aviso para mostrarlo aunque se repita.
  final int noticeId;
  final OAuthOutcome? oauth;

  /// Sube con cada autorización terminada (abre la vuelta de OAuth).
  final int oauthId;

  DevicesState copyWith({
    DevicesStatus? status,
    List<IntegrationConnection>? connections,
    DevicesNotice? notice,
    IntegrationProvider? noticeProvider,
    int? completedSessions,
    int? noticeId,
    OAuthOutcome? oauth,
    int? oauthId,
  }) => DevicesState(
    status: status ?? this.status,
    connections: connections ?? this.connections,
    notice: notice ?? this.notice,
    noticeProvider: noticeProvider ?? this.noticeProvider,
    completedSessions: completedSessions ?? this.completedSessions,
    noticeId: noticeId ?? this.noticeId,
    oauth: oauth ?? this.oauth,
    oauthId: oauthId ?? this.oauthId,
  );
}
