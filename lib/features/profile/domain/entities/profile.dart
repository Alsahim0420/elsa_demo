import 'basic_profile.dart';
import 'training_zones.dart';

export 'basic_profile.dart';
export 'training_zones.dart';

enum DocumentType { citizenId, foreignerId, identityCard, passport }

enum BloodType {
  oPositive,
  oNegative,
  aPositive,
  aNegative,
  bPositive,
  bNegative,
  abPositive,
  abNegative,
}

enum BodyType { ectomorph, mesomorph, endomorph }

enum Diet { regular, vegetarian, vegan, keto, paleo, glutenFree }

/// Cómo se muestran las distancias (Preferencias · km / millas). Peso y
/// estatura van siempre en kg y cm (sistema métrico de Colombia).
enum DistanceUnit { km, miles }

enum ProfileVisibility { public, followers }

enum ActivityVisibility { everyone, followers, onlyMe }

/// Franjas de la disponibilidad semanal.
enum DaySlot { morning, afternoon, night }

class EmergencyContact {
  const EmergencyContact({this.name = '', this.phone = ''});

  final String name;

  /// Como lo escribió la persona (p. ej. «300 123 4567»).
  final String phone;

  bool get isEmpty => name.trim().isEmpty && phone.trim().isEmpty;
}

/// Datos personales (PER-007), con fecha de nacimiento, sexo y nivel.
class PersonalData {
  const PersonalData({
    this.fullName = '',
    this.phone = '',
    this.country = '',
    this.city = '',
    this.birthDate,
    this.sex,
    this.level,
    this.documentType,
    this.documentNumber = '',
    this.bloodType,
    this.emergencyContact = const EmergencyContact(),
  });

  final String fullName;
  final String phone;
  final String country;
  final String city;
  final DateTime? birthDate;
  final Sex? sex;
  final SportLevel? level;
  final DocumentType? documentType;
  final String documentNumber;
  final BloodType? bloodType;
  final EmergencyContact emergencyContact;

  PersonalData copyWith({
    String? fullName,
    String? phone,
    String? country,
    String? city,
    DateTime? birthDate,
    Sex? sex,
    SportLevel? level,
    DocumentType? Function()? documentType,
    String? documentNumber,
    BloodType? Function()? bloodType,
    EmergencyContact? emergencyContact,
  }) => PersonalData(
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    country: country ?? this.country,
    city: city ?? this.city,
    birthDate: birthDate ?? this.birthDate,
    sex: sex ?? this.sex,
    level: level ?? this.level,
    documentType: documentType != null ? documentType() : this.documentType,
    documentNumber: documentNumber ?? this.documentNumber,
    bloodType: bloodType != null ? bloodType() : this.bloodType,
    emergencyContact: emergencyContact ?? this.emergencyContact,
  );
}

/// Medidas y nutrición (PER-016). Siempre en kg y cm.
class BodyMetrics {
  const BodyMetrics({
    this.weightKg,
    this.targetWeightKg,
    this.heightCm,
    this.bodyType,
    this.diet,
  });

  final double? weightKg;
  final double? targetWeightKg;
  final int? heightCm;
  final BodyType? bodyType;
  final Diet? diet;

  /// Lo que falta para el peso objetivo (positivo: bajar; negativo: subir).
  double? get toTarget => weightKg != null && targetWeightKg != null
      ? weightKg! - targetWeightKg!
      : null;

  BodyMetrics copyWith({
    double? weightKg,
    double? Function()? targetWeightKg,
    int? heightCm,
    BodyType? Function()? bodyType,
    Diet? Function()? diet,
  }) => BodyMetrics(
    weightKg: weightKg ?? this.weightKg,
    targetWeightKg: targetWeightKg != null
        ? targetWeightKg()
        : this.targetWeightKg,
    heightCm: heightCm ?? this.heightCm,
    bodyType: bodyType != null ? bodyType() : this.bodyType,
    diet: diet != null ? diet() : this.diet,
  );
}

/// Horario de silencio (propuesto: no está en Penpot). Minutos desde la
/// medianoche; si [start] es mayor que [end], cruza la medianoche
/// (22:00 → 07:00). Mientras dura no suenan avisos ni recordatorios.
class QuietHours {
  const QuietHours({
    this.enabled = false,
    this.start = 22 * 60,
    this.end = 7 * 60,
  });

  final bool enabled;
  final int start;
  final int end;

  QuietHours copyWith({bool? enabled, int? start, int? end}) => QuietHours(
    enabled: enabled ?? this.enabled,
    start: start ?? this.start,
    end: end ?? this.end,
  );

  @override
  bool operator ==(Object other) =>
      other is QuietHours &&
      other.enabled == enabled &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(enabled, start, end);
}

/// Qué avisos quiere recibir la persona (PER-014). Es la única fuente: el
/// feature de notificaciones la lee y la guarda por el dominio de perfil.
/// Cada casilla apaga a la vez el push, el aviso dentro de la app y los
/// recordatorios de esa categoría. [social], [challenges], [coach] y
/// [quietHours] son propuestos.
class NotificationPrefs {
  const NotificationPrefs({
    this.events = true,
    this.clubs = true,
    this.trainingReminders = true,
    this.social = true,
    this.challenges = true,
    this.coach = true,
    this.quietHours = const QuietHours(),
  });

  final bool events;
  final bool clubs;
  final bool trainingReminders;
  final bool social;
  final bool challenges;
  final bool coach;
  final QuietHours quietHours;

  NotificationPrefs copyWith({
    bool? events,
    bool? clubs,
    bool? trainingReminders,
    bool? social,
    bool? challenges,
    bool? coach,
    QuietHours? quietHours,
  }) => NotificationPrefs(
    events: events ?? this.events,
    clubs: clubs ?? this.clubs,
    trainingReminders: trainingReminders ?? this.trainingReminders,
    social: social ?? this.social,
    challenges: challenges ?? this.challenges,
    coach: coach ?? this.coach,
    quietHours: quietHours ?? this.quietHours,
  );

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      other.events == events &&
      other.clubs == clubs &&
      other.trainingReminders == trainingReminders &&
      other.social == social &&
      other.challenges == challenges &&
      other.coach == coach &&
      other.quietHours == quietHours;

  @override
  int get hashCode => Object.hash(
    events,
    clubs,
    trainingReminders,
    social,
    challenges,
    coach,
    quietHours,
  );
}

/// Preferencias (PER-014).
class ProfilePreferences {
  const ProfilePreferences({
    this.distanceUnit = DistanceUnit.km,
    this.mainSport = ProfileSport.cycling,
    this.notifications = const NotificationPrefs(),
  });

  final DistanceUnit distanceUnit;
  final ProfileSport mainSport;
  final NotificationPrefs notifications;

  ProfilePreferences copyWith({
    DistanceUnit? distanceUnit,
    ProfileSport? mainSport,
    NotificationPrefs? notifications,
  }) => ProfilePreferences(
    distanceUnit: distanceUnit ?? this.distanceUnit,
    mainSport: mainSport ?? this.mainSport,
    notifications: notifications ?? this.notifications,
  );
}

/// Privacidad (PER-015).
class PrivacySettings {
  const PrivacySettings({
    this.profile = ProfileVisibility.public,
    this.activities = ActivityVisibility.everyone,
    this.mapPrivacyZone = false,
  });

  final ProfileVisibility profile;
  final ActivityVisibility activities;
  final bool mapPrivacyZone;

  PrivacySettings copyWith({
    ProfileVisibility? profile,
    ActivityVisibility? activities,
  }) => PrivacySettings(
    profile: profile ?? this.profile,
    activities: activities ?? this.activities,
    mapPrivacyZone: mapPrivacyZone,
  );
}

/// Un día de la disponibilidad: franjas y horas máximas. En blanco (sin
/// franjas ni horas) se asume que puede entrenar todo el día.
class DayAvailability {
  const DayAvailability({this.slots = const {}, this.maxHours});

  final Set<DaySlot> slots;
  final double? maxHours;

  bool get isBlank => slots.isEmpty && maxHours == null;

  DayAvailability copyWith({
    Set<DaySlot>? slots,
    double? Function()? maxHours,
  }) => DayAvailability(
    slots: slots ?? this.slots,
    maxHours: maxHours != null ? maxHours() : this.maxHours,
  );
}

/// Disponibilidad semanal (PER-013): de lunes a domingo.
class WeeklyAvailability {
  const WeeklyAvailability([this.days = blank]);

  static const blank = [
    DayAvailability(),
    DayAvailability(),
    DayAvailability(),
    DayAvailability(),
    DayAvailability(),
    DayAvailability(),
    DayAvailability(),
  ];

  /// Siete días, el 0 es el lunes.
  final List<DayAvailability> days;

  bool get hasBlankDays => days.any((d) => d.isBlank);

  WeeklyAvailability withDay(int index, DayAvailability day) =>
      WeeklyAvailability([
        for (var i = 0; i < days.length; i++) i == index ? day : days[i],
      ]);
}

/// El perfil: fuente única de los datos de la persona para onboarding,
/// plan, Entreno, Inicio y seguimiento.
class Profile {
  const Profile({
    required this.userId,
    this.personal = const PersonalData(),
    this.body = const BodyMetrics(),
    this.preferences = const ProfilePreferences(),
    this.privacy = const PrivacySettings(),
    this.availability = const WeeklyAvailability(),
    this.zones = const TrainingZones(),
    this.photoUrl,
  });

  /// Menores de edad: perfil solo para seguidores (PER-015).
  static const adultAge = 18;

  final String userId;
  final PersonalData personal;
  final BodyMetrics body;
  final ProfilePreferences preferences;
  final PrivacySettings privacy;
  final WeeklyAvailability availability;
  final TrainingZones zones;
  final String? photoUrl;

  String get firstName => personal.fullName.trim().split(RegExp(r'\s+')).first;

  /// Los datos que pide el onboarding.
  BasicProfile get basic => BasicProfile(
    birthDate: personal.birthDate,
    sex: personal.sex,
    weightKg: body.weightKg,
    heightCm: body.heightCm,
    level: personal.level,
  );

  int? ageOn(DateTime now) {
    final b = personal.birthDate;
    if (b == null) return null;
    var age = now.year - b.year;
    if (now.month < b.month || (now.month == b.month && now.day < b.day)) {
      age--;
    }
    return age;
  }

  bool isMinor(DateTime now) {
    final age = ageOn(now);
    return age != null && age < adultAge;
  }

  /// Combina lo que trae [basic] (lo que no es `null`).
  Profile withBasic(BasicProfile basic) => copyWith(
    personal: personal.copyWith(
      birthDate: basic.birthDate,
      sex: basic.sex,
      level: basic.level,
    ),
    body: body.copyWith(weightKg: basic.weightKg, heightCm: basic.heightCm),
  );

  Profile copyWith({
    PersonalData? personal,
    BodyMetrics? body,
    ProfilePreferences? preferences,
    PrivacySettings? privacy,
    WeeklyAvailability? availability,
    TrainingZones? zones,
    String? Function()? photoUrl,
  }) => Profile(
    userId: userId,
    personal: personal ?? this.personal,
    body: body ?? this.body,
    preferences: preferences ?? this.preferences,
    privacy: privacy ?? this.privacy,
    availability: availability ?? this.availability,
    zones: zones ?? this.zones,
    photoUrl: photoUrl != null ? photoUrl() : this.photoUrl,
  );
}
