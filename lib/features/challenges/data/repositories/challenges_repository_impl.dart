import 'dart:async';

import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/entities/challenge_activity.dart';
import '../../domain/entities/challenge_change.dart';
import '../../domain/entities/challenge_failure.dart';
import '../../domain/entities/challenge_query.dart';
import '../../domain/entities/challenge_ranking.dart';
import '../../domain/repositories/challenges_repository.dart';
import '../datasources/challenges_exception.dart';
import '../datasources/challenges_local_data_source.dart';
import '../datasources/challenges_remote_data_source.dart';
import '../models/challenge_models.dart';

/// Guarda lo último que se sabe de cada reto para que los cambios optimistas
/// partan del mismo dato en todas las pantallas. Al cambiar de cuenta se
/// olvida todo, menos lo que falta por enviar: queda guardado en el equipo
/// para cuando la persona vuelva.
class ChallengesRepositoryImpl implements ChallengesRepository {
  ChallengesRepositoryImpl({
    required this._remote,
    required this._local,
    required this._viewer,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ChallengesRemoteDataSource _remote;
  final ChallengesLocalDataSource _local;
  final PersonRef? Function() _viewer;
  final DateTime Function() _now;
  final _changes = StreamController<ChallengeChange>.broadcast();

  String? _owner;
  final Map<String, Challenge> _cache = {};

  /// Con un envío en curso: lo que llegue del servidor no pisa lo local.
  final Set<String> _busy = {};

  /// Ya se celebraron en esta sesión, aunque el servidor no lo sepa aún.
  final Set<String> _celebrated = {};

  /// Actividades sin enviar, en orden: id y actividad (`null` si hay que
  /// quitarla).
  final Map<String, ChallengeActivity?> _pending = {};

  /// Celebraciones vistas que el servidor aún no sabe.
  final Set<String> _unsentCelebrated = {};

  @override
  Stream<ChallengeChange> get changes => _changes.stream;

  PersonRef _me() {
    final me = _viewer();
    if (me == null) {
      throw const ChallengeFailure(ChallengeFailureType.notLoaded);
    }
    if (_owner != me.id) {
      _owner = me.id;
      _cache.clear();
      _busy.clear();
      _celebrated.clear();
      _pending.clear();
      _unsentCelebrated.clear();
      _restoring = null;
    }
    return me;
  }

  static ChallengeFailure _failure(Object e, ChallengeFailureType fallback) =>
      switch (e) {
        ChallengeFailure() => e,
        ChallengesException(:final code) => ChallengeFailure(switch (code) {
          ChallengesException.offline => ChallengeFailureType.offline,
          ChallengesException.notFound => ChallengeFailureType.notFound,
          ChallengesException.forbidden => ChallengeFailureType.forbidden,
          ChallengesException.full => ChallengeFailureType.full,
          ChallengesException.closed => ChallengeFailureType.closed,
          _ => fallback,
        }),
        _ => const ChallengeFailure(ChallengeFailureType.unknown),
      };

  Future<Result<T>> _run<T>(
    Future<T> Function() action, [
    ChallengeFailureType fallback = ChallengeFailureType.loadFailed,
  ]) async {
    try {
      _me();
      return Ok(await action());
    } catch (e) {
      return Err(_failure(e, fallback));
    }
  }

  Future<Result<T>> _save<T>(Future<T> Function() action) =>
      _run(action, ChallengeFailureType.saveFailed);

  /// Primero lo pendiente: el avance que se lea ya lo incluye. Si no se puede
  /// enviar, se lee igual.
  Future<Result<T>> _load<T>(Future<T> Function() action) => _run(() async {
    await _restore();
    try {
      await _flush();
    } on ChallengesException {
      // Sigue pendiente.
    }
    return action();
  });

  Challenge _store(ChallengeModel m) {
    if (_busy.contains(m.id) && _cache.containsKey(m.id)) return _cache[m.id]!;
    final c = m.toEntity();
    return _cache[c.id] = _celebrated.contains(c.id)
        ? c.copyWith(celebrated: true)
        : c;
  }

  List<Challenge> _storeAll(List<ChallengeModel> all) => [
    for (final m in all) _store(m),
  ];

  void _publish(Challenge c) {
    _cache[c.id] = c;
    _changes.add(ChallengeUpdated(c));
  }

  /// Aplica [change] ya mismo; si [send] falla vuelve a como estaba. Un
  /// segundo toque mientras hay un envío no hace nada.
  Future<Result<void>> _optimistic(
    String id,
    Challenge Function(Challenge c) change,
    Future<ChallengeModel> Function() send,
  ) async {
    final before = _cache[id];
    if (before == null) {
      return const Err(ChallengeFailure(ChallengeFailureType.notFound));
    }
    if (!_busy.add(id)) return const Ok(null);
    _publish(change(before));
    final r = await _save(send);
    _busy.remove(id);
    switch (r) {
      case Ok(value: final m):
        _publish(_store(m));
        _changes.add(ChallengeRankingChanged(id));
        return const Ok(null);
      case Err(:final failure):
        _publish(before);
        return Err(failure);
    }
  }

  @override
  Future<Result<ChallengePage>> getChallenges(
    ChallengeFilter filter, {
    String? cursor,
  }) => _load(() async {
    final p = await _remote.fetchChallenges(
      ChallengeQueryModel.fromEntity(filter, cursor: cursor),
    );
    return ChallengePage(
      items: _storeAll(p.items),
      nextCursor: p.nextCursor,
      sportCounts: p.sportCounts,
    );
  });

  @override
  Future<Result<List<Challenge>>> getActive() => _load(() async {
    final all = _storeAll(await _remote.fetchActive());
    // Cumplidos sin la app abierta: falta celebrarlos.
    for (final c in all) {
      if (c.isReached && !c.celebrated) _changes.add(ChallengeUpdated(c));
    }
    return all;
  });

  @override
  Future<Result<List<Challenge>>> getClubChallenges(String clubId) =>
      _load(() async => _storeAll(await _remote.fetchClubChallenges(clubId)));

  @override
  Future<Result<Challenge>> getChallenge(String id) => _load(() async {
    final c = _store(await _remote.fetchChallenge(id));
    _changes.add(ChallengeUpdated(c));
    return c;
  });

  @override
  Future<Result<void>> join(String id) =>
      _optimistic(id, (c) => c.joinedOn(_now()), () => _remote.join(id));

  @override
  Future<Result<void>> leave(String id) =>
      _optimistic(id, (c) => c.left(), () => _remote.leave(id));

  @override
  Future<Result<ChallengeRankingPage>> getRanking(
    String id, {
    String? cursor,
  }) => _run(
    () async =>
        (await _remote.fetchRanking(id, _me(), cursor: cursor)).toEntity(),
  );

  @override
  Future<Result<List<ClubStandingRow>>> getClubs(String id) => _run(
    () async => [for (final c in await _remote.fetchClubs(id)) c.toEntity()],
  );

  @override
  Future<Result<void>> enrollClub(String id, ClubRef club) => _save(() async {
    await _remote.enrollClub(id, ChallengeClubModel.fromEntity(club));
    _changes.add(ChallengeClubsChanged(id));
  });

  Future<Result<Challenge>> _edited(Future<ChallengeModel> Function() send) =>
      _save(() async {
        final c = _store(await send());
        _publish(c);
        return c;
      });

  @override
  Future<Result<Challenge>> create(Club club, ChallengeDraft draft) => _edited(
    () => _remote.create(
      ChallengeClubModel.fromEntity(club.ref),
      ChallengeRequestModel.fromEntity(draft),
    ),
  );

  @override
  Future<Result<Challenge>> update(String id, ChallengeDraft draft) => _edited(
    () => _remote.update(id, ChallengeRequestModel.fromEntity(draft)),
  );

  @override
  Future<Result<void>> close(String id) => _edited(() => _remote.close(id));

  // ── Por enviar ──────────────────────────────────────────────────────────

  Future<void>? _restoring;
  Future<void> _writing = Future.value();

  /// Trae lo que quedó guardado de esta cuenta, una sola vez. Va antes de
  /// añadir algo nuevo para respetar el orden.
  Future<void> _restore() => _restoring ??= _read(_owner!);

  Future<void> _read(String owner) async {
    ChallengeOutboxModel? saved;
    try {
      // Espera lo que se esté guardando, quizá de esta misma cuenta.
      await _writing;
      saved = await _local.read(owner);
    } catch (_) {
      // Sin almacenamiento se sigue en memoria.
    }
    if (saved == null || owner != _owner) return;
    for (final p in saved.activities) {
      _pending[p.id] = p.activity?.toEntity();
    }
    _unsentCelebrated.addAll(saved.celebrated);
    _celebrated.addAll(saved.celebrated);
  }

  /// Guarda lo pendiente. Los guardados van en fila: queda el último.
  Future<void> _persist() {
    final owner = _owner!;
    final outbox = ChallengeOutboxModel(
      activities: [
        for (final MapEntry(key: id, value: a) in _pending.entries)
          PendingActivityModel(
            id: id,
            activity: a == null ? null : ChallengeActivityModel.fromEntity(a),
          ),
      ],
      celebrated: [..._unsentCelebrated],
    );
    return _writing = _writing.then((_) async {
      try {
        await _local.write(owner, outbox);
      } catch (_) {
        // Sin almacenamiento se sigue en memoria.
      }
    });
  }

  /// Lo que el servidor no va a aceptar aunque se reintente.
  static bool _rejected(ChallengesException e) => !const {
    ChallengesException.offline,
    ChallengesException.failed,
  }.contains(e.code);

  /// [send], o `null` si el servidor lo rechazó para siempre: se descarta
  /// para no frenar lo demás.
  static Future<T?> _deliver<T>(Future<T> Function() send) async {
    try {
      return await send();
    } on ChallengesException catch (e) {
      if (_rejected(e)) return null;
      rethrow;
    }
  }

  Future<void>? _flushing;

  /// Envía lo pendiente en orden. Si ya se está enviando, espera a ese
  /// envío, que también toma lo que se añada mientras tanto.
  Future<void> _flush() =>
      _flushing ??= _send().whenComplete(() => _flushing = null);

  Future<void> _send() async {
    final owner = _owner;
    while (_unsentCelebrated.isNotEmpty) {
      final id = _unsentCelebrated.first;
      await _deliver(() => _remote.markCelebrated(id));
      if (owner != _owner) return;
      _unsentCelebrated.remove(id);
      await _persist();
      if (owner != _owner) return;
    }
    while (_pending.isNotEmpty) {
      final MapEntry(key: id, value: activity) = _pending.entries.first;
      final changed = await _deliver(
        () => activity == null
            ? _remote.removeActivity(id)
            : _remote.addActivity(ChallengeActivityModel.fromEntity(activity)),
      );
      // Cambió la cuenta mientras se enviaba: no es de esta persona.
      if (owner != _owner) return;
      if (identical(_pending[id], activity)) _pending.remove(id);
      await _persist();
      if (owner != _owner) return;
      for (final m in changed ?? const <ChallengeModel>[]) {
        final c = _store(m);
        _changes
          ..add(ChallengeUpdated(c))
          ..add(ChallengeRankingChanged(c.id));
      }
    }
  }

  Future<Result<void>> _enqueue(String id, ChallengeActivity? activity) =>
      _save(() async {
        final owner = _owner;
        await _restore();
        if (owner != _owner) return;
        // Al final: se respeta el orden en que pasó.
        _pending
          ..remove(id)
          ..[id] = activity;
        await _persist();
        if (owner == _owner) await _flush();
      });

  @override
  Future<Result<void>> record(ChallengeActivity activity) =>
      _enqueue(activity.id, activity);

  @override
  Future<Result<void>> forget(String activityId) => _enqueue(activityId, null);

  @override
  Future<Result<void>> markCelebrated(String id) {
    _celebrated.add(id);
    final c = _cache[id];
    if (c != null) _publish(c.copyWith(celebrated: true));
    return _save(() async {
      final owner = _owner;
      await _restore();
      if (owner != _owner) return;
      _unsentCelebrated.add(id);
      await _persist();
      if (owner == _owner) await _flush();
    });
  }
}
