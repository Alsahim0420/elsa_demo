part of 'entitlements_bloc.dart';

sealed class EntitlementsEvent {
  const EntitlementsEvent();
}

/// Pide la suscripción al servidor.
final class EntitlementsStarted extends EntitlementsEvent {
  const EntitlementsStarted();
}

/// Empieza la prueba de 14 días sin tarjeta.
final class EntitlementsTrialRequested extends EntitlementsEvent {
  const EntitlementsTrialRequested();
}

final class _SnapshotChanged extends EntitlementsEvent {
  const _SnapshotChanged(this.snapshot);
  final BillingSnapshot snapshot;
}
