import '../../domain/entities/staff.dart';
import '../models/staff_models.dart';
import 'staff_remote_data_source.dart';

/// Servidor de staff simulado. Sirve igual para todas las cuentas de prueba
/// (la sesión de Google entra como Laura Gómez); la persona con sesión es
/// «yo». Las fechas son relativas a hoy.
///
/// **Mis roles**
/// - «Club Ciclístico Sabana» ([sabanaId], club): soy **Admin** junto a
///   Andrés Rojas. Hay gente en todos los roles y 20 de recepción más
///   (27 en total, páginas de 10). Coaches: Mateo Vargas (3 deportistas) y
///   Camila Torres (2); 3 deportistas sin coach.
/// - «Elsa Club» ([elsaId], club): soy **Coach**, con 4 deportistas a cargo
///   y 2 sin coach. Sofía Duarte es la **única admin**.
/// - «ELSA» ([orgId], la organización): soy **Recepción** (valido
///   entradas; no invito ni cambio roles).
///
/// **Invitaciones de Sabana**: vigente (Julián Mora, Organizador), una que
/// **vence mañana**, una **vencida**, una **usada**, una **rechazada** y
/// una **revocada**.
///
/// **Invitación para mí**: Carlos Ríos me invita a «Club Gran Fondo» como
/// **Organizador** ([myInviteId], código `ELSA-GF24`). Aceptarla me suma
/// ese ámbito. Otros códigos: `ELSA-OLD1` (**vencida**), `ELSA-USED`
/// (**ya usada**), `ELSA-BYE1` (**revocada**); cualquier otro con formato
/// válido, **no existe**.
///
/// **Para ver errores en el simulador**
/// - Cambiar el rol o sacar a **Mateo Vargas**: el backend responde **sin
///   permiso** (se revierte y se recargan mis roles).
/// - Sacar a **Felipe Ortiz** falla y vuelve a la lista.
/// - Invitar a `andres.rojas@correo.com` (ya es del equipo), a
///   `julian.mora@correo.com` (ya invitado) o a un correo con `fallar`.
/// - Un aviso con `fallar` no se envía.
///
/// **Staff de puerta**: «Rodada del club hoy» (`ev-hoy`, de Sabana) tiene a
/// Felipe Ortiz.
///
/// **Para pruebas**: [failLoads], [failMore], [failSaves], [offline],
/// [forbidAll] (el backend niega toda acción) y [emptyWorld] (sin roles).
class FakeStaffRemoteDataSource implements StaffRemoteDataSource {
  FakeStaffRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    this.pageSize = 10,
    this.failLoads = false,
    this.failMore = false,
    this.failSaves = false,
    this.offline = false,
    this.forbidAll = false,
    bool emptyWorld = false,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _seed(emptyWorld);
  }

  final Duration latency;
  final int pageSize;
  bool failLoads;
  bool failMore;
  bool failSaves;
  bool offline;
  bool forbidAll;
  final DateTime Function() _now;

  static const orgId = 'org-elsa';
  static const sabanaId = 'c-sabana';
  static const elsaId = 'c-elsa';
  static const granFondoId = 'c-granfondo';
  static const myInviteId = 'si-mine';
  static const myInviteCode = 'ELSA-GF24';
  static const expiredCode = 'ELSA-OLD1';
  static const usedCode = 'ELSA-USED';
  static const revokedCode = 'ELSA-BYE1';
  static const forbiddenId = 's-mateo';
  static const removeFailsId = 's-felipe';
  static const doorEventId = 'ev-hoy';
  static const failWord = 'fallar';

  /// Marca de «yo» en los datos sembrados (se traduce a mi id).
  static const _me = '@me';
  String _meId = _me;
  String _meName = '';

  final Map<String, StaffScopeModel> _scopes = {};
  final Map<String, StaffRole> _mine = {};
  final Map<String, List<StaffMemberModel>> _others = {};
  final Map<String, List<StaffInviteModel>> _invites = {};
  final List<StaffInviteModel> _forMe = [];
  final Map<String, List<StaffAthleteModel>> _athletes = {};
  final Map<String, (String, List<String>)> _door = {};
  int _ids = 0;

  // ── Siembra ─────────────────────────────────────────────────────────────

  static String _email(String name) {
    const from = 'áéíóúüñ', to = 'aeiouun';
    var out = name.trim().toLowerCase();
    for (var i = 0; i < from.length; i++) {
      out = out.replaceAll(from[i], to[i]);
    }
    return '${out.replaceAll(' ', '.')}@correo.com';
  }

  StaffMemberModel _member(
    String id,
    String name,
    StaffRole role, {
    int monthsAgo = 6,
  }) => StaffMemberModel(
    person: StaffPersonModel(id: id, name: name),
    email: _email(name),
    role: role,
    since: _now().subtract(Duration(days: 30 * monthsAgo)),
  );

  StaffPersonModel _person(String id, String name) =>
      StaffPersonModel(id: id, name: name);

  static const _extra = [
    'Juliana Gómez', 'Sebastián Ríos', 'Manuela Castaño', 'Tomás Salazar', //
    'Isabela Quintero', 'Nicolás Mesa', 'Gabriela Arango', 'Samuel Patiño',
    'Mariana Uribe', 'David Zapata', 'Laura Lozano', 'Simón Vélez',
    'Antonia Suárez', 'Martín Gómez', 'Valentina Peña', 'Emilio Ríos',
    'Sara Castaño', 'Jacobo Salazar', 'Luciana Quintero', 'Pablo Mesa',
  ];

  void _seed(bool empty) {
    final now = _now();
    _scopes[granFondoId] = const StaffScopeModel(
      id: granFondoId,
      name: 'Club Gran Fondo',
    );
    _others[granFondoId] = [
      _member('s-carlos', 'Carlos Ríos', StaffRole.admin, monthsAgo: 14),
      _member('s-luisa', 'Luisa Fernanda Mesa', StaffRole.coach),
    ];
    final carlos = _person('s-carlos', 'Carlos Ríos');
    StaffInviteModel invite(
      String id,
      String code,
      String scopeId,
      String email,
      StaffRole role, {
      required StaffPersonModel by,
      int sentDaysAgo = 1,
      int? expiresInDays,
      StaffInviteStatus status = StaffInviteStatus.pending,
    }) {
      final sent = now.subtract(Duration(days: sentDaysAgo));
      return StaffInviteModel(
        id: id,
        code: code,
        scope: _scopes[scopeId]!,
        email: email,
        role: role,
        invitedBy: by,
        sentAt: sent,
        expiresAt: expiresInDays == null
            ? sent.add(const Duration(days: 7))
            : now.add(Duration(days: expiresInDays)),
        status: status,
      );
    }

    _forMe.addAll([
      invite(
        myInviteId,
        myInviteCode,
        granFondoId,
        'tu correo',
        StaffRole.organizer,
        by: carlos,
      ),
      invite(
        'si-old',
        expiredCode,
        granFondoId,
        'tu correo',
        StaffRole.coach,
        by: carlos,
        sentDaysAgo: 12,
      ),
      invite(
        'si-used',
        usedCode,
        granFondoId,
        'tu correo',
        StaffRole.reception,
        by: carlos,
        sentDaysAgo: 3,
        status: StaffInviteStatus.accepted,
      ),
      invite(
        'si-bye',
        revokedCode,
        granFondoId,
        'tu correo',
        StaffRole.reception,
        by: carlos,
        status: StaffInviteStatus.revoked,
      ),
    ]);
    if (empty) return;

    _scopes[orgId] = const StaffScopeModel(
      id: orgId,
      name: 'ELSA',
      kind: StaffScopeKind.organization,
    );
    _mine[orgId] = StaffRole.reception;
    _others[orgId] = [
      _member('s-andrea', 'Andrea Salazar', StaffRole.admin, monthsAgo: 24),
      _member('s-ricardo', 'Ricardo Peña', StaffRole.admin, monthsAgo: 20),
      _member('s-paula', 'Paula Mesa', StaffRole.organizer, monthsAgo: 10),
      _member('s-diego', 'Diego Arango', StaffRole.coach, monthsAgo: 8),
      _member('s-natalia', 'Natalia Uribe', StaffRole.reception),
    ];

    _scopes[sabanaId] = const StaffScopeModel(
      id: sabanaId,
      name: 'Club Ciclístico Sabana',
    );
    _mine[sabanaId] = StaffRole.admin;
    _others[sabanaId] = [
      _member('s-andres', 'Andrés Rojas', StaffRole.admin, monthsAgo: 18),
      _member('s-ana', 'Ana Restrepo', StaffRole.organizer, monthsAgo: 12),
      _member(forbiddenId, 'Mateo Vargas', StaffRole.coach, monthsAgo: 9),
      _member('s-camila', 'Camila Torres', StaffRole.coach, monthsAgo: 7),
      _member(removeFailsId, 'Felipe Ortiz', StaffRole.reception),
      _member('s-lucia', 'Lucía Herrera', StaffRole.reception, monthsAgo: 3),
      for (var i = 0; i < _extra.length; i++)
        _member(
          's-extra-$i',
          _extra[i],
          StaffRole.reception,
          monthsAgo: 1 + i % 5,
        ),
    ];
    final me = _person(_me, 'Yo');
    _invites[sabanaId] = [
      invite(
        'si-julian',
        'ELSA-7KQ2',
        sabanaId,
        'julian.mora@correo.com',
        StaffRole.organizer,
        by: me,
      ),
      invite(
        'si-valeria',
        'ELSA-V4LC',
        sabanaId,
        'valeria.cano@correo.com',
        StaffRole.reception,
        by: me,
        sentDaysAgo: 6,
        expiresInDays: 1,
      ),
      invite(
        'si-sofia',
        'ELSA-S0F1',
        sabanaId,
        'sofia.duarte@correo.com',
        StaffRole.coach,
        by: me,
        sentDaysAgo: 10,
      ),
      invite(
        'si-juan',
        'ELSA-JU4N',
        sabanaId,
        'juan.perez@correo.com',
        StaffRole.reception,
        by: me,
        sentDaysAgo: 20,
        status: StaffInviteStatus.accepted,
      ),
      invite(
        'si-daniela',
        'ELSA-D4NI',
        sabanaId,
        'daniela.cardenas@correo.com',
        StaffRole.coach,
        by: me,
        sentDaysAgo: 15,
        status: StaffInviteStatus.declined,
      ),
      invite(
        'si-felipe2',
        'ELSA-F3LI',
        sabanaId,
        'felipe.gomez@correo.com',
        StaffRole.organizer,
        by: me,
        sentDaysAgo: 4,
        status: StaffInviteStatus.revoked,
      ),
    ];
    StaffAthleteModel athlete(
      String id,
      String name,
      String? coach,
      String goal,
      int daysAgo,
    ) => StaffAthleteModel(
      person: _person(id, name),
      coachId: coach,
      goal: goal,
      lastActivityAt: now.subtract(Duration(days: daysAgo)),
    );
    _athletes[sabanaId] = [
      athlete('d-1', 'Carolina Ruiz', forbiddenId, 'Gran Fondo Medellín', 1),
      athlete('d-2', 'Esteban Mora', forbiddenId, 'Vuelta a la Sabana', 2),
      athlete('d-3', 'Paola Gil', forbiddenId, 'Clásica ELSA', 4),
      athlete('d-4', 'Ramiro León', 's-camila', 'Gran Fondo Medellín', 1),
      athlete('d-5', 'Tatiana Ramos', 's-camila', 'Subir La Calera', 6),
      athlete('d-6', 'Hernán Pino', null, 'Gran Fondo Medellín', 3),
      athlete('d-7', 'Silvia Cruz', null, 'Clásica ELSA', 9),
      athlete('d-8', 'Óscar Lima', null, '', 15),
    ];

    _scopes[elsaId] = const StaffScopeModel(id: elsaId, name: 'Elsa Club');
    _mine[elsaId] = StaffRole.coach;
    _others[elsaId] = [
      _member('s-sofia', 'Sofía Duarte', StaffRole.admin, monthsAgo: 30),
      _member('s-juan', 'Juan Pérez', StaffRole.organizer, monthsAgo: 11),
      _member('s-daniela', 'Daniela Cárdenas', StaffRole.reception),
    ];
    _athletes[elsaId] = [
      athlete('d-11', 'Andrés Rojas', _me, 'Gran Fondo Medellín', 1),
      athlete('d-12', 'Valeria Cano', _me, 'Clásica ELSA', 0),
      athlete('d-13', 'Julián Mora', _me, 'Vuelta a la Sabana', 5),
      athlete('d-14', 'Ana Restrepo', _me, '', 12),
      athlete('d-15', 'Mónica Prada', null, 'Gran Fondo Medellín', 2),
      athlete('d-16', 'Jorge Rincón', null, '', 20),
    ];
    _door[doorEventId] = (sabanaId, [removeFailsId]);
  }

  // ── Ayudas ──────────────────────────────────────────────────────────────

  Future<void> _wait({bool fail = false}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) throw const StaffException(StaffException.offline);
    if (fail) throw const StaffException(StaffException.failed);
  }

  Never _throw(String code) => throw StaffException(code);

  void _see(StaffPersonModel me) {
    _meId = me.id;
    _meName = me.name;
  }

  StaffPersonModel get _self => StaffPersonModel(id: _meId, name: _meName);

  String? _out(String? id) => id == _me ? _meId : id;
  String? _in(String? id) => id == _meId ? _me : id;

  StaffPersonModel _outPerson(StaffPersonModel p) =>
      p.id == _me ? _self : p;

  static String _plain(String v) {
    const from = 'áéíóúüñ', to = 'aeiouun';
    var out = v.trim().toLowerCase();
    for (var i = 0; i < from.length; i++) {
      out = out.replaceAll(from[i], to[i]);
    }
    return out;
  }

  (List<T>, String?) _page<T>(List<T> all, String? cursor) {
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = start + pageSize;
    return (
      all.skip(start).take(pageSize).toList(),
      end < all.length ? '$end' : null,
    );
  }

  int _athletesOf(String scopeId, String id) =>
      (_athletes[scopeId] ?? const [])
          .where((a) => a.coachId == _in(id))
          .length;

  StaffMemberModel _withAthletes(String scopeId, StaffMemberModel m) =>
      m.role == StaffRole.coach
      ? StaffMemberModel(
          person: m.person,
          email: m.email,
          role: m.role,
          since: m.since,
          athletes: _athletesOf(scopeId, m.person.id),
        )
      : m;

  /// Todo el equipo, yo incluido, ordenado por rol y nombre.
  List<StaffMemberModel> _team(String scopeId, StaffPersonModel? me) {
    final mine = _mine[scopeId];
    return [
      if (mine != null && me != null)
        _withAthletes(
          scopeId,
          StaffMemberModel(
            person: me,
            email: _email(me.name),
            role: mine,
            since: _now().subtract(const Duration(days: 300)),
          ),
        ),
      for (final m in _others[scopeId] ?? const <StaffMemberModel>[])
        _withAthletes(scopeId, m),
    ]..sort((a, b) {
      final r = a.role.index.compareTo(b.role.index);
      return r != 0 ? r : a.person.name.compareTo(b.person.name);
    });
  }

  StaffScopeModel _scope(String id) {
    final s = _scopes[id];
    if (s == null) _throw(StaffException.notFound);
    final others = _others[id] ?? const [];
    final mine = _mine[id];
    return StaffScopeModel(
      id: s.id,
      name: s.name,
      kind: s.kind,
      logoUrl: s.logoUrl,
      memberCount: others.length + (mine != null ? 1 : 0),
      adminCount:
          others.where((m) => m.role == StaffRole.admin).length +
          (mine == StaffRole.admin ? 1 : 0),
    );
  }

  StaffRole _myRole(String scopeId) {
    final r = _mine[scopeId];
    if (r == null) _throw(StaffException.forbidden);
    return r;
  }

  void _requireRole(String scopeId, bool Function(StaffRole) ok) {
    if (forbidAll || !ok(_myRole(scopeId))) _throw(StaffException.forbidden);
  }

  bool _lead(StaffRole r) => r == StaffRole.admin || r == StaffRole.organizer;

  StaffInviteModel _invite(String id) {
    for (final i in [..._forMe, for (final l in _invites.values) ...l]) {
      if (i.id == id) return i;
    }
    _throw(StaffException.notFound);
  }

  void _replaceInvite(StaffInviteModel updated) {
    for (final l in [_forMe, ..._invites.values]) {
      final i = l.indexWhere((x) => x.id == updated.id);
      if (i >= 0) l[i] = updated;
    }
  }

  StaffInviteModel _copyInvite(
    StaffInviteModel i, {
    StaffInviteStatus? status,
    DateTime? sentAt,
    DateTime? expiresAt,
  }) => StaffInviteModel(
    id: i.id,
    code: i.code,
    scope: _scopes[i.scope.id] == null ? i.scope : _scope(i.scope.id),
    email: i.email,
    role: i.role,
    invitedBy: _outPerson(i.invitedBy),
    sentAt: sentAt ?? i.sentAt,
    expiresAt: expiresAt ?? i.expiresAt,
    status: status ?? i.status,
  );

  void _checkUsable(StaffInviteModel i) {
    switch (i.status) {
      case StaffInviteStatus.accepted:
        _throw(StaffException.inviteUsed);
      case StaffInviteStatus.declined:
        _throw(StaffException.inviteDeclined);
      case StaffInviteStatus.revoked:
        _throw(StaffException.inviteRevoked);
      case StaffInviteStatus.pending:
        if (!_now().isBefore(i.expiresAt)) {
          _throw(StaffException.inviteExpired);
        }
    }
  }

  StaffMemberModel _other(String scopeId, String personId) {
    for (final m in _others[scopeId] ?? const <StaffMemberModel>[]) {
      if (m.person.id == personId) return m;
    }
    _throw(StaffException.notFound);
  }

  // ── Mis roles ───────────────────────────────────────────────────────────

  @override
  Future<List<StaffAssignmentModel>> fetchMine(StaffPersonModel me) async {
    _see(me);
    await _wait(fail: failLoads);
    return [
      for (final e in _mine.entries)
        StaffAssignmentModel(scope: _scope(e.key), role: e.value),
    ];
  }

  @override
  Future<List<StaffInviteModel>> fetchMyInvites(StaffPersonModel me) async {
    _see(me);
    await _wait(fail: failLoads);
    return [
      for (final i in _forMe)
        if (i.status == StaffInviteStatus.pending) _copyInvite(i),
    ];
  }

  // ── Equipo ──────────────────────────────────────────────────────────────

  @override
  Future<StaffMemberPageModel> fetchMembers(
    String scopeId,
    StaffPersonModel me, {
    String text = '',
    StaffRole? role,
    String? cursor,
  }) async {
    _see(me);
    await _wait(fail: cursor == null ? failLoads : failMore);
    _myRole(scopeId);
    final q = _plain(text);
    final all = [
      for (final m in _team(scopeId, me))
        if ((role == null || m.role == role) &&
            (q.isEmpty ||
                _plain(m.person.name).contains(q) ||
                _plain(m.email).contains(q)))
          m,
    ];
    final (items, next) = _page(all, cursor);
    return StaffMemberPageModel(items: items, nextCursor: next);
  }

  @override
  Future<StaffMemberModel> fetchMember(String scopeId, String personId) async {
    await _wait(fail: failLoads);
    _myRole(scopeId);
    for (final m in _team(scopeId, _self)) {
      if (m.person.id == personId) return m;
    }
    _throw(StaffException.notFound);
  }

  @override
  Future<void> changeRole(
    String scopeId,
    String personId,
    StaffRole role,
    StaffPersonModel me,
  ) async {
    _see(me);
    await _wait(fail: failSaves);
    _requireRole(scopeId, (r) => r == StaffRole.admin);
    if (personId == me.id) _throw(StaffException.self);
    if (personId == forbiddenId) _throw(StaffException.forbidden);
    final target = _other(scopeId, personId);
    if (target.role == StaffRole.admin &&
        role != StaffRole.admin &&
        _scope(scopeId).adminCount <= 1) {
      _throw(StaffException.lastAdmin);
    }
    final list = _others[scopeId]!;
    list[list.indexOf(target)] = StaffMemberModel(
      person: target.person,
      email: target.email,
      role: role,
      since: target.since,
    );
    if (target.role == StaffRole.coach && role != StaffRole.coach) {
      _releaseAthletes(scopeId, personId);
    }
  }

  void _releaseAthletes(String scopeId, String coachId) {
    final list = _athletes[scopeId];
    if (list == null) return;
    for (var i = 0; i < list.length; i++) {
      final a = list[i];
      if (a.coachId == coachId) {
        list[i] = StaffAthleteModel(
          person: a.person,
          goal: a.goal,
          lastActivityAt: a.lastActivityAt,
        );
      }
    }
  }

  @override
  Future<void> removeMember(
    String scopeId,
    String personId,
    StaffPersonModel me,
  ) async {
    _see(me);
    await _wait(fail: failSaves);
    if (personId == me.id) _throw(StaffException.self);
    final target = _other(scopeId, personId);
    _requireRole(
      scopeId,
      (r) =>
          r == StaffRole.admin ||
          (r == StaffRole.organizer && target.role == StaffRole.reception),
    );
    if (personId == forbiddenId) _throw(StaffException.forbidden);
    if (personId == removeFailsId) _throw(StaffException.failed);
    if (target.role == StaffRole.admin && _scope(scopeId).adminCount <= 1) {
      _throw(StaffException.lastAdmin);
    }
    _others[scopeId]!.remove(target);
    _releaseAthletes(scopeId, personId);
    for (final e in _door.entries) {
      if (e.value.$1 == scopeId) e.value.$2.remove(personId);
    }
  }

  // ── Invitaciones ────────────────────────────────────────────────────────

  @override
  Future<StaffInvitePageModel> fetchInvites(
    String scopeId, {
    String? cursor,
  }) async {
    await _wait(fail: cursor == null ? failLoads : failMore);
    _requireRole(scopeId, _lead);
    final all = [
      for (final i in _invites[scopeId] ?? const <StaffInviteModel>[])
        _copyInvite(i),
    ]..sort((a, b) => b.sentAt.compareTo(a.sentAt));
    final (items, next) = _page(all, cursor);
    return StaffInvitePageModel(items: items, nextCursor: next);
  }

  @override
  Future<StaffInviteModel> invite(
    String scopeId,
    String email,
    StaffRole role,
    StaffPersonModel me,
  ) async {
    _see(me);
    await _wait(fail: failSaves || email.contains(failWord));
    _requireRole(
      scopeId,
      (r) =>
          r == StaffRole.admin ||
          (r == StaffRole.organizer && role == StaffRole.reception),
    );
    final e = email.trim().toLowerCase();
    if (_team(scopeId, me).any((m) => m.email == e)) {
      _throw(StaffException.alreadyMember);
    }
    final list = _invites.putIfAbsent(scopeId, () => []);
    if (list.any(
      (i) =>
          i.email == e &&
          i.status == StaffInviteStatus.pending &&
          _now().isBefore(i.expiresAt),
    )) {
      _throw(StaffException.alreadyInvited);
    }
    final now = _now();
    final created = StaffInviteModel(
      id: 'si-new-${++_ids}',
      code: 'ELSA-NEW$_ids',
      scope: _scope(scopeId),
      email: e,
      role: role,
      invitedBy: me,
      sentAt: now,
      expiresAt: now.add(const Duration(days: 7)),
    );
    list.add(created);
    return created;
  }

  @override
  Future<StaffInviteModel> resendInvite(String inviteId) async {
    await _wait(fail: failSaves);
    final i = _invite(inviteId);
    _requireRole(i.scope.id, _lead);
    if (i.status != StaffInviteStatus.pending) _checkUsable(i);
    final now = _now();
    final updated = _copyInvite(
      i,
      sentAt: now,
      expiresAt: now.add(const Duration(days: 7)),
    );
    _replaceInvite(updated);
    return updated;
  }

  @override
  Future<void> revokeInvite(String inviteId) async {
    await _wait(fail: failSaves);
    final i = _invite(inviteId);
    _requireRole(i.scope.id, _lead);
    _checkUsable(i);
    _replaceInvite(_copyInvite(i, status: StaffInviteStatus.revoked));
  }

  @override
  Future<StaffInviteModel> findInvite({String? id, String? code}) async {
    await _wait(fail: failLoads);
    for (final i in [..._forMe, for (final l in _invites.values) ...l]) {
      if ((id != null && i.id == id) || (code != null && i.code == code)) {
        return _copyInvite(i);
      }
    }
    _throw(StaffException.notFound);
  }

  @override
  Future<StaffAssignmentModel> acceptInvite(
    String inviteId,
    StaffPersonModel me,
  ) async {
    _see(me);
    await _wait(fail: failSaves);
    final i = _invite(inviteId);
    _checkUsable(i);
    _replaceInvite(_copyInvite(i, status: StaffInviteStatus.accepted));
    _mine[i.scope.id] = i.role;
    return StaffAssignmentModel(scope: _scope(i.scope.id), role: i.role);
  }

  @override
  Future<void> declineInvite(String inviteId) async {
    await _wait(fail: failSaves);
    final i = _invite(inviteId);
    _checkUsable(i);
    _replaceInvite(_copyInvite(i, status: StaffInviteStatus.declined));
  }

  // ── Deportistas ─────────────────────────────────────────────────────────

  @override
  Future<List<StaffAthleteModel>> fetchAthletes(
    String scopeId, {
    String? coachId,
  }) async {
    await _wait(fail: failLoads);
    _requireRole(
      scopeId,
      (r) => r == StaffRole.admin || r == StaffRole.coach,
    );
    return [
      for (final a in _athletes[scopeId] ?? const <StaffAthleteModel>[])
        if (a.coachId == _in(coachId))
          StaffAthleteModel(
            person: a.person,
            coachId: _out(a.coachId),
            goal: a.goal,
            lastActivityAt: a.lastActivityAt,
          ),
    ];
  }

  @override
  Future<void> setAthleteCoach(
    String scopeId,
    String athleteId,
    String? coachId,
  ) async {
    await _wait(fail: failSaves);
    _requireRole(
      scopeId,
      (r) => r == StaffRole.admin || r == StaffRole.coach,
    );
    final list = _athletes[scopeId] ?? const <StaffAthleteModel>[];
    final i = list.indexWhere((a) => a.person.id == athleteId);
    if (i < 0) _throw(StaffException.notFound);
    final a = list[i];
    list[i] = StaffAthleteModel(
      person: a.person,
      coachId: _in(coachId),
      goal: a.goal,
      lastActivityAt: a.lastActivityAt,
    );
  }

  // ── Puerta y avisos ─────────────────────────────────────────────────────

  @override
  Future<List<StaffMemberModel>> fetchDoorStaff(String eventId) async {
    await _wait(fail: failLoads);
    final door = _door[eventId];
    if (door == null) return const [];
    final team = _team(door.$1, _self);
    return [
      for (final id in door.$2)
        ...team.where((m) => m.person.id == _out(id)),
    ];
  }

  @override
  Future<void> setDoorStaff(
    String scopeId,
    String eventId,
    List<String> personIds,
  ) async {
    await _wait(fail: failSaves);
    _requireRole(scopeId, _lead);
    _door[eventId] = (scopeId, [for (final id in personIds) _in(id)!]);
  }

  @override
  Future<void> postAnnouncement(String scopeId, String text) async {
    await _wait(fail: failSaves || text.contains(failWord));
    _requireRole(scopeId, (r) => r != StaffRole.reception);
  }
}
