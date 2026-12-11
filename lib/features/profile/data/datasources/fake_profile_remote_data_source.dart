import '../../domain/entities/profile.dart';
import '../../domain/entities/profile_summary.dart';
import '../../domain/services/zone_calculator.dart';
import '../models/profile_model.dart';
import '../models/profile_summary_model.dart';
import 'profile_exception.dart';
import 'profile_remote_data_source.dart';

/// Servidor simulado del perfil.
///
/// - Laura Gómez (`u-laura`, y `u-google`/`u-apple`, que entran como ella):
///   datos de PER-007 (+57 300 123 4567, Medellín, CC 1.020.345.678, O+,
///   contacto de emergencia Marta Gómez · 300 123 4567), disponibilidad de
///   PER-013 y zonas de ciclismo estimadas (FTP 240 W como en PER-012;
///   umbral de FC 168 lpm, propuesto) del 2 de diciembre de 2026.
///   `u-laura` ya tiene fecha de nacimiento, peso y estatura (le faltan sexo
///   y nivel: el onboarding se los pide); las cuentas sociales, no.
/// - `u-terms` y `u-off` tienen todos los datos básicos.
/// - Cualquier otra cuenta es nueva: se crea con FTP 200 W y umbral de FC
///   160 lpm estimados.
/// - [noActivities]: «Sin actividades» en Mi Perfil. [failLoads],
///   [failSaves] y [failSummary] hacen fallar cada parte.
class FakeProfileRemoteDataSource implements ProfileRemoteDataSource {
  FakeProfileRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    this.noActivities = false,
    this.failLoads = false,
    this.failSaves = false,
    this.failSummary = false,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    for (final id in ['u-laura', 'u-google', 'u-apple']) {
      _saved[id] = _laura(id, withBasics: id == 'u-laura');
    }
    for (final id in ['u-terms', 'u-off']) {
      _saved[id] = _allDone(id);
    }
  }

  final Duration latency;
  bool noActivities;
  bool failLoads;
  bool failSaves;
  bool failSummary;
  final DateTime Function() _now;
  final Map<String, ProfileModel> _saved = {};

  /// Cuántas veces se guardó (pruebas).
  int saves = 0;

  static final zonesDate = DateTime(2026, 12, 2);

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
  }

  static List<ZoneSetModel> _zones(int ftp, int lthr, DateTime at) => [
    for (final (metric, t) in [
      (ZoneMetric.power, ftp),
      (ZoneMetric.heartRate, lthr),
    ])
      ZoneSetModel.fromEntity(
        ZoneSet(
          sport: ProfileSport.cycling,
          metric: metric,
          threshold: t,
          estimatedThreshold: t,
          zones: ZoneCalculator.calculate(metric, t),
          source: ZoneSource.estimated,
          updatedAt: at,
        ),
      ),
  ];

  static const _availability = [
    DayAvailabilityModel(slots: [DaySlot.morning], maxHours: 1.5),
    DayAvailabilityModel(slots: [DaySlot.afternoon], maxHours: 1.5),
    DayAvailabilityModel(slots: [DaySlot.morning], maxHours: 1.5),
    DayAvailabilityModel(slots: [DaySlot.afternoon], maxHours: 1.5),
    DayAvailabilityModel(slots: [DaySlot.morning], maxHours: 1.5),
    DayAvailabilityModel(slots: [DaySlot.afternoon], maxHours: 3),
    DayAvailabilityModel(slots: [DaySlot.morning], maxHours: 3),
  ];

  static ProfileModel _laura(String id, {required bool withBasics}) =>
      ProfileModel(
        userId: id,
        personal: PersonalDataModel(
          fullName: 'Laura Gómez',
          phone: '+57 300 123 4567',
          country: 'Colombia',
          city: 'Medellín',
          birthDate: withBasics ? DateTime(1990, 3, 14) : null,
          documentType: DocumentType.citizenId,
          documentNumber: '1.020.345.678',
          bloodType: BloodType.oPositive,
          emergencyContact: const EmergencyContactModel(
            name: 'Marta Gómez',
            phone: '300 123 4567',
          ),
        ),
        body: BodyMetricsModel(
          weightKg: withBasics ? 62 : null,
          heightCm: withBasics ? 168 : null,
          targetWeightKg: 60,
          bodyType: BodyType.mesomorph,
          diet: Diet.regular,
        ),
        availability: _availability,
        zones: _zones(240, 168, zonesDate),
      );

  static ProfileModel _allDone(String id) => ProfileModel(
    userId: id,
    personal: PersonalDataModel(
      fullName: id == 'u-off' ? 'Ana Ruiz' : 'Sofía Pardo',
      country: 'Colombia',
      city: 'Bogotá',
      birthDate: DateTime(1988, 7, 2),
      sex: Sex.female,
      level: SportLevel.intermediate,
    ),
    body: const BodyMetricsModel(weightKg: 58, heightCm: 164),
    zones: _zones(190, 165, zonesDate),
  );

  @override
  Future<ProfileModel?> fetch(String userId) async {
    await _wait();
    if (failLoads) throw const ProfileException(ProfileException.network);
    return _saved[userId];
  }

  @override
  Future<ProfileModel> create(String userId, {required String name}) async {
    await _wait();
    if (failLoads) throw const ProfileException(ProfileException.network);
    return _saved[userId] = ProfileModel(
      userId: userId,
      personal: PersonalDataModel(fullName: name, country: 'Colombia'),
      zones: _zones(200, 160, _now()),
    );
  }

  @override
  Future<ProfileModel> save(ProfileModel profile) async {
    await _wait();
    if (failSaves) throw const ProfileException(ProfileException.network);
    saves++;
    // Ida y vuelta por JSON, como el servidor real.
    return _saved[profile.userId] = ProfileModel.fromJson(profile.toJson());
  }

  /// Estadísticas de 30 días como en Penpot (412 km, 21 h 30 min,
  /// 5.840 m, 18 actividades, 1 evento, 2 retos); el resto, proporcionales.
  static const _all = {
    StatsPeriod.days7: ProfileStatsModel(
      distanceKm: 96,
      minutes: 300,
      elevationM: 1240,
      activities: 4,
      challenges: 1,
    ),
    StatsPeriod.days30: ProfileStatsModel(
      distanceKm: 412,
      minutes: 1290,
      elevationM: 5840,
      activities: 18,
      events: 1,
      challenges: 2,
    ),
    StatsPeriod.year: ProfileStatsModel(
      distanceKm: 4820,
      minutes: 15060,
      elevationM: 68400,
      activities: 214,
      events: 6,
      challenges: 9,
    ),
    StatsPeriod.total: ProfileStatsModel(
      distanceKm: 11350,
      minutes: 35520,
      elevationM: 160200,
      activities: 506,
      events: 14,
      challenges: 21,
    ),
  };

  /// Qué parte de cada periodo es de ciclismo (el resto, running).
  static const _cyclingShare = 0.85;

  static ProfileStatsModel _bySport(ProfileStatsModel s, StatsSport sport) {
    if (sport == StatsSport.all) return s;
    final f = sport == StatsSport.cycling ? _cyclingShare : 1 - _cyclingShare;
    return ProfileStatsModel(
      distanceKm: (s.distanceKm * f).roundToDouble(),
      minutes: (s.minutes * f).round(),
      elevationM: (s.elevationM * f).round(),
      activities: (s.activities * f).round(),
      events: sport == StatsSport.cycling ? s.events : 0,
      challenges: sport == StatsSport.cycling ? s.challenges : 0,
    );
  }

  @override
  Future<ProfileSummaryModel> fetchSummary(
    String userId,
    StatsPeriod period,
    StatsSport sport,
  ) async {
    await _wait();
    if (failSummary) throw const ProfileException(ProfileException.network);
    final n = _now();
    final today = DateTime(n.year, n.month, n.day);
    DateTime ago(int days) => today.subtract(Duration(days: days));
    final recent = [
      RecentActivityModel(
        name: 'Rodada al Alto de Patios',
        sport: ProfileSport.cycling,
        distanceKm: 42,
        minutes: 90,
        date: ago(9),
      ),
      RecentActivityModel(
        name: 'Fondo por la Sabana',
        sport: ProfileSport.cycling,
        distanceKm: 64,
        minutes: 150,
        date: ago(11),
      ),
      RecentActivityModel(
        name: 'Trote en el Simón Bolívar',
        sport: ProfileSport.running,
        distanceKm: 8.2,
        minutes: 48,
        date: ago(12),
      ),
    ];
    return ProfileSummaryModel(
      streakDays: noActivities ? 0 : 12,
      following: 128,
      followers: 214,
      stats: noActivities
          ? const ProfileStatsModel()
          : _bySport(_all[period]!, sport),
      recent: noActivities
          ? const []
          : [
              for (final r in recent)
                if (sport == StatsSport.all ||
                    (sport == StatsSport.cycling) ==
                        (r.sport == ProfileSport.cycling))
                  r,
            ],
      clubs: const [
        ClubMembershipModel(name: 'Elsa Club', role: ClubRole.member),
        ClubMembershipModel(name: 'Club Gran Fondo', role: ClubRole.admin),
        ClubMembershipModel(name: 'Grupeta La Calera', role: ClubRole.member),
      ],
    );
  }
}
