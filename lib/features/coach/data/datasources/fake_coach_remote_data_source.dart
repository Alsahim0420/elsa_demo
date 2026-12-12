import 'dart:async';

import '../../domain/entities/coach_agent.dart';
import '../../domain/entities/coach_message.dart';
import '../../domain/entities/coach_quota.dart';
import '../../domain/entities/plan_adjustment.dart';
import '../models/coach_models.dart';
import 'coach_exception.dart';
import 'coach_remote_data_source.dart';

/// Backend simulado del coach: responde por partes con pausas cortas
/// ([latency] entre trozos). Equipo: Mateo Restrepo (Coach IA), Valentina
/// Ríos (Nutricionista IA) y Tomás Herrera (Bienestar IA). Cada agente
/// empieza sin historial ni estilo (se ve el selector de estilo).
///
/// Mensajes de prueba (sin importar mayúsculas ni tildes):
///
/// - «suavizar», «dormí mal» o «cansado» → respuesta con la propuesta
///   «Suavizar» de la sesión del contexto (carga y duración al 75 %).
/// - «mover» o «cambiar» → propuesta de mover la sesión al día siguiente.
/// - «descansar» → propuesta de descanso (la sesión queda omitida).
/// - «hola» o «ideas» → respuesta con sugerencias rápidas.
/// - «resumen» → tarjeta con el resumen de la sesión.
/// - «métricas» o «ftp» → tarjeta de métricas.
/// - «receta» → sin Premium, tarjeta «solo Premium» (COA-010); con
///   Premium, una receta en texto con viñetas.
/// - «error» → la respuesta se corta a la mitad (`interrupted`); al
///   reenviar el mismo mensaje llega completa.
/// - «sin conexión» u «offline» → el coach no está disponible (`offline`).
///   También [offline] = `true` para todos los mensajes.
/// - «prohibido» → el mensaje se rechaza (`rejected`, sin reenviar).
/// - Cualquier otro → respuesta normal de texto.
///
/// Cupo: 1 mensaje al día en Free y 15 en Premium (se cuenta al terminar la
/// respuesta; vuelve a medianoche). Al agotarse responde `quota_exceeded`.
/// [usedToday] fija los mensajes ya usados hoy. [failDelete] hace fallar
/// «Borrar historial».
class FakeCoachRemoteDataSource implements CoachRemoteDataSource {
  FakeCoachRemoteDataSource({
    this.latency = const Duration(milliseconds: 60),
    this.openLatency = const Duration(milliseconds: 400),
    this.offline = false,
    this.failDelete = false,
    int usedToday = 0,
    DateTime Function()? now,
  }) : _used = usedToday,
       _now = now ?? DateTime.now;

  /// Pausa entre trozos de la respuesta.
  final Duration latency;

  /// Pausa al cargar el equipo o una conversación.
  final Duration openLatency;
  bool offline;
  bool failDelete;
  final DateTime Function() _now;

  int _used;
  var _seq = 0;
  final Map<String, CoachStyle> _styles = {};
  final Map<String, List<CoachMessageModel>> _history = {};
  final Set<String> _cancelled = {};

  /// Mensajes con «error» que ya se cortaron una vez.
  final Set<String> _failedOnce = {};

  static const team = [
    CoachAgentModel(
      id: CoachAgent.coachId,
      name: 'Mateo Restrepo',
      role: CoachAgentRole.coach,
    ),
    CoachAgentModel(
      id: 'nutricion',
      name: 'Valentina Ríos',
      role: CoachAgentRole.nutritionist,
    ),
    CoachAgentModel(
      id: 'bienestar',
      name: 'Tomás Herrera',
      role: CoachAgentRole.wellbeing,
    ),
  ];

  Future<void> _wait(Duration d) async {
    if (d > Duration.zero) await Future<void>.delayed(d);
  }

  CoachAgentModel _agent(String id) => team.firstWhere(
    (a) => a.id == id,
    orElse: () => throw const CoachException(CoachException.notFound),
  );

  CoachQuotaModel _quota(bool premium) {
    final n = _now();
    return CoachQuotaModel(
      used: _used,
      limit: premium ? CoachQuota.premiumLimit : CoachQuota.freeLimit,
      resetsAt: DateTime(n.year, n.month, n.day + 1),
    );
  }

  String _id(String prefix) => '$prefix-${++_seq}';

  @override
  Future<List<CoachAgentModel>> fetchTeam() async {
    await _wait(openLatency);
    return team;
  }

  @override
  Future<CoachConversationModel> fetchConversation(
    String agentId, {
    required bool premium,
  }) async {
    await _wait(openLatency);
    if (offline) throw const CoachException(CoachException.offline);
    return CoachConversationModel(
      agent: _agent(agentId),
      style: _styles[agentId],
      messages: List.of(_history[agentId] ?? const []),
      quota: _quota(premium),
    );
  }

  @override
  Future<CoachMessageModel> saveStyle(String agentId, CoachStyle style) async {
    await _wait(latency);
    final agent = _agent(agentId);
    _styles[agentId] = style;
    final greeting = CoachMessageModel(
      id: _id('m'),
      role: CoachRole.coach,
      text: _greeting(agent, style),
      sentAt: _now(),
      suggestions: _starterSuggestions(agent.role),
    );
    (_history[agentId] ??= []).add(greeting);
    return greeting;
  }

  @override
  Stream<CoachReplyChunkModel> sendMessage(
    CoachSendRequestModel request,
  ) async* {
    final agent = _agent(request.agentId);
    final text = _normalize(request.text);
    await _wait(latency);
    if (offline || _has(text, ['sin conexion', 'offline'])) {
      throw const CoachException(CoachException.offline);
    }
    if (_has(text, ['prohibido'])) {
      throw const CoachException(CoachException.rejected);
    }
    final quota = _quota(request.premium);
    if (quota.used >= quota.limit) {
      throw CoachException(CoachException.quotaExceeded, quota: quota);
    }

    // El mensaje de la persona queda en el historial (una sola vez aunque
    // se reenvíe).
    final history = _history[request.agentId] ??= [];
    if (!history.any((m) => m.id == request.messageId)) {
      history.add(
        CoachMessageModel(
          id: request.messageId,
          role: CoachRole.user,
          text: request.text,
          sentAt: _now(),
        ),
      );
    }

    final reply = _reply(agent, request, text);
    final id = _id('m');
    final at = _now();
    _cancelled.remove(request.agentId);
    yield CoachReplyChunkModel.started(id, at);

    final buffer = StringBuffer();
    var completed = false;
    try {
      final parts = _chunks(reply.text);
      for (var i = 0; i < parts.length; i++) {
        await _wait(latency);
        if (_cancelled.contains(request.agentId)) return;
        if (reply.failHalfway && i == parts.length ~/ 2) {
          throw const CoachException(CoachException.interrupted);
        }
        buffer.write(parts[i]);
        yield CoachReplyChunkModel.delta(parts[i]);
      }
      if (reply.suggestions.isNotEmpty) {
        yield CoachReplyChunkModel.suggestions(reply.suggestions);
      }
      if (reply.card != null) yield CoachReplyChunkModel.card(reply.card!);
      _used++;
      completed = true;
      yield CoachReplyChunkModel.done(_quota(request.premium));
    } finally {
      // Lo que alcanzó a llegar queda en el historial.
      if (buffer.isNotEmpty) {
        history.add(
          CoachMessageModel(
            id: id,
            role: CoachRole.coach,
            text: buffer.toString(),
            sentAt: at,
            status: completed
                ? CoachMessageStatus.done
                : CoachMessageStatus.cancelled,
            suggestions: completed ? reply.suggestions : const [],
            card: completed ? reply.card : null,
          ),
        );
      }
    }
  }

  @override
  Future<void> cancel(String agentId) async => _cancelled.add(agentId);

  @override
  Future<void> updateProposal(
    String agentId,
    String proposalId,
    ProposalStatus status,
  ) async {
    await _wait(latency);
    final history = _history[agentId] ?? [];
    for (var i = 0; i < history.length; i++) {
      final card = history[i].card;
      if (card?.proposal?.id == proposalId) {
        history[i] = history[i].withCard(
          card!.withProposal(card.proposal!.withStatus(status)),
        );
      }
    }
  }

  @override
  Future<void> deleteHistory(String agentId) async {
    await _wait(openLatency);
    if (failDelete) throw const CoachException(CoachException.server);
    _history.remove(agentId);
    _styles.remove(agentId);
  }

  // ── Respuestas ────────────────────────────────────────────────────────

  _FakeReply _reply(
    CoachAgentModel agent,
    CoachSendRequestModel request,
    String text,
  ) {
    final style = _styles[agent.id] ?? CoachStyle.friendly;
    final open = _opener(style);
    final session = request.session;
    final name = request.firstName;

    if (_has(text, ['error'])) {
      return _FakeReply(
        '${open}Estoy revisando tu semana para darte una respuesta '
        'completa con los datos de tus últimas sesiones.',
        failHalfway: _failedOnce.add(request.messageId),
      );
    }
    if (session != null && _has(text, ['suaviz', 'dormi mal', 'cansad'])) {
      final tss = (session.tss * 0.75).round();
      final minutes = ((session.minutes * 0.75) / 5).round() * 5;
      return _FakeReply(
        '${open}Entiendo. Te propongo **bajar la intensidad** de la sesión: '
        '$minutes min en lugar de ${session.minutes}. Si las piernas siguen '
        'cargadas, cámbiala por descanso.',
        card: CoachCardModel(
          type: CoachCardModel.proposalType,
          proposal: PlanAdjustmentProposalModel(
            id: _id('p'),
            kind: PlanAdjustmentKind.soften,
            sessionId: session.id,
            plannedTss: session.tss,
            proposedTss: tss,
            proposedMinutes: minutes,
            explanation:
                'Bajamos la intensidad de esta sesión. Nada cambia sin '
                'confirmar.',
          ),
        ),
      );
    }
    if (session != null && _has(text, ['mover', 'cambiar'])) {
      final d = session.date;
      return _FakeReply(
        '${open}Podemos moverla un día. Así llegas con más energía.',
        card: CoachCardModel(
          type: CoachCardModel.proposalType,
          proposal: PlanAdjustmentProposalModel(
            id: _id('p'),
            kind: PlanAdjustmentKind.move,
            sessionId: session.id,
            plannedTss: session.tss,
            proposedTss: session.tss,
            newDate: DateTime(d.year, d.month, d.day + 1),
            explanation:
                'Movemos la sesión al día siguiente. Nada cambia sin '
                'confirmar.',
          ),
        ),
      );
    }
    if (session != null && _has(text, ['descans'])) {
      return _FakeReply(
        '${open}Descansar también es entrenar. Te propongo omitir la '
        'sesión de hoy.',
        card: CoachCardModel(
          type: CoachCardModel.proposalType,
          proposal: PlanAdjustmentProposalModel(
            id: _id('p'),
            kind: PlanAdjustmentKind.rest,
            sessionId: session.id,
            plannedTss: session.tss,
            proposedTss: 0,
            explanation: 'Hoy descansas. Nada cambia sin confirmar.',
          ),
        ),
      );
    }
    if (_has(text, ['resumen']) && session != null) {
      return _FakeReply(
        '${open}Este es el resumen de tu sesión.',
        card: CoachCardModel(
          type: CoachCardModel.sessionSummaryType,
          title: session.name ?? 'Sesión de hoy',
          minutes: session.minutes,
          tss: session.tss,
          zone: 2,
        ),
      );
    }
    if (_has(text, ['metricas', 'ftp'])) {
      return _FakeReply(
        '${open}Así vas esta semana:',
        card: const CoachCardModel(
          type: CoachCardModel.metricsType,
          title: 'Tus métricas',
          metrics: [
            CoachMetricModel(label: 'FTP', value: '250 W'),
            CoachMetricModel(label: 'Carga semanal', value: 'TSS 420'),
            CoachMetricModel(label: 'Sueño', value: '7 h 10 min'),
          ],
        ),
      );
    }
    if (_has(text, ['receta'])) {
      if (!request.premium) {
        return const _FakeReply(
          'Las recetas a tu medida son parte de Premium.',
          card: CoachCardModel(type: CoachCardModel.premiumRequiredType),
        );
      }
      return _FakeReply(
        '${open}Para recuperar hoy:\n'
        '- **Arepa** con huevo y aguacate\n'
        '- Jugo de guayaba sin azúcar\n'
        '- Un puñado de nueces',
      );
    }
    if (_has(text, ['hola', 'ideas'])) {
      return _FakeReply(
        '$open${name == null ? '¡Hola!' : '¡Hola, $name!'} ¿En qué te '
        'ayudo hoy?',
        suggestions: _starterSuggestions(agent.role),
      );
    }
    return _FakeReply(
      '${open}Mañana toca rodaje suave de 60 min en zona 2. Si las piernas '
      'siguen cargadas, cámbialo por descanso.',
    );
  }

  static String _greeting(CoachAgentModel agent, CoachStyle style) {
    final who = switch (agent.role) {
      CoachAgentRole.coach => 'tu coach',
      CoachAgentRole.nutritionist => 'tu nutricionista',
      CoachAgentRole.wellbeing => 'tu guía de bienestar',
    };
    return '${_opener(style)}Soy ${agent.name}, $who. Pregúntame lo que '
        'quieras sobre tu plan.';
  }

  static String _opener(CoachStyle style) => switch (style) {
    CoachStyle.motivator => '¡Vamos! ',
    CoachStyle.technical => '',
    CoachStyle.friendly => '',
    CoachStyle.strict => 'Sin excusas. ',
  };

  static List<String> _starterSuggestions(CoachAgentRole role) =>
      switch (role) {
        CoachAgentRole.coach => const [
          '¿Puedo suavizar la sesión de hoy?',
          '¿Cómo voy esta semana?',
          'Quiero mover la sesión',
        ],
        CoachAgentRole.nutritionist => const [
          'Dame una receta',
          '¿Qué como antes de entrenar?',
        ],
        CoachAgentRole.wellbeing => const [
          'Dormí mal',
          '¿Cómo mejoro mi sueño?',
        ],
      };

  /// Trozos de unas tres palabras (con su espacio).
  static List<String> _chunks(String text) {
    final words = RegExp(r'\S+\s*').allMatches(text).map((m) => m[0]!);
    final out = <String>[];
    final b = StringBuffer();
    var n = 0;
    for (final w in words) {
      b.write(w);
      if (++n == 3) {
        out.add(b.toString());
        b.clear();
        n = 0;
      }
    }
    if (b.isNotEmpty) out.add(b.toString());
    return out;
  }

  static bool _has(String text, List<String> keys) => keys.any(text.contains);

  static String _normalize(String s) {
    const from = 'áéíóúüñ';
    const to = 'aeiouun';
    final lower = s.toLowerCase();
    final b = StringBuffer();
    for (final ch in lower.split('')) {
      final i = from.indexOf(ch);
      b.write(i < 0 ? ch : to[i]);
    }
    return b.toString();
  }
}

class _FakeReply {
  const _FakeReply(
    this.text, {
    this.suggestions = const [],
    this.card,
    this.failHalfway = false,
  });

  final String text;
  final List<String> suggestions;
  final CoachCardModel? card;
  final bool failHalfway;
}
