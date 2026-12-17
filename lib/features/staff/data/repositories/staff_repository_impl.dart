import 'dart:async';

import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/staff.dart';
import '../../domain/entities/staff_change.dart';
import '../../domain/entities/staff_failure.dart';
import '../../domain/repositories/staff_repository.dart';
import '../datasources/staff_remote_data_source.dart';
import '../models/staff_models.dart';

/// Guarda lo último que se sabe de mis roles y de cada persona para que los
/// cambios optimistas partan del mismo dato en todas las pantallas. Al
/// cambiar de cuenta se olvida todo.
class StaffRepositoryImpl implements StaffRepository {
  StaffRepositoryImpl({
    required this._remote,
    required this._share,
    required this._viewer,
  });

  final StaffRemoteDataSource _remote;
  final StaffInviteShare _share;
  final PersonRef? Function() _viewer;
  final _changes = StreamController<StaffChange>.broadcast();

  String? _owner;
  List<StaffAssignment> _assignments = const [];
  final Map<String, Map<String, StaffMember>> _members = {};

  /// Con un envío en curso sobre esa persona o invitación.
  final Set<String> _busy = {};

  @override
  Stream<StaffChange> get changes => _changes.stream;

  @override
  PersonRef? get me => _viewer();

  @override
  List<StaffAssignment> get assignments {
    final me = _viewer();
    return me == null || me.id != _owner ? const [] : _assignments;
  }

  PersonRef _me() {
    final me = _viewer();
    if (me == null) throw const StaffFailure(StaffFailureType.notLoaded);
    if (_owner != me.id) {
      _owner = me.id;
      _assignments = const [];
      _members.clear();
      _busy.clear();
    }
    return me;
  }

  StaffPersonModel _meModel() => StaffPersonModel.fromEntity(_me());

  static StaffFailure _failure(Object e, StaffFailureType fallback) =>
      switch (e) {
        StaffFailure() => e,
        StaffException(:final code) => StaffFailure(switch (code) {
          StaffException.offline => StaffFailureType.offline,
          StaffException.notFound => StaffFailureType.notFound,
          StaffException.forbidden => StaffFailureType.noPermission,
          StaffException.lastAdmin => StaffFailureType.lastAdmin,
          StaffException.self => StaffFailureType.self,
          StaffException.alreadyMember => StaffFailureType.alreadyMember,
          StaffException.alreadyInvited => StaffFailureType.alreadyInvited,
          StaffException.inviteExpired => StaffFailureType.inviteExpired,
          StaffException.inviteUsed => StaffFailureType.inviteUsed,
          StaffException.inviteDeclined => StaffFailureType.inviteDeclined,
          StaffException.inviteRevoked => StaffFailureType.inviteRevoked,
          _ => fallback,
        }),
        _ => const StaffFailure(StaffFailureType.unknown),
      };

  Future<Result<T>> _run<T>(
    Future<T> Function() action, [
    StaffFailureType fallback = StaffFailureType.loadFailed,
  ]) async {
    try {
      _me();
      return Ok(await action());
    } catch (e) {
      final f = _failure(e, fallback);
      // Sin permiso: puede que me hayan cambiado el rol. Se recargan.
      if (f.type == StaffFailureType.noPermission) unawaited(_reloadMine());
      return Err(f);
    }
  }

  Future<Result<T>> _save<T>(Future<T> Function() action) =>
      _run(action, StaffFailureType.saveFailed);

  Future<void> _reloadMine() async {
    try {
      await _loadMine();
    } catch (_) {
      // Se queda con lo que sabía.
    }
  }

  Future<List<StaffAssignment>> _loadMine() async {
    final all = await _remote.fetchMine(_meModel());
    _setAssignments([for (final a in all) a.toEntity()]);
    return _assignments;
  }

  void _setAssignments(List<StaffAssignment> all) {
    _assignments = List.unmodifiable(all);
    _changes.add(StaffAssignmentsChanged(_assignments));
  }

  StaffMember _store(String scopeId, StaffMember m) {
    final scope = _members.putIfAbsent(scopeId, () => {});
    final key = '$scopeId/${m.id}';
    if (_busy.contains(key) && scope.containsKey(m.id)) return scope[m.id]!;
    return scope[m.id] = m;
  }

  StaffScope? _scope(String scopeId) {
    for (final a in _assignments) {
      if (a.scopeId == scopeId) return a.scope;
    }
    return null;
  }

  void _publishScope(StaffScope scope) {
    _assignments = List.unmodifiable([
      for (final a in _assignments)
        a.scopeId == scope.id ? a.copyWith(scope: scope) : a,
    ]);
    _changes.add(StaffScopeUpdated(scope));
  }

  void _publishMember(String scopeId, StaffMember m) {
    _members.putIfAbsent(scopeId, () => {})[m.id] = m;
    _changes.add(StaffMemberUpdated(scopeId, m));
  }

  /// Aplica ya; si [send] falla, vuelve a como estaba. Un segundo toque
  /// mientras hay un envío no hace nada.
  Future<Result<void>> _optimistic(
    String key, {
    required void Function() apply,
    required void Function() revert,
    required Future<void> Function() send,
  }) async {
    if (!_busy.add(key)) return const Ok(null);
    apply();
    final r = await _save(send);
    _busy.remove(key);
    if (r is Err) revert();
    return r;
  }

  // ── Mis roles ─────────────────────────────────────────────────────────

  @override
  Future<Result<List<StaffAssignment>>> getMyAssignments() => _run(_loadMine);

  @override
  Future<Result<List<StaffInvite>>> getMyInvites() => _run(
    () async => [
      for (final i in await _remote.fetchMyInvites(_meModel())) i.toEntity(),
    ],
  );

  // ── Equipo ────────────────────────────────────────────────────────────

  @override
  Future<Result<CursorPage<StaffMember>>> getMembers(StaffMembersQuery q) =>
      _run(() async {
        final p = await _remote.fetchMembers(
          q.scopeId,
          _meModel(),
          text: q.text,
          role: q.role,
          cursor: q.cursor,
        );
        return CursorPage(
          items: [for (final m in p.items) _store(q.scopeId, m.toEntity())],
          nextCursor: p.nextCursor,
        );
      });

  @override
  Future<Result<StaffMember>> getMember(String scopeId, String personId) =>
      _run(
        () async => _store(
          scopeId,
          (await _remote.fetchMember(scopeId, personId)).toEntity(),
        ),
      );

  @override
  Future<Result<void>> changeRole(
    String scopeId,
    StaffMember member,
    StaffRole role,
  ) {
    final before = _members[scopeId]?[member.id] ?? member;
    final scope = _scope(scopeId);
    final after = before.withRole(role);
    final admins = (after.isAdmin ? 1 : 0) - (before.isAdmin ? 1 : 0);
    return _optimistic(
      '$scopeId/${member.id}',
      apply: () {
        _publishMember(scopeId, after);
        if (scope != null && admins != 0) {
          _publishScope(scope.copyWith(adminCount: scope.adminCount + admins));
        }
      },
      revert: () {
        _publishMember(scopeId, before);
        if (scope != null && admins != 0) _publishScope(scope);
      },
      send: () =>
          _remote.changeRole(scopeId, member.id, role, _meModel()),
    );
  }

  @override
  Future<Result<void>> removeMember(String scopeId, StaffMember member) {
    final before = _members[scopeId]?[member.id] ?? member;
    final scope = _scope(scopeId);
    return _optimistic(
      '$scopeId/${member.id}',
      apply: () {
        _members[scopeId]?.remove(member.id);
        _changes.add(StaffMemberRemoved(scopeId, member.id));
        if (scope != null) {
          _publishScope(
            scope.copyWith(
              memberCount: scope.memberCount - 1,
              adminCount: scope.adminCount - (before.isAdmin ? 1 : 0),
            ),
          );
        }
      },
      revert: () {
        _publishMember(scopeId, before);
        if (scope != null) _publishScope(scope);
      },
      send: () => _remote.removeMember(scopeId, member.id, _meModel()),
    );
  }

  // ── Invitaciones ──────────────────────────────────────────────────────

  @override
  Future<Result<CursorPage<StaffInvite>>> getInvites(
    String scopeId, {
    String? cursor,
  }) => _run(() async {
    final p = await _remote.fetchInvites(scopeId, cursor: cursor);
    return CursorPage(
      items: [for (final i in p.items) i.toEntity()],
      nextCursor: p.nextCursor,
    );
  });

  @override
  Future<Result<StaffInvite>> invite(String scopeId, StaffInviteDraft d) =>
      _save(() async {
        final i = (await _remote.invite(
          scopeId,
          d.email,
          d.role,
          _meModel(),
        )).toEntity();
        _changes.add(StaffInviteUpdated(i));
        return i;
      });

  @override
  Future<Result<StaffInvite>> resendInvite(StaffInvite invite) =>
      _save(() async {
        final i = (await _remote.resendInvite(invite.id)).toEntity();
        _changes.add(StaffInviteUpdated(i));
        return i;
      });

  @override
  Future<Result<void>> revokeInvite(StaffInvite invite) => _optimistic(
    'invite/${invite.id}',
    apply: () => _changes.add(
      StaffInviteUpdated(invite.copyWith(status: StaffInviteStatus.revoked)),
    ),
    revert: () => _changes.add(StaffInviteUpdated(invite)),
    send: () => _remote.revokeInvite(invite.id),
  );

  @override
  Future<Result<StaffInvite>> findInvite({String? id, String? code}) => _run(
    () async => (await _remote.findInvite(id: id, code: code)).toEntity(),
  );

  @override
  Future<Result<StaffAssignment>> acceptInvite(StaffInvite invite) =>
      _save(() async {
        final a = (await _remote.acceptInvite(
          invite.id,
          _meModel(),
        )).toEntity();
        _setAssignments([
          for (final x in _assignments)
            if (x.scopeId != a.scopeId) x,
          a,
        ]);
        _changes.add(
          StaffInviteUpdated(invite.copyWith(status: StaffInviteStatus.accepted)),
        );
        return a;
      });

  @override
  Future<Result<void>> declineInvite(StaffInvite invite) => _save(() async {
    await _remote.declineInvite(invite.id);
    _changes.add(
      StaffInviteUpdated(invite.copyWith(status: StaffInviteStatus.declined)),
    );
  });

  @override
  Future<Result<void>> shareInvite(StaffInvite invite) async {
    if (await _share.share(invite.link)) return const Ok(null);
    return const Err(StaffFailure(StaffFailureType.shareUnavailable));
  }

  // ── Deportistas ───────────────────────────────────────────────────────

  @override
  Future<Result<List<StaffAthlete>>> getAthletes(
    String scopeId, {
    String? coachId,
  }) => _run(
    () async => [
      for (final a in await _remote.fetchAthletes(scopeId, coachId: coachId))
        a.toEntity(),
    ],
  );

  @override
  Future<Result<void>> setAthleteCoach(
    String scopeId,
    StaffAthlete athlete,
    String? coachId,
  ) {
    void count(String? id, int delta) {
      final m = id == null ? null : _members[scopeId]?[id];
      if (m == null) return;
      _publishMember(
        scopeId,
        StaffMember(
          person: m.person,
          email: m.email,
          role: m.role,
          since: m.since,
          athletes: m.athletes + delta,
        ),
      );
    }

    return _optimistic(
      'athlete/${athlete.id}',
      apply: () {
        _changes.add(StaffAthletesChanged(scopeId, athlete.withCoach(coachId)));
        count(athlete.coachId, -1);
        count(coachId, 1);
      },
      revert: () {
        _changes.add(StaffAthletesChanged(scopeId, athlete));
        count(coachId, -1);
        count(athlete.coachId, 1);
      },
      send: () => _remote.setAthleteCoach(scopeId, athlete.id, coachId),
    );
  }

  // ── Puerta y avisos ───────────────────────────────────────────────────

  @override
  Future<Result<List<StaffMember>>> getDoorStaff(String eventId) => _run(
    () async => [
      for (final m in await _remote.fetchDoorStaff(eventId)) m.toEntity(),
    ],
  );

  @override
  Future<Result<void>> setDoorStaff(
    String scopeId,
    String eventId,
    List<StaffMember> members,
  ) => _save(() async {
    await _remote.setDoorStaff(scopeId, eventId, [
      for (final m in members) m.id,
    ]);
    _changes.add(StaffDoorChanged(eventId, List.unmodifiable(members)));
  });

  @override
  Future<Result<void>> postAnnouncement(String scopeId, String text) =>
      _save(() => _remote.postAnnouncement(scopeId, text));

  /// Para `dispose` de get_it.
  Future<void> dispose() => _changes.close();
}
