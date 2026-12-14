import 'dart:math' as math;

import '../../domain/entities/goal.dart';
import '../../domain/entities/race_plan.dart';
import '../../domain/entities/ranking.dart';
import '../../domain/entities/session.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/validators/goal_validators.dart';
import '../models/active_goal_model.dart';
import '../models/goal_model.dart';
import '../models/goal_ranking_model.dart';
import '../models/planned_session_model.dart';
import '../models/race_plan_model.dart';
import '../models/race_route_model.dart';
import '../models/saved_race_model.dart';
import 'goals_exception.dart';
import 'goals_remote_data_source.dart';

/// Servidor simulado de objetivos, planes de carrera y sesiones.
///
/// Datos de prueba (cubren los estados de Penpot · 03 Objetivos y plan):
/// - Catálogo: `g-medellin` «Maratón de Medellín» (oficial, con GPX y
///   ranking), `g-media-medellin` (propuesta de Laura Gómez, sin GPX:
///   patrón del catálogo; ranking vacío), `g-oriente` «Gran Fondo Oriente
///   Antioqueño» (ciclismo; simula estadísticas apagadas en el ranking),
///   `g-bogota` y `g-letras`.
/// - Crear un objetivo con el nombre (y año) de uno del catálogo da 409.
/// - «Buscar ruta»: «oriente» o «gran fondo» → dos rutas propuestas;
///   «medellín» o «letras» → una; «etapas», «multideporte», «triatlón» o
///   «duatlón» → no disponible; cualquier otro nombre → no encontrada.
/// - Sesiones de esta semana relativas a hoy (siempre dentro de la semana
///   de lunes a domingo): hecha hace 3 días, saltada ayer (sin motivo), la
///   de hoy planeada (ciclismo, 60 min, TSS 210) y una mañana. Además, 4
///   semanas pasadas (casi todo hecho; la sesión del miércoles saltada en
///   semanas alternas) y la próxima planificada, con la semana tipo
///   [_template].
/// - Empieza en [tier] Free; «Quiero ser Premium» la cambia al instante.
/// - Con [activeGoalId] la persona ya está unida a ese objetivo y lleva el
///   40 % de su plan (como en Inicio de Penpot); sin él, no tiene objetivo.
/// - Con [restToday] hoy no hay sesión (día de descanso).
/// - [failLoads] y [failSaves] hacen fallar cargas y guardados.
class FakeGoalsRemoteDataSource implements GoalsRemoteDataSource {
  FakeGoalsRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    this.failLoads = false,
    this.failSaves = false,
    this.failSend = false,
    this.tier = SubscriptionTier.free,
    String? activeGoalId,
    bool restToday = false,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _sessions = {
      for (final s in _seedSessions(_now()))
        if (!restToday || s.id != 'sesion-hoy') s.id: s,
    };
    if (activeGoalId != null) {
      final goal = _goal(activeGoalId);
      _goals[activeGoalId] = goal.copyWith(joined: true);
      _joinedGoalId = activeGoalId;
      // Lleva 2/3 de lo que falta: el 40 % del plan.
      final today = _today();
      final left = goal.date.difference(today).inDays;
      _planStartedOn = DateTime(
        today.year,
        today.month,
        today.day - (left * 2 / 3).round(),
      );
    }
  }

  final Duration latency;
  bool failLoads;
  bool failSaves;

  /// El envío al dispositivo falla («Error de envío»).
  bool failSend;
  SubscriptionTier tier;
  final DateTime Function() _now;

  final Map<String, GoalModel> _goals = {for (final g in _catalog) g.id: g};
  final Map<String, RacePlanModel> _plans = {};
  late final Map<String, PlannedSessionModel> _sessions;
  String? _joinedGoalId;
  DateTime? _planStartedOn;
  var _created = 0;

  // ── Catálogo ──────────────────────────────────────────────────────────

  static final _catalog = [
    GoalModel(
      id: 'g-medellin',
      name: 'Maratón de Medellín',
      sport: GoalSport.running,
      date: DateTime(2027, 9, 6),
      city: 'Medellín',
      distanceKm: 42.195,
      elevationGainM: 480,
      route: _route('Ruta oficial 2027', 42.2, 480, base: 1480),
    ),
    GoalModel(
      id: 'g-media-medellin',
      name: 'Media Maratón de Medellín',
      sport: GoalSport.running,
      date: DateTime(2027, 5, 16),
      city: 'Medellín',
      distanceKm: 21.0975,
      elevationGainM: 210,
      origin: GoalOrigin.athlete,
      proposedBy: 'Laura Gómez',
    ),
    GoalModel(
      id: 'g-oriente',
      name: 'Gran Fondo Oriente Antioqueño',
      sport: GoalSport.cycling,
      date: DateTime(2027, 3, 14),
      city: 'Guatapé, Antioquia',
      distanceKm: 120,
      elevationGainM: 2100,
      route: _route('Ruta oficial 2027', 120, 2100, base: 1900),
    ),
    GoalModel(
      id: 'g-bogota',
      name: 'Media Maratón de Bogotá',
      sport: GoalSport.running,
      date: DateTime(2027, 7, 25),
      city: 'Bogotá',
      distanceKm: 21.0975,
      elevationGainM: 150,
    ),
    GoalModel(
      id: 'g-letras',
      name: 'Ascenso al Alto de Letras',
      sport: GoalSport.cycling,
      date: DateTime(2027, 6, 20),
      city: 'Mariquita, Tolima',
      distanceKm: 80,
      elevationGainM: 3800,
      route: _route('Mariquita · Alto de Letras', 80, 3800, base: 500),
    ),
  ];

  static final Map<String, Map<RankingMetric, GoalRankingModel>> _rankings = {
    'g-medellin': {
      RankingMetric.distance: const GoalRankingModel(
        entries: [
          RankingEntryModel(position: 1, name: 'Valentina Ríos', value: 182),
          RankingEntryModel(position: 2, name: 'Andrés Rojas', value: 164),
          RankingEntryModel(position: 3, value: 121),
        ],
      ),
      RankingMetric.elevation: const GoalRankingModel(
        entries: [
          RankingEntryModel(position: 1, name: 'Andrés Rojas', value: 2350),
          RankingEntryModel(position: 2, name: 'Valentina Ríos', value: 1980),
          RankingEntryModel(position: 3, value: 1240),
        ],
      ),
    },
    'g-oriente': {
      for (final m in RankingMetric.values)
        m: GoalRankingModel(
          statsHidden: true,
          entries: [
            RankingEntryModel(
              position: 3,
              value: m == RankingMetric.distance ? 121 : 1240,
            ),
          ],
        ),
    },
  };

  /// Perfil sintético: subidas y bajadas suaves alrededor de [base].
  static RaceRouteModel _route(
    String name,
    double km,
    int gain, {
    required double base,
  }) {
    const n = 40;
    final amp = gain / 6;
    return RaceRouteModel(
      name: name,
      distanceKm: km,
      elevationGainM: gain,
      profile: [
        for (var i = 0; i <= n; i++)
          RoutePointModel(
            distanceKm: double.parse((km * i / n).toStringAsFixed(2)),
            elevationM: double.parse(
              (base +
                      amp * math.sin(i / n * math.pi * 3) +
                      amp * 0.6 * math.sin(i / n * math.pi * 7))
                  .toStringAsFixed(1),
            ),
          ),
      ],
    );
  }

  /// Lunes de la semana de [day].
  static DateTime weekStartOf(DateTime day) =>
      DateTime(day.year, day.month, day.day - (day.weekday - 1));

  /// Sesiones de ejemplo: las cuatro de esta semana (relativas a hoy, pero
  /// siempre dentro de la semana de lunes a domingo) y el historial.
  static List<PlannedSessionModel> _seedSessions(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final monday = weekStartOf(today);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    DateTime day(int offset) {
      final d = DateTime(today.year, today.month, today.day + offset);
      if (d.isBefore(monday)) return monday;
      if (d.isAfter(sunday)) return sunday;
      return d;
    }

    const blocks = [
      SessionBlockModel(kind: SessionBlockKind.warmUp, minutes: 10, zone: 1),
      SessionBlockModel(kind: SessionBlockKind.main, minutes: 40, zone: 3),
      SessionBlockModel(kind: SessionBlockKind.coolDown, minutes: 10, zone: 1),
    ];
    return [
      // Primero la de hoy: los lunes las pasadas caen el mismo día y los
      // domingos, la de mañana.
      PlannedSessionModel(
        id: 'sesion-hoy',
        name: 'Tempo en bici',
        sport: GoalSport.cycling,
        date: today,
        minutes: 60,
        tss: 210,
        distanceKm: 27,
        blocks: blocks,
      ),
      PlannedSessionModel(
        id: 'sesion-hecha',
        name: 'Rodaje Z2',
        sport: GoalSport.running,
        date: day(-3),
        minutes: 45,
        tss: 60,
        distanceKm: 7.5,
        blocks: const [
          SessionBlockModel(
            kind: SessionBlockKind.warmUp,
            minutes: 10,
            zone: 1,
          ),
          SessionBlockModel(kind: SessionBlockKind.main, minutes: 30, zone: 2),
          SessionBlockModel(
            kind: SessionBlockKind.coolDown,
            minutes: 5,
            zone: 1,
          ),
        ],
        modes: const [SessionMode.outdoor],
        status: SessionStatus.done,
        doneAt: day(-3).add(const Duration(hours: 7)),
      ),
      PlannedSessionModel(
        id: 'sesion-saltada',
        name: 'Fondo en bici',
        sport: GoalSport.cycling,
        date: day(-1),
        minutes: 90,
        tss: 120,
        distanceKm: 40,
        blocks: const [
          SessionBlockModel(
            kind: SessionBlockKind.warmUp,
            minutes: 15,
            zone: 1,
          ),
          SessionBlockModel(kind: SessionBlockKind.main, minutes: 65, zone: 2),
          SessionBlockModel(
            kind: SessionBlockKind.coolDown,
            minutes: 10,
            zone: 1,
          ),
        ],
        status: SessionStatus.skipped,
      ),
      PlannedSessionModel(
        id: 'sesion-manana',
        name: 'Rodaje suave',
        sport: GoalSport.running,
        date: day(1),
        minutes: 40,
        tss: 45,
        distanceKm: 6.5,
        blocks: const [
          SessionBlockModel(
            kind: SessionBlockKind.warmUp,
            minutes: 10,
            zone: 1,
          ),
          SessionBlockModel(kind: SessionBlockKind.main, minutes: 25, zone: 2),
          SessionBlockModel(
            kind: SessionBlockKind.coolDown,
            minutes: 5,
            zone: 1,
          ),
        ],
        modes: const [SessionMode.outdoor],
      ),
      ..._history(monday),
    ];
  }

  /// Semana tipo del plan: (día desde el lunes, nombre, deporte, minutos,
  /// TSS, km, zona principal).
  static const _template = [
    (0, 'Rodaje Z2', GoalSport.running, 90, 75, 15.0, 2),
    (2, 'Series VO2 máx', GoalSport.running, 70, 95, 11.0, 5),
    (3, 'Tempo en bici', GoalSport.cycling, 60, 70, 27.0, 3),
    (5, 'Fondo largo', GoalSport.cycling, 150, 120, 70.0, 2),
  ];

  /// Cuatro semanas pasadas (casi todo hecho, alguna saltada) y la próxima
  /// planificada.
  static List<PlannedSessionModel> _history(DateTime monday) => [
    for (var w = -4; w <= 1; w++)
      if (w != 0)
        for (final (i, t) in _template.indexed)
          PlannedSessionModel(
            id: 'sesion-s${w + 4}-$i',
            name: t.$2,
            sport: t.$3,
            date: DateTime(
              monday.year,
              monday.month,
              monday.day + w * 7 + t.$1,
            ),
            // Cada semana varía un poco.
            minutes: t.$4 + (w.abs() % 3) * 10,
            tss: t.$5 + (w.abs() % 3) * 8,
            distanceKm: t.$6,
            blocks: [
              const SessionBlockModel(
                kind: SessionBlockKind.warmUp,
                minutes: 10,
                zone: 1,
              ),
              SessionBlockModel(
                kind: SessionBlockKind.main,
                minutes: t.$4 + (w.abs() % 3) * 10 - 20,
                zone: t.$7,
              ),
              const SessionBlockModel(
                kind: SessionBlockKind.coolDown,
                minutes: 10,
                zone: 1,
              ),
            ],
            status: w > 0
                ? SessionStatus.planned
                : (i == 2 && w.isEven)
                ? SessionStatus.skipped
                : SessionStatus.done,
            doneAt: w < 0 && !(i == 2 && w.isEven)
                ? DateTime(
                    monday.year,
                    monday.month,
                    monday.day + w * 7 + t.$1,
                    7,
                  )
                : null,
          ),
  ];

  // ── Utilidades ────────────────────────────────────────────────────────

  Future<void> _delay() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
  }

  Future<void> _load() async {
    await _delay();
    if (failLoads) throw const GoalsException(GoalsException.network);
  }

  Future<void> _save() async {
    await _delay();
    if (failSaves) throw const GoalsException(GoalsException.network);
  }

  DateTime _today() {
    final now = _now();
    return DateTime(now.year, now.month, now.day);
  }

  void _join(String id) {
    final previous = _joinedGoalId;
    if (previous != null && _goals.containsKey(previous)) {
      _goals[previous] = _goals[previous]!.copyWith(joined: false);
    }
    _joinedGoalId = id;
    _planStartedOn = _today();
  }

  GoalModel _goal(String id) =>
      _goals[id] ?? (throw const GoalsException(GoalsException.notFound));

  PlannedSessionModel _session(String id) =>
      _sessions[id] ?? (throw const GoalsException(GoalsException.notFound));

  static const _stopWords = {'de', 'del', 'la', 'el', 'los', 'las', 'y', 'en'};

  static Set<String> _tokens(String name) => {
    for (final w in GoalValidators.normalize(name).split(' '))
      if (w.length > 2 && !_stopWords.contains(w) && int.tryParse(w) == null) w,
  };

  /// Nombre sin el año final («Maratón de Medellín 2027»).
  static ({String name, int? year}) _splitYear(String name) {
    final m = RegExp(r'^(.*?)\s+(\d{4})$').firstMatch(name.trim());
    return m == null
        ? (name: name, year: null)
        : (name: m[1]!, year: int.parse(m[2]!));
  }

  // ── Objetivos ─────────────────────────────────────────────────────────

  @override
  Future<List<GoalModel>> searchGoals(String query) async {
    await _load();
    final q = GoalValidators.normalize(query);
    return [
      for (final g in _goals.values)
        if (q.isEmpty || GoalValidators.normalize(g.name).contains(q)) g,
    ]..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  Future<GoalModel> fetchGoal(String id) async {
    await _load();
    return _goal(id);
  }

  @override
  Future<GoalRankingModel> fetchRanking(
    String goalId,
    RankingMetric metric,
  ) async {
    await _load();
    _goal(goalId);
    return _rankings[goalId]?[metric] ?? const GoalRankingModel(entries: []);
  }

  @override
  Future<GoalModel?> fetchJoinedGoal() async {
    await _load();
    final id = _joinedGoalId;
    return id == null ? null : _goals[id];
  }

  @override
  Future<ActiveGoalModel?> fetchActiveGoal() async {
    await _load();
    final id = _joinedGoalId;
    final goal = id == null ? null : _goals[id];
    if (goal == null) return null;
    return ActiveGoalModel(goal: goal, planStartedOn: _planStartedOn!);
  }

  @override
  Future<GoalModel> joinGoal(String id) async {
    await _save();
    final joined = _goal(id).copyWith(joined: true);
    _join(id);
    _goals[id] = joined;
    return joined;
  }

  @override
  Future<List<GoalModel>> findSimilar(String name) async {
    await _load();
    final words = _tokens(name);
    return [
      for (final g in _goals.values)
        if (_tokens(g.name).intersection(words).isNotEmpty) g,
    ];
  }

  @override
  Future<GoalModel> createGoal({
    required String name,
    required DateTime date,
    required double distanceKm,
    required String city,
    required GoalSport sport,
    RaceRouteModel? route,
  }) async {
    await _save();
    final split = _splitYear(name);
    final key = GoalValidators.normalize(split.name);
    final year = split.year ?? date.year;
    final duplicate = _goals.values.any(
      (g) => GoalValidators.normalize(g.name) == key && g.date.year == year,
    );
    if (duplicate) throw const GoalsException(GoalsException.alreadyInCatalog);
    final goal = GoalModel(
      id: 'g-nuevo-${++_created}',
      name: name.trim(),
      sport: sport,
      date: date,
      city: city.trim(),
      distanceKm: distanceKm,
      elevationGainM: route?.elevationGainM,
      origin: GoalOrigin.athlete,
      route: route,
    );
    _goals[goal.id] = goal;
    return goal;
  }

  // ── Mi propia carrera ─────────────────────────────────────────────────

  @override
  Future<List<RaceRouteModel>> searchRoutes(String raceName) async {
    await _load();
    final q = GoalValidators.normalize(raceName);
    bool has(List<String> words) => words.any(q.contains);
    if (has(['etapas', 'multideporte', 'triatlon', 'duatlon'])) {
      throw const GoalsException(GoalsException.unsupportedFormat);
    }
    if (has(['oriente', 'gran fondo'])) {
      return [
        _route('Ruta oficial 2027', 120, 2100, base: 1900),
        _route('Ruta corta', 80, 1300, base: 1900),
      ];
    }
    if (has(['medellin'])) {
      return [_route('Ruta oficial 2027', 42.2, 480, base: 1480)];
    }
    if (has(['letras'])) {
      return [_route('Mariquita · Alto de Letras', 80, 3800, base: 500)];
    }
    throw const GoalsException(GoalsException.raceNotFound);
  }

  @override
  Future<SavedRaceModel> saveOwnRace({
    required String name,
    required DateTime date,
    required GoalSport sport,
    required double distanceKm,
    required int startHour,
    required int startMinute,
    RaceRouteModel? route,
    int? elevationGainM,
  }) async {
    await _save();
    final goal = GoalModel(
      id: 'g-propia-${++_created}',
      name: name.trim(),
      sport: sport,
      date: date,
      city: '',
      distanceKm: route?.distanceKm ?? distanceKm,
      elevationGainM: route?.elevationGainM ?? elevationGainM,
      origin: GoalOrigin.athlete,
      route: route,
      joined: true,
    );
    _join(goal.id);
    _goals[goal.id] = goal;
    return SavedRaceModel(
      goal: goal,
      startHour: startHour,
      startMinute: startMinute,
      weekHours: const [1, 2, 0, 1.5, 2, 3, 0],
      planOpensOn: DateTime(date.year, date.month, date.day - 30),
    );
  }

  // ── Plan de carrera ───────────────────────────────────────────────────

  @override
  Future<RacePlanModel> generatePlan({
    required String goalId,
    required double weightKg,
    RaceRouteModel? route,
  }) async {
    await _save();
    final goal = _goal(goalId);
    final plan = _buildPlan(goal, weightKg, route ?? goal.route);
    _plans[goalId] = plan;
    _weights[goalId] = weightKg;
    return plan;
  }

  final Map<String, double> _weights = {};

  @override
  Future<RacePlanModel> fetchPlan(String goalId) async {
    await _load();
    return _plans[goalId] ??
        (throw const GoalsException(GoalsException.notFound));
  }

  @override
  Future<RacePlanModel> regeneratePlan(String goalId) async {
    await _save();
    final current =
        _plans[goalId] ?? (throw const GoalsException(GoalsException.notFound));
    if (current.regenerationsLeft <= 0) {
      throw const GoalsException(GoalsException.quotaExhausted);
    }
    final left = current.regenerationsLeft - 1;
    final goal = _goal(goalId);
    final plan = _buildPlan(
      goal,
      _weights[goalId] ?? GoalValidators.defaultWeightKg,
      goal.route,
      variation: RacePlan.maxRegenerations - left,
    ).copyWith(regenerationsLeft: left, raceDate: current.raceDate);
    _plans[goalId] = plan;
    return plan;
  }

  @override
  Future<RacePlanModel> changeRaceDate(String goalId, DateTime date) async {
    await _save();
    final current =
        _plans[goalId] ?? (throw const GoalsException(GoalsException.notFound));
    _goals[goalId] = _goal(goalId).copyWith(date: date);
    final plan = current.copyWith(raceDate: date);
    _plans[goalId] = plan;
    return plan;
  }

  /// Plan simulado: ritmo según deporte, distancia, desnivel y peso; tres
  /// tramos (salida contenida, ritmo y cierre), dos hitos y una toma por
  /// hora. El Maratón de Medellín a 68 kg da 3 h 40 min a 5:13 /km.
  static RacePlanModel _buildPlan(
    GoalModel goal,
    double weightKg,
    RaceRouteModel? route, {
    int variation = 0,
  }) {
    final km = route?.distanceKm ?? goal.distanceKm;
    final gain = route?.elevationGainM ?? goal.elevationGainM ?? 0;
    final running = goal.sport == GoalSport.running;
    final int pace;
    if (running) {
      pace =
          287 +
          (km * 0.4).round() +
          (gain / 100).round() +
          ((weightKg - 60) / 2).round() -
          variation;
    } else {
      final speed =
          32 - (gain / km) * 0.4 - (weightKg - 60) * 0.05 + variation * 0.2;
      pace = (3600 / speed).round();
    }
    final n = km.round();
    final a = (n * 0.24).round(), b = (n * 0.71).round();
    int at(double f) => (pace * (1 + f)).round();
    final total = (pace * km).round();
    final hours = (total / 3600).ceil();
    return RacePlanModel(
      goalId: goal.id,
      goalName: goal.name,
      sport: goal.sport,
      raceDate: goal.date,
      distanceKm: km,
      targetTimeSeconds: total,
      paceSeconds: pace,
      segments: [
        RaceSegmentModel(fromKm: 1, toKm: a, paceSeconds: at(-0.025)),
        RaceSegmentModel(fromKm: a + 1, toKm: b, paceSeconds: at(0.006)),
        RaceSegmentModel(fromKm: b + 1, toKm: n, paceSeconds: at(0.054)),
      ],
      milestones: [
        RaceMilestoneModel(
          km: (n / 2).round(),
          fuel: RaceFuel.gel,
          waterMl: 250,
        ),
        RaceMilestoneModel(km: (n * 0.83).round(), fuel: RaceFuel.caffeineGel),
      ],
      hydration: [
        for (var h = 1; h <= hours; h++)
          HydrationHourModel(hour: h, ml: 500, electrolytes: true),
      ],
      nutrition: [
        for (var h = 1; h <= hours; h++)
          NutritionHourModel(hour: h, gels: running ? 1 : 2, gramsPerGel: 25),
      ],
    );
  }

  // ── Sesiones ──────────────────────────────────────────────────────────

  @override
  Future<List<PlannedSessionModel>> fetchWeekSessions() {
    final monday = weekStartOf(_today());
    return fetchSessionsBetween(
      monday,
      DateTime(monday.year, monday.month, monday.day + 7),
    );
  }

  @override
  Future<List<PlannedSessionModel>> fetchSessionsBetween(
    DateTime from,
    DateTime to,
  ) async {
    await _load();
    return [
      for (final s in _sessions.values)
        if (!s.date.isBefore(from) && s.date.isBefore(to)) s,
    ]..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  Future<PlannedSessionModel> skip(String id) async {
    await _save();
    final skipped = _session(id).copyWith(
      status: SessionStatus.skipped,
      previousStatus: () => null,
      doneAt: () => null,
    );
    _sessions[id] = skipped;
    return skipped;
  }

  @override
  Future<PlannedSessionModel> fetchSession(String id) async {
    await _load();
    return _session(id);
  }

  @override
  Future<PlannedSessionModel> markDone(String id) async {
    await _save();
    final s = _session(id);
    final done = s.copyWith(
      status: SessionStatus.done,
      previousStatus: () => s.status,
      doneAt: _now,
    );
    _sessions[id] = done;
    return done;
  }

  @override
  Future<PlannedSessionModel> undoDone(String id) async {
    await _save();
    final s = _session(id);
    if (!s.toEntity().canUndo(_now())) {
      throw const GoalsException(GoalsException.network);
    }
    final undone = s.copyWith(
      status: s.previousStatus ?? SessionStatus.planned,
      previousStatus: () => null,
      doneAt: () => null,
    );
    _sessions[id] = undone;
    return undone;
  }

  @override
  Future<PlannedSessionModel> reschedule(String id, DateTime date) async {
    await _save();
    if (tier != SubscriptionTier.premium) {
      throw const GoalsException(GoalsException.premiumRequired);
    }
    final moved = _session(id).copyWith(date: date);
    _sessions[id] = moved;
    return moved;
  }

  @override
  Future<PlannedSessionModel> adjust(
    String id, {
    int? tss,
    int? minutes,
    DateTime? date,
  }) async {
    await _save();
    final adjusted = _session(id)
        .copyWith(tss: tss, minutes: minutes, date: date);
    _sessions[id] = adjusted;
    return adjusted;
  }

  @override
  Future<void> sendToDevice(String id, SessionMode mode) async {
    await _save();
    _session(id);
    if (tier == SubscriptionTier.free) {
      throw const GoalsException(GoalsException.premiumRequired);
    }
    if (failSend) throw const GoalsException(GoalsException.network);
  }

  // ── Suscripción ───────────────────────────────────────────────────────

  @override
  Future<SubscriptionTier> fetchTier() async {
    await _load();
    return tier;
  }

  @override
  Future<SubscriptionTier> startPremium() async {
    await _save();
    return tier = SubscriptionTier.premium;
  }
}
