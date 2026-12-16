part of 'my_plan_bloc.dart';

sealed class MyPlanEvent {
  const MyPlanEvent();
}

final class MyPlanStarted extends MyPlanEvent {
  const MyPlanStarted();
}

final class _Changed extends MyPlanEvent {
  const _Changed(this.subscription);
  final Subscription subscription;
}

/// Plan elegido en «Cambiar de plan» (PAG-014).
final class MyPlanChangePlanSelected extends MyPlanEvent {
  const MyPlanChangePlanSelected(this.planId);
  final String planId;
}

final class MyPlanChangePlanAuthorized extends MyPlanEvent {
  const MyPlanChangePlanAuthorized(this.value);
  final bool value;
}

final class MyPlanChangePlanSubmitted extends MyPlanEvent {
  const MyPlanChangePlanSubmitted();
}

/// «Sí, cancelar» (PAG-015).
final class MyPlanCancelConfirmed extends MyPlanEvent {
  const MyPlanCancelConfirmed();
}
