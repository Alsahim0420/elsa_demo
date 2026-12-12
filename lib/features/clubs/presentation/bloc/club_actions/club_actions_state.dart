part of 'club_actions_bloc.dart';

enum ClubNotice {
  joined,
  requestCancelled,
  left,
  deleted,
  madeAdmin,
  madeMember,
  memberRemoved,
  requestAccepted,
  requestRejected,

  /// Enlace listo para copiar.
  invited,
  offline,

  /// Abre la hoja Premium.
  planLimit,
  soleAdmin,
  forbidden,
  actionFailed,
}

final class ClubActionsState {
  const ClubActionsState({
    this.notice,
    this.noticeId = 0,
    this.name = '',
    this.link = '',
    this.club,
  });

  final ClubNotice? notice;

  /// Sube con cada aviso (para mostrarlo una sola vez).
  final int noticeId;

  /// Persona o club del aviso.
  final String name;

  /// Enlace de [ClubNotice.invited].
  final String link;

  /// Club al que no se pudo entrar ([ClubNotice.planLimit]).
  final Club? club;

  ClubActionsState copyWith({
    ClubNotice? notice,
    int? noticeId,
    String? name,
    String? link,
    Club? Function()? club,
  }) => ClubActionsState(
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
    name: name ?? this.name,
    link: link ?? this.link,
    club: club != null ? club() : this.club,
  );

  ClubActionsState notify(
    ClubNotice notice, {
    String name = '',
    String link = '',
    Club? club,
  }) => copyWith(
    notice: notice,
    noticeId: noticeId + 1,
    name: name,
    link: link,
    club: () => club,
  );
}
