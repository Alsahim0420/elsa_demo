import 'dart:async';

import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/club.dart';
import '../../domain/entities/club_change.dart';
import '../../domain/entities/club_content.dart';
import '../../domain/entities/club_failure.dart';
import '../../domain/entities/club_member.dart';
import '../../domain/repositories/club_content_repository.dart';
import '../../domain/repositories/clubs_repository.dart';
import '../datasources/club_media_source.dart';
import '../datasources/clubs_exception.dart';
import '../datasources/clubs_remote_data_source.dart';
import '../models/club_models.dart';

/// Guarda lo último que se sabe de cada club para que los cambios optimistas
/// partan del mismo dato en todas las pantallas. Al cambiar de cuenta se
/// olvida todo.
///
/// Implementa los dos contratos (clubes y contenido): comparten el servidor
/// y el mismo flujo de cambios.
class ClubsRepositoryImpl implements ClubsRepository, ClubContentRepository {
  ClubsRepositoryImpl({
    required this._remote,
    required this._media,
    required this._viewer,
  });

  final ClubsRemoteDataSource _remote;
  final ClubMediaSource _media;
  final PersonRef? Function() _viewer;
  final _changes = StreamController<ClubChange>.broadcast();

  String? _owner;
  final Map<String, Club> _clubs = {};

  /// Con un envío en curso: lo que llegue del servidor no pisa lo local.
  final Set<String> _busy = {};

  @override
  Stream<ClubChange> get changes => _changes.stream;

  @override
  PersonRef? get me => _viewer();

  PersonRef _me() {
    final me = _viewer();
    if (me == null) throw const ClubFailure(ClubFailureType.notLoaded);
    if (_owner != me.id) {
      _owner = me.id;
      _clubs.clear();
      _busy.clear();
    }
    return me;
  }

  ClubPersonModel _meModel() => ClubPersonModel.fromEntity(_me());

  static ClubFailure _failure(Object e, ClubFailureType fallback) =>
      switch (e) {
        ClubFailure() => e,
        ClubsException(:final code) => ClubFailure(switch (code) {
          ClubsException.offline => ClubFailureType.offline,
          ClubsException.notFound => ClubFailureType.notFound,
          ClubsException.forbidden => ClubFailureType.forbidden,
          ClubsException.soleAdmin => ClubFailureType.soleAdmin,
          ClubsException.planLimit => ClubFailureType.planLimit,
          ClubsException.nameTaken => ClubFailureType.nameTaken,
          ClubsException.mediaUnavailable => ClubFailureType.mediaUnavailable,
          _ => fallback,
        }),
        _ => const ClubFailure(ClubFailureType.unknown),
      };

  Future<Result<T>> _run<T>(
    Future<T> Function() action, [
    ClubFailureType fallback = ClubFailureType.loadFailed,
  ]) async {
    try {
      _me();
      return Ok(await action());
    } catch (e) {
      return Err(_failure(e, fallback));
    }
  }

  Future<Result<T>> _save<T>(Future<T> Function() action) =>
      _run(action, ClubFailureType.saveFailed);

  Club _store(Club c) => _busy.contains(c.id) && _clubs.containsKey(c.id)
      ? _clubs[c.id]!
      : _clubs[c.id] = c;

  List<Club> _storeAll(List<ClubModel> all) => [
    for (final c in all) _store(c.toEntity()),
  ];

  void _publish(Club c) {
    _clubs[c.id] = c;
    _changes.add(ClubUpdated(c));
  }

  /// Aplica [change] al club ya mismo; si [send] falla vuelve a como
  /// estaba. Un segundo toque mientras hay un envío no hace nada.
  Future<Result<void>> _optimistic(
    String clubId, {
    required Club Function(Club club) change,
    required Future<void> Function() send,
    void Function()? apply,
    void Function()? revert,
  }) async {
    final before = _clubs[clubId];
    if (before == null) {
      return const Err(ClubFailure(ClubFailureType.notFound));
    }
    if (!_busy.add(clubId)) return const Ok(null);
    _publish(change(before));
    apply?.call();
    final r = await _save(send);
    _busy.remove(clubId);
    if (r is Err) {
      _publish(before);
      revert?.call();
    }
    return r;
  }

  // ── Clubes ──────────────────────────────────────────────────────────────

  @override
  Future<Result<List<Club>>> getMyClubs() =>
      _run(() async => _storeAll(await _remote.fetchMine()));

  @override
  Future<Result<List<Club>>> getSuggestedClubs() =>
      _run(() async => _storeAll(await _remote.fetchSuggested()));

  @override
  Future<Result<int>> countMemberships() => _run(_remote.countMemberships);

  @override
  Future<Result<CursorPage<Club>>> searchClubs(
    String text, {
    ClubSport? sport,
    String? cursor,
  }) => _run(() async {
    final p = await _remote.search(text, sport: sport, cursor: cursor);
    return CursorPage(items: _storeAll(p.items), nextCursor: p.nextCursor);
  });

  @override
  Future<Result<Club>> getClub(String clubId) => _run(() async {
    final c = _store((await _remote.fetchClub(clubId)).toEntity());
    _changes.add(ClubUpdated(c));
    return c;
  });

  @override
  Future<Result<void>> join(String clubId) => _optimistic(
    clubId,
    change: (c) => c.joined(),
    send: () => _remote.join(clubId, _meModel()),
  );

  @override
  Future<Result<void>> cancelRequest(String clubId) => _optimistic(
    clubId,
    change: (c) => c.copyWith(standing: ClubStanding.none),
    send: () => _remote.cancelRequest(clubId),
  );

  @override
  Future<Result<void>> leave(String clubId) => _optimistic(
    clubId,
    change: (c) => c.left(),
    send: () => _remote.leave(clubId, _meModel()),
  );

  @override
  Future<Result<Club>> createClub(ClubDraft draft) => _save(() async {
    final c = (await _remote.createClub(
      ClubRequestModel.fromEntity(draft),
      _meModel(),
    )).toEntity();
    _publish(c);
    return c;
  });

  @override
  Future<Result<Club>> updateClub(String clubId, ClubDraft draft) =>
      _save(() async {
        final c = (await _remote.updateClub(
          clubId,
          ClubRequestModel.fromEntity(draft),
        )).toEntity();
        _publish(c);
        return c;
      });

  @override
  Future<Result<void>> deleteClub(String clubId) async {
    final before = _clubs.remove(clubId);
    _changes.add(ClubRemoved(clubId));
    final r = await _save(() => _remote.deleteClub(clubId));
    if (r is Err && before != null) _publish(before);
    return r;
  }

  // ── Miembros y solicitudes ──────────────────────────────────────────────

  @override
  Future<Result<CursorPage<ClubMember>>> getMembers(
    String clubId, {
    String text = '',
    String? cursor,
  }) => _run(() async {
    final p = await _remote.fetchMembers(
      clubId,
      _meModel(),
      text: text,
      cursor: cursor,
    );
    return CursorPage(
      items: [for (final m in p.items) m.toEntity()],
      nextCursor: p.nextCursor,
    );
  });

  @override
  Future<Result<void>> changeRole(
    String clubId,
    ClubMember member,
    ClubRole role,
  ) {
    final isMe = member.person.id == me?.id;
    return _optimistic(
      clubId,
      change: (c) => c.copyWith(
        adminCount: c.adminCount + (role == ClubRole.admin ? 1 : -1),
        role: isMe ? role : null,
      ),
      apply: () => _changes.add(MemberUpdated(clubId, member.withRole(role))),
      send: () =>
          _remote.changeRole(clubId, member.person.id, role, _meModel()),
      revert: () => _changes.add(MemberUpdated(clubId, member)),
    );
  }

  @override
  Future<Result<void>> removeMember(String clubId, ClubMember member) =>
      _optimistic(
        clubId,
        change: (c) => c.copyWith(memberCount: c.memberCount - 1),
        apply: () => _changes.add(MemberRemoved(clubId, member.person.id)),
        send: () => _remote.removeMember(clubId, member.person.id, _meModel()),
        revert: () => _changes.add(MemberUpdated(clubId, member)),
      );

  @override
  Future<Result<List<JoinRequest>>> getRequests(String clubId) => _run(
    () async => [
      for (final r in await _remote.fetchRequests(clubId)) r.toEntity(),
    ],
  );

  @override
  Future<Result<void>> answerRequest(
    String clubId,
    JoinRequest request, {
    required bool accept,
  }) => _optimistic(
    clubId,
    change: (c) => c.copyWith(
      pendingRequests: c.pendingRequests - 1,
      memberCount: c.memberCount + (accept ? 1 : 0),
    ),
    apply: () {
      _changes.add(RequestRemoved(clubId, request.id));
      if (accept) {
        _changes.add(MemberUpdated(clubId, ClubMember(person: request.person)));
      }
    },
    send: () => _remote.answerRequest(clubId, request.id, accept: accept),
    revert: () {
      _changes.add(RequestRestored(clubId, request));
      if (accept) _changes.add(MemberRemoved(clubId, request.person.id));
    },
  );

  @override
  Future<Result<ClubInvitation>> createInvitation(String clubId) =>
      _save(() async => ClubInvitation(await _remote.createInvitation(clubId)));

  @override
  Future<Result<String>> pickLogo() => _save(_media.pickLogo);

  // ── Contenido ───────────────────────────────────────────────────────────

  @override
  Future<Result<List<ClubEvent>>> getEvents(String clubId) => _run(
    () async => [
      for (final e in await _remote.fetchEvents(clubId)) e.toEntity(),
    ],
  );

  @override
  Future<Result<ClubEvent>> getEvent(String eventId) =>
      _run(() async => (await _remote.fetchEvent(eventId)).toEntity());

  @override
  Future<Result<ClubEvent>> createEvent(String clubId, ClubEventDraft draft) =>
      _save(() async {
        final e = (await _remote.createEvent(
          clubId,
          ClubEventRequestModel.fromEntity(draft),
        )).toEntity();
        _changes.add(ClubEventChanged(e));
        return e;
      });

  @override
  Future<Result<void>> setAttendance(
    ClubEvent event,
    ClubAttendance value,
  ) async {
    _changes.add(ClubEventChanged(event.answered(value, me)));
    final r = await _save(
      () => _remote.setAttendance(event.id, value, _meModel()),
    );
    if (r is Err) _changes.add(ClubEventChanged(event));
    return r;
  }

  @override
  Future<Result<List<ClubChallenge>>> getChallenges(String clubId) => _run(
    () async => [
      for (final c in await _remote.fetchChallenges(clubId)) c.toEntity(),
    ],
  );

  @override
  Future<Result<ClubChallenge>> getChallenge(String challengeId) =>
      _run(() async => (await _remote.fetchChallenge(challengeId)).toEntity());

  @override
  Future<Result<ClubChallenge>> createChallenge(
    String clubId,
    ClubChallengeDraft draft,
  ) => _save(() async {
    final c = (await _remote.createChallenge(
      clubId,
      ClubChallengeRequestModel.fromEntity(draft),
    )).toEntity();
    _changes.add(ClubChallengeChanged(c));
    return c;
  });

  @override
  Future<Result<void>> joinChallenge(ClubChallenge challenge) async {
    _changes.add(ClubChallengeChanged(challenge.withJoined(true)));
    final r = await _save(() => _remote.joinChallenge(challenge.id));
    if (r is Err) _changes.add(ClubChallengeChanged(challenge));
    return r;
  }

  @override
  Future<Result<ClubChallenge?>> getActiveChallenge() =>
      _run(() async => (await _remote.fetchActiveChallenge())?.toEntity());

  @override
  Future<Result<CursorPage<ClubHighlight>>> getHighlights(
    String clubId, {
    String? cursor,
  }) => _run(() async {
    final p = await _remote.fetchHighlights(clubId, cursor: cursor);
    return CursorPage(
      items: [for (final h in p.items) h.toEntity()],
      nextCursor: p.nextCursor,
    );
  });

  @override
  Future<Result<ClubHighlight>> publishHighlight(
    String clubId,
    ClubHighlightDraft draft,
  ) => _save(() async {
    final h = (await _remote.publishHighlight(
      clubId,
      ClubHighlightRequestModel.fromEntity(draft),
    )).toEntity();
    _changes.add(ClubHighlightAdded(h));
    return h;
  });

  @override
  Future<Result<String>> pickMedia(ClubHighlightKind kind) =>
      _save(() => _media.pickMedia(kind));

  @override
  Future<Result<List<ClubMessage>>> getMessages(String clubId) => _run(
    () async => [
      for (final m in await _remote.fetchMessages(clubId)) m.toEntity(),
    ],
  );

  @override
  Future<Result<ClubMessage>> sendMessage(String clubId, String text) => _save(
    () async =>
        (await _remote.sendMessage(clubId, text, _meModel())).toEntity(),
  );

  @override
  Future<Result<ClubParticipation>> getParticipation(String clubId) =>
      _run(() async => (await _remote.fetchParticipation(clubId)).toEntity());
}
