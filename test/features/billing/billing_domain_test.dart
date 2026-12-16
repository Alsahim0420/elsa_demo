import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/entities/entitlements.dart';
import 'package:app_elsa_360/features/billing/domain/entities/pro_feature.dart';
import 'package:app_elsa_360/features/billing/domain/entities/subscription.dart';
import 'package:app_elsa_360/features/billing/domain/services/subscription_rules.dart';
import 'package:app_elsa_360/features/billing/domain/validators/payment_validators.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/app_notification.dart';
import 'package:app_elsa_360/features/notifications/domain/services/notification_rules.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:flutter_test/flutter_test.dart';

import 'billing_test_helpers.dart';

/// Hoy de todas las pruebas: 10 dic 2026, 9:00.
final now = billingNow;
DateTime day(int offset) => DateTime(now.year, now.month, now.day + offset);

Subscription trial(int left, {bool extended = false}) => Subscription(
  status: SubscriptionStatus.trial,
  registeredAt: day(-(7 - left)),
  endsAt: day(left),
  trialDaysUsed: 7 - left,
  trialDaysTotal: 7,
  trialExtended: extended,
);

Subscription paid({
  required int left,
  bool renews = true,
  SubscriptionStatus status = SubscriptionStatus.active,
  DateTime? registeredAt,
}) => Subscription(
  status: status,
  registeredAt: registeredAt ?? day(-400),
  plan: FakeBilling.monthly,
  endsAt: day(left),
  renews: renews,
);

void main() {
  group('Derechos (EntitlementRules, reloj fijo)', () {
    test('sin suscripción: Freemium', () {
      expect(EntitlementRules.of(null, now), Entitlements.freemium);
    });

    test('Freemium: límites de PAG-002 y nutrición los 2 primeros meses', () {
      final fresh = Subscription.freemium(day(-30));
      final e = EntitlementRules.of(fresh, now);
      expect(e.pro, isFalse);
      expect(e.nutritionCoach, isTrue);
      expect(e.limit(ProFeature.clubs), 5);
      expect(e.limit(ProFeature.events), 1);
      expect(e.limit(ProFeature.races), 1);
      expect(e.limit(ProFeature.trainingPlans), 1);
      expect(e.limit(ProFeature.coachMessages), 1);
      expect(e.has(ProFeature.racePlans), isFalse);
      expect(e.has(ProFeature.sendToDevice), isFalse);
      expect(e.feedbackDelay, const Duration(hours: 6));
      expect(e.allows(ProFeature.clubs, used: 4), isTrue);
      expect(e.allows(ProFeature.clubs, used: 5), isFalse);

      // A los 2 meses del registro se cierra el coach de nutrición.
      final old = Subscription.freemium(day(-61));
      expect(EntitlementRules.of(old, now).nutritionCoach, isFalse);
    });

    test('prueba: Pro hasta el último instante; luego Freemium', () {
      final t = trial(1);
      expect(EntitlementRules.of(t, now).pro, isTrue);
      expect(EntitlementRules.of(t, day(1)).pro, isFalse);
      expect(
        EntitlementRules.of(t, day(1).subtract(const Duration(minutes: 1))).pro,
        isTrue,
      );
    });

    test('Pro: sin límites y feedback al instante', () {
      final e = EntitlementRules.of(paid(left: 20), now);
      expect(e, Entitlements.allPro);
      for (final f in ProFeature.values) {
        expect(e.has(f), isTrue, reason: '$f');
      }
      expect(e.limit(ProFeature.clubs), isNull);
      expect(e.limit(ProFeature.coachMessages), 15);
      expect(e.feedbackDelay, Duration.zero);
    });

    test('periodo terminado sin renovación: pierde Pro; con renovación, '
        'sigue mientras el servidor confirma', () {
      expect(
        EntitlementRules.of(paid(left: -1, renews: false), now).pro,
        isFalse,
      );
      expect(EntitlementRules.of(paid(left: -1), now).pro, isTrue);
    });

    test('periodo de gracia: Pro hasta su fin', () {
      final g = paid(left: 2, status: SubscriptionStatus.gracePeriod);
      expect(EntitlementRules.of(g, now).pro, isTrue);
      expect(EntitlementRules.of(g, day(3)).pro, isFalse);
    });

    test('vencida: Freemium', () {
      final s = paid(left: -10, status: SubscriptionStatus.expired);
      expect(EntitlementRules.of(s, now).pro, isFalse);
    });
  });

  group('HasEntitlement y WatchEntitlements', () {
    test('una sola consulta con la fecha inyectada', () async {
      final billing = StubBilling();
      expect(billing.has.current.pro, isFalse);
      expect(billing.has(ProFeature.clubs, used: 4), isTrue);
      expect(billing.has(ProFeature.clubs, used: 5), isFalse);
      expect(billing.has.limit(ProFeature.events), 1);

      final next = billing.watch().first;
      billing.setPro(true);
      expect((await next).pro, isTrue);
      expect(billing.has(ProFeature.clubs, used: 50), isTrue);
    });

    test('el reloj manda: la misma prueba vence al día siguiente', () {
      final s = trial(1);
      expect(EntitlementRules.of(s, now).pro, isTrue);
      expect(
        EntitlementRules.of(s, now.add(const Duration(days: 2))).pro,
        isFalse,
      );
    });
  });

  group('Reglas de la suscripción', () {
    test('chip del plan', () {
      expect(SubscriptionRules.chip(null, now).kind, PlanChipKind.wantPro);
      expect(
        SubscriptionRules.chip(trial(5), now),
        const PlanChip(PlanChipKind.trial, 5),
      );
      expect(
        SubscriptionRules.chip(paid(left: 5), now),
        const PlanChip(PlanChipKind.renewing, 5),
      );
      expect(
        SubscriptionRules.chip(paid(left: 5, renews: false), now),
        const PlanChip(PlanChipKind.ending, 5),
      );
      expect(
        SubscriptionRules.chip(paid(left: 40), now),
        const PlanChip(PlanChipKind.pro),
      );
      expect(
        SubscriptionRules.chip(Subscription.freemium(day(-1)), now).kind,
        PlanChipKind.wantPro,
      );
    });

    test('«Elige tu plan» solo los últimos 3 días de la prueba', () {
      expect(SubscriptionRules.trialEnding(trial(4), now), isFalse);
      expect(SubscriptionRules.trialEnding(trial(3), now), isTrue);
      expect(
        SubscriptionRules.trialEnding(trial(2, extended: true), now),
        isFalse,
      );
    });

    test('cancelar y cambiar de plan', () {
      expect(SubscriptionRules.canCancel(paid(left: 20), now), isTrue);
      expect(
        SubscriptionRules.canCancel(paid(left: 20, renews: false), now),
        isFalse,
      );
      expect(SubscriptionRules.canChangePlan(paid(left: 20), now), isTrue);
      expect(SubscriptionRules.canChangePlan(trial(5), now), isFalse);
      expect(
        SubscriptionRules.canChangePlan(trial(5, extended: true), now),
        isTrue,
      );
    });

    test('vista de Mi plan', () {
      expect(
        SubscriptionRules.view(Subscription.freemium(day(-1)), now),
        MyPlanView.freemium,
      );
      expect(SubscriptionRules.view(trial(5), now), MyPlanView.trial);
      expect(SubscriptionRules.view(paid(left: 20), now), MyPlanView.renewing);
      expect(
        SubscriptionRules.view(paid(left: 20, renews: false), now),
        MyPlanView.ending,
      );
      expect(
        SubscriptionRules.view(
          paid(left: 2, status: SubscriptionStatus.gracePeriod),
          now,
        ),
        MyPlanView.grace,
      );
      final queued = paid(left: 20, renews: false).copyWith(
        queued: () => QueuedAccess(kind: QueuedKind.gift, until: day(34)),
      );
      expect(SubscriptionRules.view(queued, now), MyPlanView.queuedGift);
    });

    test('días que quedan: por calendario y nunca negativos', () {
      expect(SubscriptionRules.daysLeft(trial(5), now), 5);
      expect(SubscriptionRules.daysLeft(paid(left: -3), now), 0);
    });
  });

  group('Validadores de pago', () {
    test('Nequi: diez dígitos que empiezan por 3', () {
      expect(PaymentValidators.nequi(''), PaymentFieldError.required);
      expect(PaymentValidators.nequi('300 123 4567'), isNull);
      expect(
        PaymentValidators.nequi('200 123 4567'),
        PaymentFieldError.invalidPhone,
      );
      expect(
        PaymentValidators.nequi('300 123'),
        PaymentFieldError.invalidPhone,
      );
    });

    test('tarjeta: Luhn y largo', () {
      expect(PaymentValidators.cardNumber(FakeBilling.cardApproved), isNull);
      expect(PaymentValidators.cardNumber(FakeBilling.cardDeclined), isNull);
      expect(
        PaymentValidators.cardNumber('4242 4242 4242 4241'),
        PaymentFieldError.invalidCard,
      );
      expect(
        PaymentValidators.cardNumber('4242'),
        PaymentFieldError.invalidCard,
      );
      expect(PaymentValidators.cardNumber(''), PaymentFieldError.required);
    });

    test('vencimiento MM/AA desde este mes', () {
      expect(PaymentValidators.expiry('12/26', now), isNull);
      expect(
        PaymentValidators.expiry('11/26', now),
        PaymentFieldError.invalidExpiry,
      );
      expect(
        PaymentValidators.expiry('13/30', now),
        PaymentFieldError.invalidExpiry,
      );
      expect(
        PaymentValidators.expiry('1/3', now),
        PaymentFieldError.invalidExpiry,
      );
      expect(PaymentValidators.expiry('', now), PaymentFieldError.required);
    });

    test('código de seguridad, titular y aceptar', () {
      expect(PaymentValidators.cvc('123'), isNull);
      expect(PaymentValidators.cvc('1234'), isNull);
      expect(PaymentValidators.cvc('12'), PaymentFieldError.invalidCvc);
      expect(PaymentValidators.cvc('12a'), PaymentFieldError.invalidCvc);
      expect(PaymentValidators.holder('  '), PaymentFieldError.required);
      expect(PaymentValidators.accepted(false), PaymentFieldError.mustAccept);
      expect(PaymentValidators.accepted(true), isNull);
    });

    test('códigos: se normalizan y solo letras y números', () {
      expect(PaymentValidators.normalizeCode(' nairo3m '), 'NAIRO3M');
      expect(PaymentValidators.code('nairo3m'), isNull);
      expect(PaymentValidators.code('NA'), PaymentFieldError.invalidCode);
      expect(PaymentValidators.code('NAIRO-3M'), PaymentFieldError.invalidCode);
      expect(PaymentValidators.code(''), PaymentFieldError.required);
    });
  });

  test('avisos del plan: siempre activos aunque se apague todo', () {
    const off = NotificationPrefs(
      events: false,
      clubs: false,
      trainingReminders: false,
      social: false,
      challenges: false,
      coach: false,
    );
    expect(
      NotificationRules.enabled(off, NotificationCategory.account),
      isTrue,
    );
    expect(
      NotificationType.proRenewalFailed.category,
      NotificationCategory.account,
    );
  });
}
