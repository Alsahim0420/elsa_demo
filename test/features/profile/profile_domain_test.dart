import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/features/live_tracking/data/repositories/tracking_repository_impl.dart';
import 'package:app_elsa_360/features/profile/data/models/profile_model.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/profile/domain/services/units.dart';
import 'package:app_elsa_360/features/profile/domain/services/zone_calculator.dart';
import 'package:app_elsa_360/features/profile/domain/validators/profile_validators.dart';
import 'package:app_elsa_360/features/profile/presentation/widgets/profile_texts.dart';
import 'package:app_elsa_360/features/training/domain/entities/zones.dart';
import 'package:flutter_test/flutter_test.dart';

const s = AppStringsEs();

List<(int?, int?)> pairs(List<ZoneRange> zones) => [
  for (final z in zones) (z.from, z.to),
];

void main() {
  group('ZoneCalculator · potencia (Coggan sobre FTP)', () {
    test('FTP 240 W da las zonas de PER-012', () {
      final z = ZoneCalculator.calculate(ZoneMetric.power, 240);
      expect(pairs(z), [
        (null, 131),
        (132, 180),
        (181, 216),
        (217, 252),
        (253, 288),
        (289, null),
      ]);
      expect(
        [for (final r in z) zoneRangeText(s, ZoneMetric.power, r)],
        [
          'Menos de 132 W',
          '132 a 180 W',
          '181 a 216 W',
          '217 a 252 W',
          '253 a 288 W',
          'Más de 288 W',
        ],
      );
    });

    test('FTP 250 W da las de la variante «Editar» (138 · 187 · 225 · 262 · '
        '300)', () {
      final z = ZoneCalculator.calculate(ZoneMetric.power, 250);
      expect(z.first.to! + 1, 138);
      expect([for (final r in z.skip(1).take(4)) r.to], [187, 225, 262, 300]);
    });

    test('siempre seis zonas contiguas y válidas en todo el rango', () {
      final (min, max) = ProfileValidators.thresholdRange[ZoneMetric.power]!;
      for (var ftp = min; ftp <= max; ftp++) {
        final z = ZoneCalculator.calculate(ZoneMetric.power, ftp);
        expect(z, hasLength(6));
        expect(ProfileValidators.zones(z), isNull, reason: 'FTP $ftp');
      }
    });
  });

  group('ZoneCalculator · frecuencia cardiaca (propuesto, Coggan LTHR)', () {
    test('umbral de 168 lpm: cinco zonas', () {
      final z = ZoneCalculator.calculate(ZoneMetric.heartRate, 168);
      expect(pairs(z), [
        (null, 114),
        (115, 139),
        (140, 157),
        (158, 176),
        (177, null),
      ]);
      expect(
        zoneRangeText(s, ZoneMetric.heartRate, z.first),
        'Menos de 115 lpm',
      );
    });

    test('válidas en todo el rango de umbrales', () {
      final (min, max) =
          ProfileValidators.thresholdRange[ZoneMetric.heartRate]!;
      for (var t = min; t <= max; t++) {
        final z = ZoneCalculator.calculate(ZoneMetric.heartRate, t);
        expect(z, hasLength(ZoneCalculator.countOf(ZoneMetric.heartRate)));
        expect(ProfileValidators.zones(z), isNull, reason: 'LTHR $t');
      }
    });
  });

  group('ZoneCalculator.withEnd y validación de zonas', () {
    final base = ZoneCalculator.calculate(ZoneMetric.power, 240);

    test('mover un final corre el comienzo de la siguiente', () {
      final z = ZoneCalculator.withEnd(base, 1, 190);
      expect(z[1], const ZoneRange(from: 132, to: 190));
      expect(z[2], const ZoneRange(from: 191, to: 216));
      expect(ProfileValidators.zones(z), isNull);
    });

    test('un final antes del comienzo: zona fuera de orden', () {
      final z = ZoneCalculator.withEnd(base, 1, 120);
      expect(ProfileValidators.zones(z), (ProfileError.zoneOrder, 1));
    });

    test('un final más allá de la zona siguiente: se solapan', () {
      final z = ZoneCalculator.withEnd(base, 1, 230);
      expect(ProfileValidators.zones(z), (ProfileError.zoneOrder, 2));
    });

    test('huecos, solapes y límites abiertos', () {
      expect(
        ProfileValidators.zones(const [
          ZoneRange(to: 100),
          ZoneRange(from: 105, to: 150),
          ZoneRange(from: 151),
        ]),
        (ProfileError.zoneGap, 1),
      );
      expect(
        ProfileValidators.zones(const [
          ZoneRange(to: 100),
          ZoneRange(from: 100, to: 150),
          ZoneRange(from: 151),
        ]),
        (ProfileError.zoneOverlap, 1),
      );
      expect(
        ProfileValidators.zones(const [
          ZoneRange(from: 1, to: 100),
          ZoneRange(from: 101),
        ]),
        (ProfileError.zoneEnds, 0),
      );
      expect(
        ProfileValidators.zones(const [
          ZoneRange(to: 100),
          ZoneRange(from: 101, to: 200),
        ]),
        (ProfileError.zoneEnds, 1),
      );
      expect(ProfileValidators.zones(const []), (ProfileError.zoneEnds, 0));
    });
  });

  group('Units (todo en métrico; solo distancias en millas)', () {
    test('km ↔ millas', () {
      expect(Units.kmToMiles(1.609344), closeTo(1, 1e-9));
      expect(Units.milesToKm(10), closeTo(16.09344, 1e-9));
      expect(Units.milesToKm(Units.kmToMiles(412)), closeTo(412, 1e-9));
      expect(Units.kmToMiles(0), 0);
    });

    test('decimales con coma o punto', () {
      expect(Units.parseDecimal('68,5'), 68.5);
      expect(Units.parseDecimal(' 68.5 '), 68.5);
      expect(Units.parseDecimal(''), isNull);
      expect(Units.parseDecimal('abc'), isNull);
    });

    test('textos con unidades', () {
      expect(s.profileDistance(412, miles: false), '412 km');
      expect(s.profileDistance(412, miles: true), '256 mi');
      expect(s.profileDistance(42.2, miles: false), '42,2 km');
      expect(s.profileDuration(1290), '21 h 30 min');
      expect(s.profileDuration(45), '45 min');
      expect(s.profileDuration(120), '2 h');
      expect(s.profileElevation(5840), '5.840 m');
      expect(s.toTargetWeight(3.5), 'Te faltan 3,5 kg por bajar');
      expect(s.toTargetWeight(-2), 'Te faltan 2 kg por subir');
      expect(s.toTargetWeight(0), 'Estás en tu peso objetivo');
      expect(s.zonesThresholdPower(240), 'Umbral de referencia: FTP 240 W');
      expect(
        s.zonesEstimated(DateTime(2026, 12, 2)),
        'Estimadas · Última actualización: 2 dic 2026',
      );
      expect(
        s.zonesCustom(DateTime(2026, 12, 4)),
        'Propias · 4 de diciembre de 2026',
      );
      expect(
        s.profileStravaSynced(const Duration(hours: 2)),
        'Strava · Sincronizado hace 2 h',
      );
      expect(s.profileStreak(12), 'Racha actual · 12 días');
    });
  });

  group('ProfileValidators', () {
    final now = DateTime(2026, 12, 10);

    test('teléfono celular de Colombia', () {
      expect(ProfileValidators.phone('+57 300 123 4567'), isNull);
      expect(ProfileValidators.phone('3001234567'), isNull);
      expect(ProfileValidators.phone('300 123 4567'), isNull);
      expect(ProfileValidators.phone(''), ProfileError.required);
      expect(ProfileValidators.phone('', optional: true), isNull);
      expect(
        ProfileValidators.phone('+1 300 123 4567'),
        ProfileError.phoneInvalid,
      );
      expect(ProfileValidators.phone('6041234567'), ProfileError.phoneInvalid);
      expect(ProfileValidators.phone('300123456'), ProfileError.phoneInvalid);
      expect(
        ProfileValidators.phone('300-abc-4567'),
        ProfileError.phoneInvalid,
      );
    });

    test('fecha de nacimiento: de 16 a 100 años, el día exacto cuenta', () {
      expect(
        ProfileValidators.birthDate(null, now: now),
        ProfileError.required,
      );
      expect(
        ProfileValidators.birthDate(DateTime(2010, 12, 10), now: now),
        isNull,
      );
      expect(
        ProfileValidators.birthDate(DateTime(2010, 12, 11), now: now),
        ProfileError.tooYoung,
      );
      expect(
        ProfileValidators.birthDate(DateTime(1926, 12, 10), now: now),
        isNull,
      );
      expect(
        ProfileValidators.birthDate(DateTime(1925, 12, 9), now: now),
        ProfileError.tooOld,
      );
      expect(
        ProfileValidators.birthDate(DateTime(2027), now: now),
        ProfileError.dateInvalid,
      );
      expect(ProfileValidators.parseDate('14/03/1990'), DateTime(1990, 3, 14));
      expect(ProfileValidators.parseDate('31/02/1990'), isNull);
      expect(ProfileValidators.parseDate('1990-03-14'), isNull);
    });

    test('nombre, documento y contacto de emergencia', () {
      expect(ProfileValidators.fullName(' '), ProfileError.required);
      expect(ProfileValidators.fullName('Al'), ProfileError.nameTooShort);
      expect(ProfileValidators.fullName('Laura Gómez'), isNull);
      expect(ProfileValidators.document(''), isNull);
      expect(ProfileValidators.document('1.020.345.678'), isNull);
      expect(ProfileValidators.document('1234'), ProfileError.documentInvalid);
      expect(
        ProfileValidators.document('12AB34'),
        ProfileError.documentInvalid,
      );
      expect(ProfileValidators.contactName('', ''), isNull);
      expect(ProfileValidators.contactPhone('', ''), isNull);
      expect(
        ProfileValidators.contactName('', '3001234567'),
        ProfileError.contactIncomplete,
      );
      expect(
        ProfileValidators.contactPhone('Marta', ''),
        ProfileError.contactIncomplete,
      );
      expect(
        ProfileValidators.contactPhone('Marta', '123'),
        ProfileError.phoneInvalid,
      );
    });

    test('peso, estatura, horas y umbral en sus bordes', () {
      expect(ProfileValidators.weight('30'), isNull);
      expect(ProfileValidators.weight('250'), isNull);
      expect(ProfileValidators.weight('29,9'), ProfileError.weightRange);
      expect(ProfileValidators.weight('250,5'), ProfileError.weightRange);
      expect(ProfileValidators.weight('', optional: true), isNull);
      expect(ProfileValidators.height('120'), isNull);
      expect(ProfileValidators.height('231'), ProfileError.heightRange);
      expect(ProfileValidators.height('1,70'), ProfileError.heightRange);
      expect(ProfileValidators.dayHours(''), isNull);
      expect(ProfileValidators.dayHours('24'), isNull);
      expect(ProfileValidators.dayHours('24,5'), ProfileError.hoursMax);
      expect(ProfileValidators.dayHours('0'), ProfileError.hoursInvalid);
      expect(ProfileValidators.threshold('50', ZoneMetric.power), isNull);
      expect(
        ProfileValidators.threshold('49', ZoneMetric.power),
        ProfileError.thresholdRange,
      );
      expect(
        ProfileValidators.threshold('221', ZoneMetric.heartRate),
        ProfileError.thresholdRange,
      );
      expect(
        ProfileValidators.threshold('', ZoneMetric.power),
        ProfileError.required,
      );
    });
  });

  group('Perfil', () {
    final zones = ZoneSet(
      sport: ProfileSport.cycling,
      metric: ZoneMetric.power,
      threshold: 240,
      estimatedThreshold: 240,
      zones: ZoneCalculator.calculate(ZoneMetric.power, 240),
      source: ZoneSource.custom,
      updatedAt: DateTime(2026, 9, 6),
    );

    test('zonas propias: «Revisa tus zonas» pasados 90 días', () {
      expect(zones.needsReview(DateTime(2026, 12, 5)), isFalse);
      expect(zones.needsReview(DateTime(2026, 12, 6)), isTrue);
      expect(
        zones
            .copyWith(source: ZoneSource.estimated)
            .needsReview(DateTime(2027)),
        isFalse,
      );
    });

    test('menor de edad y datos básicos (vista para el onboarding)', () {
      final p = Profile(
        userId: 'u',
        personal: PersonalData(birthDate: DateTime(2009, 12, 11)),
        body: const BodyMetrics(weightKg: 60, heightCm: 165),
      );
      expect(p.isMinor(DateTime(2026, 12, 10)), isTrue);
      expect(p.isMinor(DateTime(2027, 12, 11)), isFalse);
      expect(p.basic.weightKg, 60);
      expect(p.basic.missing, {BasicField.sex, BasicField.level});
      final merged = p.withBasic(
        const BasicProfile(sex: Sex.female, weightKg: 61),
      );
      expect(merged.body.weightKg, 61);
      expect(merged.body.heightCm, 165);
      expect(merged.personal.sex, Sex.female);
    });

    test('el modelo ida y vuelta conserva todo (snake_case)', () {
      final p = Profile(
        userId: 'u',
        personal: const PersonalData(
          fullName: 'Laura Gómez',
          emergencyContact: EmergencyContact(name: 'Marta', phone: '300'),
          bloodType: BloodType.oPositive,
        ),
        body: const BodyMetrics(weightKg: 68.5, targetWeightKg: 65),
        availability: const WeeklyAvailability().withDay(
          0,
          const DayAvailability(slots: {DaySlot.morning}, maxHours: 1.5),
        ),
        zones: TrainingZones([zones]),
      );
      final json = ProfileModel.fromEntity(p).toJson();
      expect(json, containsPair('user_id', 'u'));
      final back = ProfileModel.fromJson(json).toEntity();
      expect(back.body.targetWeightKg, 65);
      expect(back.personal.emergencyContact.name, 'Marta');
      expect(back.availability.days.first.maxHours, 1.5);
      expect(back.availability.days.first.slots, {DaySlot.morning});
      expect(
        back.zones.of(ProfileSport.cycling, ZoneMetric.power)?.zones,
        zones.zones,
      );
    });
  });

  group('Fuente única en otras secciones', () {
    test('Entreno: las zonas de la semana toman los límites del perfil', () {
      const week = WeekZones(
        maxHr: 192,
        zones: [
          HeartRateZone(number: 1, fromBpm: 0, toBpm: 106, share: 0.2),
          HeartRateZone(number: 2, fromBpm: 106, toBpm: 146, share: 0.45),
          HeartRateZone(number: 3, fromBpm: 146, toBpm: 169, share: 0.15),
          HeartRateZone(number: 4, fromBpm: 169, toBpm: 179, share: 0.1),
          HeartRateZone(number: 5, fromBpm: 179, toBpm: 196, share: 0.07),
          HeartRateZone(number: 6, fromBpm: 196, toBpm: 240, share: 0.03),
        ],
      );
      final z = week.withBounds(
        ZoneCalculator.calculate(ZoneMetric.heartRate, 168),
      );
      expect(z.zones, hasLength(5));
      expect(
        [for (final x in z.zones) (x.fromBpm, x.toBpm)],
        [(0, 114), (115, 139), (140, 157), (158, 176), (177, 192)],
      );
      expect(z.zones.last.share, closeTo(0.10, 1e-9));
      expect(z.zones.fold<double>(0, (a, x) => a + x.share), closeTo(1, 1e-9));
    });

    test('seguimiento: el contacto de emergencia del perfil en 10 dígitos', () {
      Profile withContact(String phone) => Profile(
        userId: 'u',
        personal: PersonalData(
          emergencyContact: EmergencyContact(name: 'Marta', phone: phone),
        ),
      );
      expect(
        TrackingRepositoryImpl.contactsOf(withContact('300 123 4567'))
            .single
            .phone,
        '3001234567',
      );
      expect(
        TrackingRepositoryImpl.contactsOf(withContact('+57 300 123 4567'))
            .single
            .phone,
        '3001234567',
      );
      expect(
        TrackingRepositoryImpl.contactsOf(const Profile(userId: 'u')),
        isEmpty,
      );
    });
  });
}
