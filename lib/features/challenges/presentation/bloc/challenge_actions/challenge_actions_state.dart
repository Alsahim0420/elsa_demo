part of 'challenge_actions_bloc.dart';

enum ChallengeNotice {
  joined,
  left,
  enrolled,
  closed,
  offline,
  full,
  over,
  forbidden,
  actionFailed,
}

final class ChallengeActionsState {
  const ChallengeActionsState({this.notice, this.noticeId = 0, this.name = ''});

  final ChallengeNotice? notice;

  /// Sube con cada aviso (para mostrarlo una sola vez).
  final int noticeId;

  /// Club del aviso.
  final String name;

  ChallengeActionsState copyWith({
    ChallengeNotice? notice,
    int? noticeId,
    String? name,
  }) => ChallengeActionsState(
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
    name: name ?? this.name,
  );

  ChallengeActionsState notify(ChallengeNotice notice, {String name = ''}) =>
      copyWith(notice: notice, noticeId: noticeId + 1, name: name);
}
