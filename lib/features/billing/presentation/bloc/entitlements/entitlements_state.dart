part of 'entitlements_bloc.dart';

enum EntitlementsStatus { initial, loading, ready, failure }

final class EntitlementsState {
  const EntitlementsState({
    this.status = EntitlementsStatus.initial,
    this.subscription,
    this.entitlements = Entitlements.freemium,
    this.chip = const PlanChip(PlanChipKind.wantPro),
    this.trialEnding = false,
    this.verifying = false,
    this.trialErrorId = 0,
    this.catalog,
  });

  /// Planes para «Elige tu plan» de Inicio (solo al terminar la prueba).
  final PlanCatalog? catalog;

  /// Cambia si no se pudo empezar la prueba.
  final int trialErrorId;

  final EntitlementsStatus status;
  final Subscription? subscription;
  final Entitlements entitlements;
  final PlanChip chip;

  /// Últimos 3 días de la prueba (Inicio · «Elige tu plan»).
  final bool trialEnding;

  /// Se compró y el servidor aún no confirma.
  final bool verifying;

  bool get pro => entitlements.pro;
  bool has(ProFeature f) => entitlements.has(f);

  /// Pago único en validación (Inicio · aviso de PAG-010).
  bool get paymentPending => subscription?.pendingPlan != null;

  EntitlementsState copyWith({
    EntitlementsStatus? status,
    Subscription? Function()? subscription,
    Entitlements? entitlements,
    PlanChip? chip,
    bool? trialEnding,
    bool? verifying,
    int? trialErrorId,
    PlanCatalog? Function()? catalog,
  }) => EntitlementsState(
    status: status ?? this.status,
    subscription: subscription != null ? subscription() : this.subscription,
    entitlements: entitlements ?? this.entitlements,
    chip: chip ?? this.chip,
    trialEnding: trialEnding ?? this.trialEnding,
    verifying: verifying ?? this.verifying,
    trialErrorId: trialErrorId ?? this.trialErrorId,
    catalog: catalog != null ? catalog() : this.catalog,
  );
}
