import '../../../../core/domain/person_ref.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/entities/challenge_activity.dart';
import '../../domain/entities/challenge_query.dart';
import '../../domain/entities/challenge_ranking.dart';
import '../../domain/services/challenge_period.dart';
import '../../domain/services/challenge_permissions.dart';
import '../../domain/services/challenge_ranker.dart';
import '../../domain/services/challenge_scoring.dart';
import '../models/challenge_models.dart';
import 'challenges_exception.dart';
import 'challenges_remote_data_source.dart';

/// Servidor de retos simulado. Calcula el avance y el ranking con las mismas
/// funciones puras del dominio. Sirve igual para todas las cuentas de
/// prueba. Las fechas son relativas a hoy.
///
/// **De ELSA, en curso** (13 de ciclismo con los de Elsa Club: dos páginas)
/// - «5 salidas de 80 km o más» ([outingsId]): participo, llevo 0.
/// - «8 salidas de 120 km o más», «Rodar 16.000 km» (meta muy exigente) y
///   «150.000 m de desnivel» (sin participantes: ranking vacío).
/// - «Rodar 20 km» ([quickId]): **se cumple con una sola salida**. Únete y
///   completa la sesión de hoy en Entreno, o conecta Garmin y sincroniza
///   (trae una salida de 27,4 km de hoy): sale la celebración.
/// - «Rodar 100 km» ([rankingId]): participo con 62 km, 41 en el ranking. La
///   misma salida me sube de puesto. Con Free se ven los 10 primeros.
/// - «Rodar 50 km» ([reachedId]): meta cumplida y ya celebrada.
/// - «500 m de desnivel» ([lastSpotId]): dice que queda un cupo, pero al
///   unirse **ya está lleno**.
/// - «Rodar 300 km» ([joinFailsId]): unirse **siempre falla** y se revierte.
/// - «Rodar 40 h» ([fullId]): lleno.
/// - «Rodar 400 km» ([upcomingId]): próximo, empieza en 5 días.
///
/// **Finalizados**: «3 salidas de 60 km o más» ([finishedId], participé),
/// «Correr 42 km» (el único de Running) y «Rodar 250 km» ([closedId]),
/// cerrado antes de tiempo.
///
/// **De Elsa Club**: «Rodar 16.000 km» ([clubId], participo), «20.000 m de
/// desnivel» ([clubOpenId]) y «Rodar 40 h» (terminado).
///
/// **Para pruebas**: [failLoads], [failMore] (solo las páginas siguientes),
/// [failSaves], [failRecords] (no llegan las actividades) y [offline].
/// [emptyWorld]: sin retos.
class FakeChallengesRemoteDataSource implements ChallengesRemoteDataSource {
  FakeChallengesRemoteDataSource({
    this.latency = const Duration(milliseconds: 600),
    this.pageSize = 10,
    this.rankingPageSize = 20,
    this.failLoads = false,
    this.failMore = false,
    this.failSaves = false,
    this.failRecords = false,
    this.offline = false,
    bool emptyWorld = false,
    Set<String> Function()? myClubs,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _myClubs = myClubs ?? (() => const {elsaClubId}) {
    if (!emptyWorld) _seed();
  }

  final Duration latency;
  final int pageSize;
  final int rankingPageSize;
  bool failLoads;
  bool failMore;
  bool failSaves;
  bool failRecords;
  bool offline;

  /// Id de una actividad que el servidor nunca acepta (pruebas).
  String? rejectedActivity;
  final DateTime Function() _now;

  /// Clubes en los que está la persona (el backend ya lo sabe).
  final Set<String> Function() _myClubs;

  static const elsaClubId = 'c-elsa';
  static const outingsId = 'r-salidas-80';
  static const demandingId = 'r-16000';
  static const emptyId = 'r-desnivel';
  static const quickId = 'r-20';
  static const rankingId = 'r-100';
  static const reachedId = 'r-cumplido';
  static const lastSpotId = 'r-cupo';
  static const joinFailsId = 'r-falla';
  static const fullId = 'r-lleno';
  static const upcomingId = 'r-proximo';
  static const finishedId = 'r-terminado';
  static const closedId = 'r-cerrado';
  static const clubId = 'h-16000';
  static const clubOpenId = 'h-desnivel';
  static const clubFinishedId = 'h-terminado';

  /// Sin mi participación: se añade al leer.
  final Map<String, ChallengeModel> _challenges = {};
  final Map<String, List<RankingScore>> _rivals = {};
  final Map<String, List<(ChallengeClubModel, double)>> _clubs = {};

  /// Desde cuándo participo y con cuánto empecé (antes de la simulación).
  final Map<String, (DateTime, ChallengeProgress)> _mine = {};
  final Set<String> _celebrated = {};
  final Map<String, ChallengeActivity> _activities = {};
  int _ids = 0;

  /// Peticiones de la lista (pruebas: no hay cargas repetidas).
  int pageRequests = 0;

  static const _people = [
    PersonRef(id: 'a-julian', name: 'Julián Mora'),
    PersonRef(id: 'a-ana', name: 'Ana Restrepo'),
    PersonRef(id: 'a-mejia', name: 'Carlos Mejía'),
    // Oculta su nombre (RET-009).
    null,
    PersonRef(id: 'a-rios', name: 'Carlos Ríos'),
    PersonRef(id: 'a-andres', name: 'Andrés Rojas'),
    PersonRef(id: 'a-valeria', name: 'Valeria Cano'),
    PersonRef(id: 'a-sofia', name: 'Sofía Duarte'),
  ];
  static const _names = [
    'Camila', 'Juan', 'Daniela', 'Mateo', 'Felipe', 'Lucía', 'Diego', //
  ];
  static const _lastNames = [
    'Torres', 'Pérez', 'Cárdenas', 'Vargas', 'Ortiz', 'Herrera', 'Peña', //
    'Castaño', 'Salazar', 'Quintero', 'Mesa',
  ];

  static PersonRef? _person(int i) => i < _people.length
      ? _people[i]
      : PersonRef(
          id: 'm-$i',
          name:
              '${_names[i % _names.length]} '
              '${_lastNames[(i * 3) % _lastNames.length]}',
        );

  DateTime _at(int days) {
    final n = _now();
    return DateTime(n.year, n.month, n.day + days);
  }

  /// [rivals] personas, de [top] hacia abajo.
  void _add(
    String id,
    ChallengeMetric metric,
    int goal, {
    int? minKm,
    GoalSport sport = GoalSport.cycling,
    String description = '',
    int from = -139,
    int to = 44,
    int rivals = 0,
    double top = 0,
    int? capacity,
    DateTime? closedAt,
    bool joined = false,
    ChallengeProgress mine = const ChallengeProgress(),
    bool celebrated = false,
    bool elsaClub = false,
    int? groupGoal,
    double groupProgress = 0,
  }) {
    _challenges[id] = ChallengeModel(
      id: id,
      metric: metric,
      goal: goal,
      minKm: minKm,
      sport: sport,
      description: description,
      start: _at(from),
      end: _at(to),
      capacity: capacity,
      closedAt: closedAt,
      club: elsaClub
          ? const ChallengeClubModel(id: elsaClubId, name: 'Elsa Club')
          : null,
      groupGoal: groupGoal,
      groupProgress: groupProgress,
    );
    final reach = minKm == null ? goal.toDouble() : (goal * minKm).toDouble();
    _rivals[id] = [
      for (var i = 0; i < rivals; i++)
        () {
          final score = (top * (rivals - i) / rivals).roundToDouble();
          final when = _at(from + (i % 3)).add(const Duration(hours: 9));
          return RankingScore(
            score: score,
            reachedAt: score >= reach ? when : null,
            lastAt: when,
            person: _person(i),
          );
        }(),
    ];
    if (joined) _mine[id] = (_at(from), mine);
    if (celebrated) _celebrated.add(id);
  }

  void _seed() {
    const outings = ChallengeMetric.outings;
    const distance = ChallengeMetric.distance;
    const elevation = ChallengeMetric.elevation;
    const time = ChallengeMetric.time;
    const about = 'Sumemos entre todos los miembros antes de que termine.';

    _add(outingsId, outings, 5, minKm: 80, joined: true);
    _add('r-salidas-120', outings, 8, minKm: 120, rivals: 3, top: 480);
    _add(demandingId, distance, 16000, rivals: 8, top: 6420);
    _add(emptyId, elevation, 150000);
    _add(quickId, distance, 20, from: -3, to: 4, rivals: 14, top: 84);
    _add(
      rankingId,
      distance,
      100,
      from: -9,
      to: 20,
      rivals: 40,
      top: 160,
      joined: true,
      mine: const ChallengeProgress(value: 62, score: 62),
    );
    _add(
      reachedId,
      distance,
      50,
      from: -12,
      to: 10,
      rivals: 6,
      top: 72,
      joined: true,
      mine: ChallengeProgress(value: 64, score: 64, reachedAt: _at(-2)),
      celebrated: true,
    );
    _add(
      lastSpotId,
      elevation,
      500,
      from: -2,
      to: 12,
      rivals: 9,
      top: 900,
      capacity: 10,
    );
    _add(joinFailsId, distance, 300, from: -5, to: 25, rivals: 5, top: 120);
    _add(
      fullId,
      time,
      40,
      from: -10,
      to: 30,
      rivals: 12,
      top: 22,
      capacity: 12,
    );
    _add(upcomingId, distance, 400, from: 5, to: 35, rivals: 4);

    _add(
      clubId,
      distance,
      16000,
      rivals: 11,
      top: 8200,
      joined: true,
      mine: const ChallengeProgress(value: 6400, score: 6400),
      elsaClub: true,
      groupGoal: 5000,
      groupProgress: 2340,
      description: about,
    );
    _add(
      clubOpenId,
      elevation,
      20000,
      rivals: 6,
      top: 18400,
      elsaClub: true,
      groupGoal: 900000,
      groupProgress: 310500,
      description: about,
    );

    _add(
      finishedId,
      outings,
      3,
      minKm: 60,
      from: -60,
      to: -12,
      rivals: 1,
      top: 248,
      joined: true,
      mine: const ChallengeProgress(value: 2, score: 131),
    );
    _add(
      'r-correr',
      distance,
      42,
      sport: GoalSport.running,
      from: -50,
      to: -20,
      rivals: 5,
      top: 61,
    );
    _add(
      closedId,
      distance,
      250,
      from: -30,
      to: 15,
      rivals: 4,
      top: 190,
      closedAt: _at(-4),
      joined: true,
      mine: const ChallengeProgress(value: 88, score: 88),
    );
    _add(
      clubFinishedId,
      time,
      40,
      from: -90,
      to: -10,
      rivals: 7,
      top: 51,
      joined: true,
      mine: const ChallengeProgress(value: 32, score: 32),
      elsaClub: true,
      groupGoal: 2000,
      groupProgress: 1800,
      description: about,
    );

    _clubs[rankingId] = [
      (const ChallengeClubModel(id: 'c-uci', name: 'UCI Gran Fondo'), 1240),
      (
        const ChallengeClubModel(id: 'c-norte', name: 'Rodadores del Norte'),
        684,
      ),
    ];
  }

  Future<void> _wait({bool fail = false}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) throw const ChallengesException(ChallengesException.offline);
    if (fail) throw const ChallengesException(ChallengesException.failed);
  }

  Never _throw(String code) => throw ChallengesException(code);

  ChallengeProgress _progress(ChallengeModel c) {
    final (joinedAt, base) = _mine[c.id]!;
    return ChallengeScoring.progress(
      c.toEntity(),
      joinedAt,
      _activities.values,
      from: base,
    );
  }

  /// El reto con sus conteos y mi avance al día.
  ChallengeModel _read(String id) {
    final c = _challenges[id];
    if (c == null) _throw(ChallengesException.notFound);
    final mine = _mine[id];
    final p = mine == null ? null : _progress(c);
    return ChallengeModel.fromJson(
      c.toJson()..addAll({
        'participants': _rivals[id]!.length + (mine == null ? 0 : 1),
        'celebrated': _celebrated.contains(id),
        'group_progress':
            c.groupProgress + (p == null ? 0 : p.score - mine!.$2.score),
        'participation': p == null
            ? null
            : ChallengeParticipationModel(
                joinedAt: mine!.$1,
                value: p.value,
                score: p.score,
                reachedAt: p.reachedAt,
              ).toJson(),
      }),
    );
  }

  bool _visible(ChallengeModel c) =>
      c.club == null || _myClubs().contains(c.club!.id);

  (List<T>, String?) _page<T>(List<T> all, String? cursor, int size) {
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = start + size;
    return (
      all.skip(start).take(size).toList(),
      end < all.length ? '$end' : null,
    );
  }

  @override
  Future<ChallengePageModel> fetchChallenges(ChallengeQueryModel query) async {
    pageRequests++;
    await _wait(fail: failLoads || (failMore && query.cursor != null));
    final now = _now();
    final all = [
      for (final c in _challenges.values)
        if (_visible(c))
          if (_read(c.id) case final m
              when m.toEntity().matches(query.view, now) &&
                  (query.metrics.isEmpty || query.metrics.contains(m.metric)))
            m,
    ];
    final items = [
      for (final m in all)
        if (query.sports.isEmpty || query.sports.contains(m.sport)) m,
    ];
    // «Para ti»: el orden en que los recomienda el servidor.
    switch (query.sort) {
      case ChallengeSort.forYou:
        break;
      case ChallengeSort.endingSoon:
        items.sort((a, b) => a.end.compareTo(b.end));
      case ChallengeSort.mostPopular:
        items.sort((a, b) => b.participants.compareTo(a.participants));
    }
    final (page, next) = _page(items, query.cursor, pageSize);
    return ChallengePageModel(
      items: page,
      nextCursor: next,
      sportCounts: {
        for (final s in GoalSport.values)
          s: all.where((m) => m.sport == s).length,
      },
    );
  }

  @override
  Future<List<ChallengeModel>> fetchActive() async {
    await _wait(fail: failLoads);
    return [
      for (final c in _challenges.values)
        if (_mine.containsKey(c.id) &&
            _visible(c) &&
            c.toEntity().phase(_now()) == ChallengePhase.running)
          _read(c.id),
    ];
  }

  @override
  Future<List<ChallengeModel>> fetchClubChallenges(String clubId) async {
    await _wait(fail: failLoads);
    return [
      for (final c in _challenges.values)
        if (c.club?.id == clubId) _read(c.id),
    ];
  }

  @override
  Future<ChallengeModel> fetchChallenge(String id) async {
    await _wait(fail: failLoads);
    return _read(id);
  }

  @override
  Future<ChallengeModel> join(String id) async {
    await _wait(fail: failSaves || id == joinFailsId);
    final c = _read(id);
    if (c.participation != null) return c;
    if (c.toEntity().isOver(_now())) _throw(ChallengesException.closed);
    if (!_visible(c)) _throw(ChallengesException.forbidden);
    if (c.toEntity().isFull || id == lastSpotId) {
      _throw(ChallengesException.full);
    }
    _mine[id] = (_now(), const ChallengeProgress());
    return _read(id);
  }

  @override
  Future<ChallengeModel> leave(String id) async {
    await _wait(fail: failSaves);
    final c = _read(id);
    if (c.participation != null &&
        !ChallengePermissions.canLeave(c.toEntity(), _now())) {
      _throw(ChallengesException.closed);
    }
    _mine.remove(id);
    return _read(id);
  }

  @override
  Future<RankingPageModel> fetchRanking(
    String id,
    PersonRef me, {
    String? cursor,
  }) async {
    await _wait(fail: failLoads || (failMore && cursor != null));
    final c = _read(id);
    final p = c.participation;
    final activities = [..._activities.values]
      ..removeWhere(
        (a) =>
            p == null || !ChallengeScoring.counts(c.toEntity(), p.joinedAt, a),
      )
      ..sort((a, b) => a.finishedAt.compareTo(b.finishedAt));
    final rows = [
      for (final r in ChallengeRanker.rank([
        ..._rivals[id]!,
        if (p != null)
          RankingScore(
            score: p.score,
            reachedAt: p.reachedAt,
            lastAt: activities.lastOrNull?.finishedAt ?? p.joinedAt,
            person: me,
            isMe: true,
          ),
      ]))
        RankingRowModel.fromEntity(r),
    ];
    final (items, next) = _page(rows, cursor, rankingPageSize);
    return RankingPageModel(
      items: items,
      nextCursor: next,
      me: rows.where((r) => r.isMe).firstOrNull,
    );
  }

  @override
  Future<List<ClubStandingModel>> fetchClubs(String id) async {
    await _wait(fail: failLoads);
    _read(id);
    final all = [...?_clubs[id]]..sort((a, b) => b.$2.compareTo(a.$2));
    return [
      for (final (i, (club, score)) in all.indexed)
        ClubStandingModel(position: i + 1, club: club, score: score),
    ];
  }

  @override
  Future<void> enrollClub(String id, ChallengeClubModel club) async {
    await _wait(fail: failSaves);
    final c = _read(id);
    if (c.toEntity().isOver(_now())) _throw(ChallengesException.closed);
    final all = _clubs[id] ??= [];
    if (all.any((x) => x.$1.id == club.id)) return;
    all.add((club, c.participation?.score ?? 0));
  }

  @override
  Future<ChallengeModel> create(
    ChallengeClubModel club,
    ChallengeRequestModel request,
  ) async {
    await _wait(fail: failSaves);
    final id = 'h-new${++_ids}';
    _rivals[id] = [];
    _challenges[id] = ChallengeModel.fromJson(
      request.toJson()
        ..['id'] = id
        ..['club'] = club.toJson()
        ..['group_goal'] = request.goal,
    );
    return _read(id);
  }

  @override
  Future<ChallengeModel> update(
    String id,
    ChallengeRequestModel request,
  ) async {
    await _wait(fail: failSaves);
    final c = _challenges[id];
    if (c == null) _throw(ChallengesException.notFound);
    final now = _now();
    if (c.toEntity().isOver(now)) _throw(ChallengesException.closed);
    _challenges[id] = ChallengeModel.fromJson(
      c.toJson()..addAll(
        ChallengePermissions.canEditGoal(c.toEntity(), now)
            ? {...request.toJson(), 'group_goal': request.goal}
            // Ya empezó: lo demás no cambia.
            : {
                'description': request.description,
                'end': request.end.toIso8601String(),
              },
      ),
    );
    return _read(id);
  }

  @override
  Future<ChallengeModel> close(String id) async {
    await _wait(fail: failSaves);
    final c = _challenges[id];
    if (c == null) _throw(ChallengesException.notFound);
    _challenges[id] = ChallengeModel.fromJson(
      c.toJson()..['closed_at'] = _now().toIso8601String(),
    );
    return _read(id);
  }

  /// Aplica [change] y devuelve mis retos cuyo avance cambió.
  List<ChallengeModel> _changed(void Function() change) {
    final before = {
      for (final id in _mine.keys) id: _progress(_challenges[id]!),
    };
    change();
    return [
      for (final MapEntry(key: id, value: was) in before.entries)
        if (_progress(_challenges[id]!) case final p
            when p.value != was.value || p.score != was.score)
          _read(id),
    ];
  }

  @override
  Future<List<ChallengeModel>> addActivity(
    ChallengeActivityModel activity,
  ) async {
    await _wait(fail: failRecords);
    if (activity.id == rejectedActivity) _throw(ChallengesException.forbidden);
    return _changed(() => _activities[activity.id] = activity.toEntity());
  }

  @override
  Future<List<ChallengeModel>> removeActivity(String activityId) async {
    await _wait(fail: failRecords);
    return _changed(() => _activities.remove(activityId));
  }

  @override
  Future<void> markCelebrated(String id) async {
    await _wait(fail: failSaves);
    _celebrated.add(id);
  }
}
