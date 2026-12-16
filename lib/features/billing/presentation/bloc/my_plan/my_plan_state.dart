part of 'my_plan_bloc.dart';

enum MyPlanStatus { loading, ready, failure }

/// Lo que acaba de terminar (para el aviso).
enum MyPlanDone { none, planChanged, cancelled, failed }

final class MyPlanState {
  const MyPlanState({
    this.status = MyPlanStatus.loading,
    this.subscription,
    this.catalog,
    this.view = MyPlanView.freemium,
    this.daysLeft = 0,
    this.canCancel = false,
    this.canChangePlan = false,
    this.selectedPlanId,
    this.authorized = false,
    this.busy = false,
    this.failure,
    this.done = MyPlanDone.none,
    this.doneId = 0,
  });

  final MyPlanStatus status;
  final Subscription? subscription;
  final PlanCatalog? catalog;
  final MyPlanView view;
  final int daysLeft;
  final bool canCancel;
  final bool canChangePlan;

  /// En «Cambiar de plan».
  final String? selectedPlanId;
  final bool authorized;
  final bool busy;
  final BillingFailureType? failure;
  final MyPlanDone done;
  final int doneId;

  /// El plan del próximo cobro.
  ProPlan? get nextPlan => subscription?.scheduledPlan ?? subscription?.plan;

  MyPlanState copyWith({
    MyPlanStatus? status,
    Subscription? Function()? subscription,
    PlanCatalog? Function()? catalog,
    MyPlanView? view,
    int? daysLeft,
    bool? canCancel,
    bool? canChangePlan,
    String? Function()? selectedPlanId,
    bool? authorized,
    bool? busy,
    BillingFailureType? Function()? failure,
    MyPlanDone? done,
    int? doneId,
  }) => MyPlanState(
    status: status ?? this.status,
    subscription: subscription != null ? subscription() : this.subscription,
    catalog: catalog != null ? catalog() : this.catalog,
    view: view ?? this.view,
    daysLeft: daysLeft ?? this.daysLeft,
    canCancel: canCancel ?? this.canCancel,
    canChangePlan: canChangePlan ?? this.canChangePlan,
    selectedPlanId: selectedPlanId != null
        ? selectedPlanId()
        : this.selectedPlanId,
    authorized: authorized ?? this.authorized,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
    done: done ?? this.done,
    doneId: doneId ?? this.doneId,
  );
}
