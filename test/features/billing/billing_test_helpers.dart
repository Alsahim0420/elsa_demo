import 'dart:async';

import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/entities/subscription.dart';
import 'package:app_elsa_360/features/billing/domain/repositories/billing_repository.dart';
import 'package:app_elsa_360/features/billing/domain/usecases/billing_usecases.dart';

/// Reloj fijo de las pruebas de pagos (igual que `testNow` de objetivos).
final billingNow = DateTime(2026, 12, 10, 9);

/// Suscripción Pro anual con un año por delante.
Subscription proSubscription([DateTime? now]) {
  final at = now ?? billingNow;
  return Subscription(
    status: SubscriptionStatus.active,
    registeredAt: at.subtract(const Duration(days: 30)),
    plan: FakeBilling.annual,
    endsAt: at.add(const Duration(days: 359)),
    renews: true,
  );
}

/// Repositorio de pagos mínimo para las pruebas de otras funciones: solo
/// responde `current` y `changes`. [setPro] simula que se compró (o que se
/// perdió Pro) y avisa por `changes`.
class StubBilling implements BillingRepository {
  StubBilling({this._pro = false});

  bool _pro;
  final _changes = StreamController<BillingSnapshot>.broadcast();

  bool get pro => _pro;

  void setPro(bool value) {
    _pro = value;
    _changes.add(current);
  }

  /// Derechos con el reloj fijo.
  HasEntitlement get has => HasEntitlement(this, () => billingNow);
  WatchEntitlements get watch => WatchEntitlements(this, () => billingNow);

  @override
  BillingSnapshot get current => BillingSnapshot(
    subscription: _pro
        ? proSubscription()
        : Subscription.freemium(billingNow.subtract(const Duration(days: 365))),
  );

  @override
  Stream<BillingSnapshot> get changes => _changes.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('StubBilling: ${invocation.memberName}');
}
