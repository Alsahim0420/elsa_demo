part of 'checkout_bloc.dart';

sealed class CheckoutEvent {
  const CheckoutEvent();
}

/// Abre la compra. Sin [mode] empieza en «Elige cómo continuar».
final class CheckoutStarted extends CheckoutEvent {
  const CheckoutStarted({this.mode, this.planId});
  final CheckoutMode? mode;
  final String? planId;
}

final class CheckoutModeChosen extends CheckoutEvent {
  const CheckoutModeChosen(this.mode);
  final CheckoutMode mode;
}

/// «Continuar» en el paso en que se esté.
final class CheckoutContinued extends CheckoutEvent {
  const CheckoutContinued();
}

/// Flecha atrás o «Cambiar».
final class CheckoutBack extends CheckoutEvent {
  const CheckoutBack();
}

final class CheckoutPlanSelected extends CheckoutEvent {
  const CheckoutPlanSelected(this.planId);
  final String planId;
}

final class CheckoutRetried extends CheckoutEvent {
  const CheckoutRetried();
}

// ── Código de descuento ──
final class CheckoutCodeOpened extends CheckoutEvent {
  const CheckoutCodeOpened();
}

final class CheckoutCodeChanged extends CheckoutEvent {
  const CheckoutCodeChanged(this.code);
  final String code;
}

final class CheckoutCodeApplied extends CheckoutEvent {
  const CheckoutCodeApplied();
}

final class CheckoutCodeRemoved extends CheckoutEvent {
  const CheckoutCodeRemoved();
}

// ── Medio de pago ──
final class CheckoutMethodTabChanged extends CheckoutEvent {
  const CheckoutMethodTabChanged(this.kind);
  final PaymentMethodKind kind;
}

/// Abre «¿Con qué pagas?» (desde «Cambiar» o «Probar con otro medio»).
final class CheckoutMethodRequested extends CheckoutEvent {
  const CheckoutMethodRequested();
}

final class CheckoutCardChanged extends CheckoutEvent {
  const CheckoutCardChanged({this.number, this.holder, this.expiry, this.cvc});
  final String? number;
  final String? holder;
  final String? expiry;
  final String? cvc;
}

final class CheckoutPhoneChanged extends CheckoutEvent {
  const CheckoutPhoneChanged(this.phone);
  final String phone;
}

/// Reglamento y datos personales (PAG-008).
final class CheckoutAcceptChanged extends CheckoutEvent {
  const CheckoutAcceptChanged(this.value);
  final bool value;
}

/// «Ya la aprobé».
final class CheckoutNequiChecked extends CheckoutEvent {
  const CheckoutNequiChecked();
}

/// Autorización del cobro automático (PAG-009, PAG-012).
final class CheckoutAuthorizeChanged extends CheckoutEvent {
  const CheckoutAuthorizeChanged(this.value);
  final bool value;
}
