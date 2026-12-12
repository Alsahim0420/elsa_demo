import '../../domain/entities/club.dart';
import '../../domain/entities/club_content.dart';
import '../models/club_models.dart';
import 'clubs_exception.dart';
import 'clubs_remote_data_source.dart';

/// Servidor de clubes simulado. Sirve igual para todas las cuentas de
/// prueba (la sesión de Google entra como Laura Gómez). Las fechas son
/// relativas a hoy.
///
/// **Mis clubes**
/// - «Elsa Club» ([elsaId]): público, 184 miembros, soy miembro. Eventos,
///   retos (participo en uno), 13 destacados (dos páginas), chat y el
///   beneficio desbloqueado.
/// - «Grupeta La Calera» ([caleraId]): privado, soy el **único
///   administrador** (salir muestra CLUB-028), con dos solicitudes: Carlos
///   Mejía y Valentina Cárdenas. Sin eventos ni retos.
/// - «Club Ciclístico Sabana» ([sabanaId]): público, administradora junto a
///   Andrés Rojas (puedo salir).
///
/// **Sin estar dentro**
/// - «Club Gran Fondo» ([granFondoId]): privado, **solicitud pendiente**.
/// - «Triatlón Medellín» ([rejectedId]): privado, solicitud **rechazada**.
/// - «Trail Andes» ([trailId]): privado, para solicitar.
/// - «UCI Gran Fondo World Series Colombia» ([uciId]): público, para unirse.
/// - «Rodadores del Norte» ([joinFailsId]): unirse **siempre falla** y se
///   revierte.
/// - «Ruta 40» ([goneId]): sale en sugeridos, pero ya **no existe**.
/// - 16 clubes más, solo al buscar (páginas de 10).
///
/// Con el plan Free el máximo es 5: ya hay 3 clubes y 1 solicitud, así que
/// cabe uno más y el siguiente pide Premium.
///
/// **Para ver errores en el simulador**
/// - Buscar `fallar` da error; un mensaje del chat con `fallar` no se envía.
/// - Crear un club con un nombre que ya existe («Elsa Club») lo rechaza.
/// - Aceptar o rechazar a Valentina Cárdenas falla y la solicitud vuelve.
///
/// **Para pruebas**: [failLoads], [failMore], [failSaves] y [offline] (el
/// fallo es de conexión). [emptyWorld]: sin clubes.
class FakeClubsRemoteDataSource implements ClubsRemoteDataSource {
  FakeClubsRemoteDataSource({
    this.latency = const Duration(milliseconds: 600),
    this.pageSize = 10,
    this.failLoads = false,
    this.failMore = false,
    this.failSaves = false,
    this.offline = false,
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
  final DateTime Function() _now;

  static const elsaId = 'c-elsa';
  static const caleraId = 'c-calera';
  static const sabanaId = 'c-sabana';
  static const granFondoId = 'c-granfondo';
  static const rejectedId = 'c-triatlon';
  static const trailId = 'c-trail';
  static const uciId = 'c-uci';
  static const joinFailsId = 'c-norte';
  static const goneId = 'c-ruta40';
  static const failRequestId = 'r-valentina';
  static const failWord = 'fallar';

  final Map<String, ClubModel> _clubs = {};

  /// Miembros sin contar a la persona con sesión.
  final Map<String, List<ClubMemberModel>> _others = {};
  final Map<String, List<JoinRequestModel>> _requests = {};
  final Map<String, ClubEventModel> _events = {};
  final Map<String, ClubChallengeModel> _challenges = {};
  final Map<String, List<ClubHighlightModel>> _highlights = {};
  final Map<String, List<ClubMessageModel>> _messages = {};
  final List<String> _suggested = [];
  int _ids = 0;

  static const _names = [
    'Andrés Rojas', 'Ana Restrepo', 'Carlos Mejía', 'Julián Mora', //
    'Valeria Cano', 'Sofía Duarte', 'Camila Torres', 'Juan Pérez',
    'Daniela Cárdenas', 'Mateo Vargas', 'Felipe Ortiz', 'Lucía Herrera',
  ];
  static const _lastNames = [
    'Gómez', 'Peña', 'Ríos', 'Castaño', 'Salazar', 'Quintero', 'Mesa', //
    'Arango', 'Patiño', 'Uribe', 'Zapata', 'Lozano', 'Vélez', 'Suárez',
  ];

  static List<ClubMemberModel> _people(int count, {int admins = 1}) => [
    for (var i = 0; i < count; i++)
      ClubMemberModel(
        person: ClubPersonModel(
          id: 'm-$i',
          name: i < _names.length
              ? _names[i]
              : '${_names[i % _names.length].split(' ').first} '
                    '${_lastNames[(i * 5 + i ~/ 12) % _lastNames.length]}',
        ),
        role: i < admins ? ClubRole.admin : ClubRole.member,
      ),
  ];

  static const _about =
      'Club de ciclismo de ruta en Bogotá. Rodamos martes, jueves y domingos '
      'desde el Parque Simón Bolívar.';

  void _club(
    String id,
    String name, {
    int members = 184,
    ClubStanding standing = ClubStanding.none,
    ClubRole role = ClubRole.member,
    bool private = false,
    ClubSport sport = ClubSport.cycling,
    String description = _about,
    String city = 'Bogotá',
    int attended = 0,
    int benefits = 0,
    bool suggested = false,
  }) {
    final inside = standing == ClubStanding.member;
    final soleAdmin = id == caleraId;
    _others[id] = _people(
      members - (inside ? 1 : 0),
      admins: soleAdmin ? 0 : 1,
    );
    _clubs[id] = ClubModel(
      id: id,
      name: name,
      sport: sport,
      visibility: private ? ClubVisibility.private : ClubVisibility.public,
      description: description,
      city: city,
      memberCount: members,
      standing: standing,
      role: role,
      attendedEvents: attended,
      benefitsAvailable: benefits,
    );
    if (suggested) _suggested.add(id);
  }

  void _seed(bool empty) {
    if (empty) return;
    const member = ClubStanding.member;
    const admin = ClubRole.admin;
    _club(elsaId, 'Elsa Club', standing: member, attended: 3, benefits: 1);
    _club(
      caleraId,
      'Grupeta La Calera',
      members: 12,
      standing: member,
      role: admin,
      private: true,
      description: 'Subidas a La Calera los sábados, a ritmo de conversación.',
    );
    _club(
      sabanaId,
      'Club Ciclístico Sabana',
      members: 96,
      standing: member,
      role: admin,
    );
    _club(
      uciId,
      'UCI Gran Fondo World Series Colombia',
      suggested: true,
      description: 'La comunidad del Gran Fondo: entrenos y salidas previas.',
    );
    _club(
      granFondoId,
      'Club Gran Fondo',
      standing: ClubStanding.requested,
      private: true,
      suggested: true,
    );
    _club(joinFailsId, 'Rodadores del Norte', suggested: true, members: 58);
    _club(
      trailId,
      'Trail Andes',
      private: true,
      sport: ClubSport.running,
      suggested: true,
      members: 73,
      description: 'Trail y montaña en los Andes colombianos.',
    );
    _club(
      rejectedId,
      'Triatlón Medellín',
      standing: ClubStanding.rejected,
      private: true,
      sport: ClubSport.running,
      city: 'Medellín',
      members: 41,
      suggested: true,
    );
    _club(goneId, 'Ruta 40', suggested: true, members: 22);
    const cities = ['Bogotá', 'Medellín', 'Cali', 'Pereira'];
    for (var i = 0; i < 16; i++) {
      final running = i.isEven;
      final city = cities[i % cities.length];
      _club(
        'c-x$i',
        '${running ? 'Corredores' : 'Pedalistas'} de $city ${i ~/ 4 + 1}',
        sport: running ? ClubSport.running : ClubSport.cycling,
        city: city,
        members: 20 + i * 7,
        private: i % 5 == 0,
        description: 'Salidas en grupo por $city y sus alrededores.',
      );
    }

    _requests[caleraId] = const [
      JoinRequestModel(
        id: 'r-mejia',
        person: ClubPersonModel(id: 'q-mejia', name: 'Carlos Mejía'),
      ),
      JoinRequestModel(
        id: failRequestId,
        person: ClubPersonModel(id: 'q-valentina', name: 'Valentina Cárdenas'),
      ),
    ];

    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime at(int days, int hour) =>
        DateTime(today.year, today.month, today.day + days, hour);
    final sunday = DateTime.sunday - today.weekday;
    final nextSunday = sunday <= 0 ? sunday + 7 : sunday;
    void event(
      String id,
      String clubId,
      String name,
      DateTime when,
      String place, {
      ClubAttendance attendance = ClubAttendance.none,
    }) => _events[id] = ClubEventModel(
      id: id,
      clubId: clubId,
      name: name,
      startsAt: when,
      place: place,
      description:
          'Salida en grupo a ritmo controlado. Lleva casco, luces y dos '
          'caramañolas.',
      attendees: [for (final m in _people(3)) m.person],
      attendeeCount: 8,
      attendance: attendance,
    );

    const ride = 'Rodada de los domingos al Alto de Patios';
    const night = 'Fondo nocturno por la Sabana';
    const clinic = 'Clínica de mecánica básica';
    const park = 'Parque Simón Bolívar, Bogotá';
    event('e-patios', elsaId, ride, at(nextSunday, 6), park);
    event(
      'e-sabana',
      elsaId,
      night,
      at(nextSunday + 6, 18),
      'Embalse del Neusa',
    );
    event('e-uci-1', uciId, clinic, at(nextSunday, 9), park);
    event('e-uci-2', uciId, ride, at(nextSunday + 6, 6), 'Embalse del Neusa');
    event('e-club', sabanaId, night, at(nextSunday + 2, 18), park);
    const went = ClubAttendance.going;
    event('e-past-1', elsaId, clinic, at(-12, 9), park, attendance: went);
    event('e-past-2', elsaId, ride, at(-20, 6), park, attendance: went);
    event(
      'e-past-3',
      elsaId,
      night,
      at(-33, 18),
      'Embalse del Neusa',
      attendance: went,
    );

    ClubChallengeModel challenge(
      String id,
      ClubChallengeMetric metric, {
      required int personal,
      required int group,
      required int mine,
      required int all,
      bool joined = false,
      int from = -139,
      int to = 44,
    }) => _challenges[id] = ClubChallengeModel(
      id: id,
      clubId: elsaId,
      metric: metric,
      personalGoal: personal,
      groupGoal: group,
      myProgress: mine,
      groupProgress: all,
      joined: joined,
      start: at(from, 0),
      end: at(to, 0),
      description: 'Sumemos entre todos los miembros antes de que termine.',
    );
    challenge(
      'h-16000',
      ClubChallengeMetric.distance,
      personal: 16000,
      group: 5000,
      mine: 6400,
      all: 2340,
      joined: true,
    );
    challenge(
      'h-desnivel',
      ClubChallengeMetric.elevation,
      personal: 20000,
      group: 900000,
      mine: 0,
      all: 310500,
    );
    challenge(
      'h-terminado',
      ClubChallengeMetric.time,
      personal: 40,
      group: 2000,
      mine: 32,
      all: 1800,
      joined: true,
      from: -90,
      to: -10,
    );

    DateTime ago(int hours) => now.subtract(Duration(hours: hours));
    ClubHighlightModel h(
      String id,
      ClubHighlightKind kind,
      String text,
      int hours, {
      bool pinned = false,
    }) => ClubHighlightModel(
      id: id,
      clubId: elsaId,
      kind: kind,
      text: text,
      pinned: pinned,
      createdAt: ago(hours),
    );
    _highlights[elsaId] = [
      h(
        'd-1',
        ClubHighlightKind.text,
        'Este domingo salimos 6:00 a. m. en punto. Revisen frenos y luces.',
        3,
        pinned: true,
      ),
      h(
        'd-2',
        ClubHighlightKind.photo,
        'Así cerramos la rodada del domingo en La Calera.',
        30,
        pinned: true,
      ),
      h(
        'd-3',
        ClubHighlightKind.route,
        'Ruta al Alto de Patios · 42 km · 1.100 m D+',
        50,
        pinned: true,
      ),
      for (var i = 4; i <= 13; i++)
        h(
          'd-$i',
          ClubHighlightKind.text,
          'Resumen de la semana $i: gracias a quienes rodaron con el club.',
          24 * i,
        ),
    ];

    ClubMessageModel msg(String id, ClubPersonModel who, String text, int m) =>
        ClubMessageModel(
          id: id,
          author: who,
          text: text,
          sentAt: DateTime(today.year, today.month, today.day, 6, m),
        );
    final people = _others[elsaId]!;
    _messages[elsaId] = [
      msg(
        't-1',
        people[1].person,
        '¿Quién se apunta el domingo al Alto de Patios?',
        10,
      ),
      msg('t-2', people[2].person, 'Yo voy, nos vemos en el parque.', 12),
    ];
  }

  Future<void> _wait({bool fail = false}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) throw const ClubsException(ClubsException.offline);
    if (fail) throw const ClubsException(ClubsException.failed);
  }

  Never _throw(String code) => throw ClubsException(code);

  /// El club con sus conteos al día.
  ClubModel _read(String id) {
    final c = _clubs[id];
    if (c == null || id == goneId) _throw(ClubsException.notFound);
    final inside = c.standing == ClubStanding.member;
    final iAdmin = inside && c.role == ClubRole.admin;
    final others = _others[id] ?? const [];
    return _with(c, {
      'member_count': others.length + (inside ? 1 : 0),
      'admin_count':
          others.where((m) => m.role == ClubRole.admin).length +
          (iAdmin ? 1 : 0),
      'pending_requests': iAdmin ? (_requests[id]?.length ?? 0) : 0,
    });
  }

  static ClubModel _with(ClubModel c, Map<String, dynamic> values) =>
      ClubModel.fromJson(c.toJson()..addAll(values));

  void _update(String id, Map<String, dynamic> values) =>
      _clubs[id] = _with(_clubs[id]!, values);

  ClubModel _asMember(String id) {
    final c = _read(id);
    if (c.standing != ClubStanding.member) _throw(ClubsException.forbidden);
    return c;
  }

  ClubModel _asAdmin(String id) {
    final c = _asMember(id);
    if (c.role != ClubRole.admin) _throw(ClubsException.forbidden);
    return c;
  }

  ClubModel _visible(String id) {
    final c = _read(id);
    if (c.visibility == ClubVisibility.private) return _asMember(id);
    return c;
  }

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

  @override
  Future<List<ClubModel>> fetchMine() async {
    await _wait(fail: failLoads);
    return [
      for (final c in _clubs.values)
        if (c.standing == ClubStanding.member) _read(c.id),
    ];
  }

  @override
  Future<List<ClubModel>> fetchSuggested() async {
    await _wait(fail: failLoads);
    return [
      for (final id in _suggested)
        if (_clubs[id] case final c? when c.standing != ClubStanding.member)
          id == goneId ? c : _read(id),
    ];
  }

  @override
  Future<int> countMemberships() async => _clubs.values
      .where(
        (c) =>
            c.standing == ClubStanding.member ||
            c.standing == ClubStanding.requested,
      )
      .length;

  @override
  Future<ClubPageModel> search(
    String text, {
    ClubSport? sport,
    String? cursor,
  }) async {
    final q = _plain(text);
    await _wait(
      fail: failLoads || q == failWord || (failMore && cursor != null),
    );
    final (items, next) = _page([
      for (final c in _clubs.values)
        if (c.id != goneId &&
            (sport == null || c.sport == sport) &&
            _plain('${c.name} ${c.city}').contains(q))
          _read(c.id),
    ], cursor);
    return ClubPageModel(items: items, nextCursor: next);
  }

  @override
  Future<ClubModel> fetchClub(String clubId) async {
    await _wait(fail: failLoads);
    return _read(clubId);
  }

  @override
  Future<void> join(String clubId, ClubPersonModel me) async {
    await _wait(fail: failSaves || clubId == joinFailsId);
    final c = _read(clubId);
    if (c.standing == ClubStanding.member) return;
    _update(clubId, {
      'standing': c.visibility == ClubVisibility.private
          ? 'requested'
          : 'member',
      'role': 'member',
    });
  }

  @override
  Future<void> cancelRequest(String clubId) async {
    await _wait(fail: failSaves);
    if (_read(clubId).standing == ClubStanding.requested) {
      _update(clubId, {'standing': 'none'});
    }
  }

  @override
  Future<void> leave(String clubId, ClubPersonModel me) async {
    await _wait(fail: failSaves);
    final c = _asMember(clubId);
    if (c.role == ClubRole.admin && c.adminCount <= 1) {
      _throw(ClubsException.soleAdmin);
    }
    _update(clubId, {'standing': 'none', 'role': 'member'});
  }

  void _checkName(String name, {String? except}) {
    if (_clubs.values.any(
      (c) => c.id != except && _plain(c.name) == _plain(name),
    )) {
      _throw(ClubsException.nameTaken);
    }
  }

  @override
  Future<ClubModel> createClub(
    ClubRequestModel request,
    ClubPersonModel me,
  ) async {
    await _wait(fail: failSaves);
    _checkName(request.name);
    final id = 'c-new${++_ids}';
    _clubs[id] = ClubModel.fromJson(
      request.toJson()
        ..['id'] = id
        ..['standing'] = 'member'
        ..['role'] = 'admin',
    );
    _others[id] = [];
    return _read(id);
  }

  @override
  Future<ClubModel> updateClub(String clubId, ClubRequestModel request) async {
    await _wait(fail: failSaves);
    _asAdmin(clubId);
    _checkName(request.name, except: clubId);
    _update(clubId, request.toJson());
    return _read(clubId);
  }

  @override
  Future<void> deleteClub(String clubId) async {
    await _wait(fail: failSaves);
    if (_asAdmin(clubId).adminCount > 1) _throw(ClubsException.forbidden);
    _clubs.remove(clubId);
    _suggested.remove(clubId);
  }

  @override
  Future<ClubMemberPageModel> fetchMembers(
    String clubId,
    ClubPersonModel me, {
    String text = '',
    String? cursor,
  }) async {
    await _wait(fail: failLoads || (failMore && cursor != null));
    final c = _visible(clubId);
    final q = _plain(text);
    final all = [
      if (c.standing == ClubStanding.member)
        ClubMemberModel(person: me, role: c.role),
      ..._others[clubId]!,
    ];
    final (items, next) = _page([
      // Los administradores primero.
      for (final role in const [ClubRole.admin, ClubRole.member])
        for (final m in all)
          if (m.role == role && _plain(m.person.name).contains(q)) m,
    ], cursor);
    return ClubMemberPageModel(items: items, nextCursor: next);
  }

  @override
  Future<void> changeRole(
    String clubId,
    String personId,
    ClubRole role,
    ClubPersonModel me,
  ) async {
    await _wait(fail: failSaves);
    final c = _asAdmin(clubId);
    if (role == ClubRole.member && c.adminCount <= 1) {
      _throw(ClubsException.soleAdmin);
    }
    if (personId == me.id) return _update(clubId, {'role': role.name});
    final others = _others[clubId]!;
    final i = others.indexWhere((m) => m.person.id == personId);
    if (i < 0) _throw(ClubsException.notFound);
    others[i] = ClubMemberModel(person: others[i].person, role: role);
  }

  @override
  Future<void> removeMember(
    String clubId,
    String personId,
    ClubPersonModel me,
  ) async {
    await _wait(fail: failSaves);
    _asAdmin(clubId);
    _others[clubId]!.removeWhere((m) => m.person.id == personId);
  }

  @override
  Future<List<JoinRequestModel>> fetchRequests(String clubId) async {
    await _wait(fail: failLoads);
    _asAdmin(clubId);
    return [...?_requests[clubId]];
  }

  @override
  Future<void> answerRequest(
    String clubId,
    String requestId, {
    required bool accept,
  }) async {
    await _wait(fail: failSaves || requestId == failRequestId);
    _asAdmin(clubId);
    final all = [...?_requests[clubId]];
    final i = all.indexWhere((r) => r.id == requestId);
    if (i < 0) _throw(ClubsException.notFound);
    final r = all.removeAt(i);
    _requests[clubId] = all;
    if (accept) _others[clubId]!.add(ClubMemberModel(person: r.person));
  }

  @override
  Future<String> createInvitation(String clubId) async {
    await _wait(fail: failSaves);
    _asMember(clubId);
    return 'https://elsa360.com/club/$clubId';
  }

  @override
  Future<List<ClubEventModel>> fetchEvents(String clubId) async {
    await _wait(fail: failLoads);
    _visible(clubId);
    final now = _now();
    return [
      for (final e in _events.values)
        if (e.clubId == clubId && e.startsAt.isAfter(now)) e,
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  Future<ClubEventModel> fetchEvent(String eventId) async {
    await _wait(fail: failLoads);
    final e = _events[eventId];
    if (e == null) _throw(ClubsException.notFound);
    _visible(e.clubId);
    return e;
  }

  @override
  Future<ClubEventModel> createEvent(
    String clubId,
    ClubEventRequestModel request,
  ) async {
    await _wait(fail: failSaves);
    _asAdmin(clubId);
    final id = 'e-new${++_ids}';
    return _events[id] = ClubEventModel(
      id: id,
      clubId: clubId,
      name: request.name,
      startsAt: request.startsAt,
      place: request.place,
      description: request.description,
    );
  }

  @override
  Future<void> setAttendance(
    String eventId,
    ClubAttendance value,
    ClubPersonModel me,
  ) async {
    await _wait(fail: failSaves);
    final e = _events[eventId];
    if (e == null) _throw(ClubsException.notFound);
    _asMember(e.clubId);
    final x = e.toEntity().answered(value, me.toEntity());
    _events[eventId] = ClubEventModel(
      id: x.id,
      clubId: x.clubId,
      name: x.name,
      startsAt: x.startsAt,
      place: x.place,
      description: x.description,
      attendees: [for (final p in x.attendees) ClubPersonModel.fromEntity(p)],
      attendeeCount: x.attendeeCount,
      attendance: value,
    );
  }

  @override
  Future<List<ClubChallengeModel>> fetchChallenges(String clubId) async {
    await _wait(fail: failLoads);
    _visible(clubId);
    return [
      for (final c in _challenges.values)
        if (c.clubId == clubId) c,
    ];
  }

  @override
  Future<ClubChallengeModel> fetchChallenge(String challengeId) async {
    await _wait(fail: failLoads);
    final c = _challenges[challengeId];
    if (c == null) _throw(ClubsException.notFound);
    _visible(c.clubId);
    return c;
  }

  @override
  Future<ClubChallengeModel> createChallenge(
    String clubId,
    ClubChallengeRequestModel request,
  ) async {
    await _wait(fail: failSaves);
    final club = _asAdmin(clubId);
    final id = 'h-new${++_ids}';
    return _challenges[id] = ClubChallengeModel(
      id: id,
      clubId: clubId,
      metric: request.metric,
      groupGoal: request.goal,
      start: request.start,
      end: request.end,
      description: request.description,
      sport: club.sport,
    );
  }

  @override
  Future<void> joinChallenge(String challengeId) async {
    await _wait(fail: failSaves);
    final c = _challenges[challengeId];
    if (c == null) _throw(ClubsException.notFound);
    _asMember(c.clubId);
    _challenges[challengeId] = ClubChallengeModel.fromJson(
      c.toJson()..['joined'] = true,
    );
  }

  @override
  Future<ClubChallengeModel?> fetchActiveChallenge() async {
    await _wait(fail: failLoads);
    final now = _now();
    for (final c in _challenges.values) {
      if (c.joined &&
          _clubs[c.clubId]?.standing == ClubStanding.member &&
          !c.toEntity().isOver(now)) {
        return c;
      }
    }
    return null;
  }

  @override
  Future<ClubHighlightPageModel> fetchHighlights(
    String clubId, {
    String? cursor,
  }) async {
    await _wait(fail: failLoads || (failMore && cursor != null));
    _visible(clubId);
    final all = [...?_highlights[clubId]]
      ..sort((a, b) => ClubHighlight.compare(a.toEntity(), b.toEntity()));
    final (items, next) = _page(all, cursor);
    return ClubHighlightPageModel(items: items, nextCursor: next);
  }

  @override
  Future<ClubHighlightModel> publishHighlight(
    String clubId,
    ClubHighlightRequestModel request,
  ) async {
    await _wait(fail: failSaves);
    _asAdmin(clubId);
    final h = ClubHighlightModel(
      id: 'd-new${++_ids}',
      clubId: clubId,
      kind: request.kind,
      text: request.text,
      pinned: request.pinned,
      createdAt: _now(),
      photoUrl: request.mediaUrl,
    );
    (_highlights[clubId] ??= []).add(h);
    return h;
  }

  @override
  Future<List<ClubMessageModel>> fetchMessages(String clubId) async {
    await _wait(fail: failLoads);
    _asMember(clubId);
    return [...?_messages[clubId]];
  }

  @override
  Future<ClubMessageModel> sendMessage(
    String clubId,
    String text,
    ClubPersonModel me,
  ) async {
    await _wait(fail: failSaves || _plain(text).contains(failWord));
    _asMember(clubId);
    final m = ClubMessageModel(
      id: 't-new${++_ids}',
      author: me,
      text: text,
      sentAt: _now(),
    );
    (_messages[clubId] ??= []).add(m);
    return m;
  }

  /// Estado del beneficio de «Elsa Club» (pruebas y galería).
  ClubBenefitStatus benefitStatus = ClubBenefitStatus.unlocked;

  @override
  Future<ClubParticipationModel> fetchParticipation(String clubId) async {
    await _wait(fail: failLoads);
    _asMember(clubId);
    final now = _now();
    return ClubParticipationModel(
      events: [
        for (final e in _events.values)
          if (e.clubId == clubId &&
              e.startsAt.isBefore(now) &&
              e.attendance == ClubAttendance.going)
            e,
      ],
      benefit: clubId == elsaId
          ? ClubBenefitModel(
              title: '20% en tienda',
              eventsRequired: 3,
              expiresAt: DateTime(now.year, now.month + 3, now.day),
              status: benefitStatus,
            )
          : null,
    );
  }
}
