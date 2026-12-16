part of 'checkout_bloc.dart';

enum CheckoutStatus { loading, ready, failure }

enum CheckoutStep {
  /// «Elige cómo continuar» (PAG-006).
  choose,

  /// «Elige tu plan» (PAG-007) o «Extiende tu prueba» (PAG-012).
  plan,

  /// «¿Con qué pagas?» (PAG-008).
  method,

  /// «Apruébalo en tu app de Nequi».
  nequiWaiting,

  /// «Revisa y paga» (PAG-009).
  review,

  /// Resultado (PAG-009 y PAG-010).
  result,
}

/// Avisos de una vez (toast o texto bajo el botón).
enum CheckoutNotice {
  none,
  nequiPending,
  priceChanged,
  gatewayFailed,
  saveFailed,
  offline,
  samePlan,
}

final class CheckoutState {
  const CheckoutState({
    this.status = CheckoutStatus.loading,
    this.step = CheckoutStep.choose,
    this.mode = CheckoutMode.subscribe,
    this.chosen,
    this.firstStep = CheckoutStep.choose,
    this.catalog,
    this.subscription,
    this.planId,
    this.codeOpen = false,
    this.code = '',
    this.quote,
    this.codeError = false,
    this.applyingCode = false,
    this.contracts,
    this.contractsStatus = CheckoutStatus.loading,
    this.methodKind = PaymentMethodKind.nequi,
    this.card = const CardDetails(number: '', holder: '', expiry: '', cvc: ''),
    this.phone = '',
    this.accepted = false,
    this.showErrors = false,
    this.method,
    this.nequi,
    this.authorized = false,
    this.busy = false,
    this.verifying = false,
    this.outcome,
    this.notice = CheckoutNotice.none,
    this.noticeId = 0,
    this.today,
  });

  /// Para validar el vencimiento (el reloj del bloc).
  final DateTime? today;

  final CheckoutStatus status;
  final CheckoutStep step;
  final CheckoutMode mode;

  /// Lo marcado en «Elige cómo continuar» (aún sin «Continuar»).
  final CheckoutMode? chosen;
  final CheckoutStep firstStep;
  final PlanCatalog? catalog;
  final Subscription? subscription;
  final String? planId;

  final bool codeOpen;
  final String code;
  final DiscountQuote? quote;

  /// «Código no válido, no se aplica descuento.»
  final bool codeError;
  final bool applyingCode;

  final PaymentContracts? contracts;
  final CheckoutStatus contractsStatus;
  final PaymentMethodKind methodKind;

  /// Solo en memoria mientras se escribe; nunca se guarda.
  final CardDetails card;
  final String phone;
  final bool accepted;
  final bool showErrors;
  final PaymentMethod? method;
  final NequiRequest? nequi;
  final bool authorized;

  /// Algo en curso: el botón queda deshabilitado (evita compras dobles).
  final bool busy;

  /// Se pagó y el servidor aún no confirma los derechos.
  final bool verifying;
  final PurchaseOutcome? outcome;
  final CheckoutNotice notice;
  final int noticeId;

  ProPlan? get plan => planId == null ? null : catalog?.byId(planId!);
  bool get usd => catalog?.gateway == PaymentGateway.stripe;
  bool get extending => mode == CheckoutMode.extendTrial;

  /// El código deja el cobro en cero: se activa sin medio.
  bool get freeToday => quote?.free ?? false;

  /// Lo que se cobra hoy (con el código si aplica).
  String? get priceToday => quote != null && quote!.planId == planId
      ? quote!.priceToday
      : plan?.price;

  /// Prueba con extensión: el flujo tiene 2 pasos (PAG-006).
  bool get canExtend =>
      subscription?.extension != null && !(subscription?.trialExtended ?? true);

  int get totalSteps => extending || canExtend ? 2 : 3;

  /// «Paso 1 de 3»: elegir cómo y el plan son el 1 (el pago único, el 2
  /// como en PAG-007), el medio el 2 y revisar el 3. Extender: 2 pasos.
  int get stepNumber => switch (step) {
    CheckoutStep.choose => 1,
    CheckoutStep.plan when extending => 2,
    CheckoutStep.plan => mode == CheckoutMode.oneTime ? 2 : 1,
    CheckoutStep.method || CheckoutStep.nequiWaiting => 2,
    CheckoutStep.review || CheckoutStep.result => 3,
  };

  Map<String, PaymentFieldError> get cardErrors => {
    'number': ?PaymentValidators.cardNumber(card.number),
    'holder': ?PaymentValidators.holder(card.holder),
    'expiry': ?PaymentValidators.expiry(card.expiry, today ?? DateTime.now()),
    'cvc': ?PaymentValidators.cvc(card.cvc),
  };

  PaymentFieldError? get phoneError => PaymentValidators.nequi(phone);

  CheckoutState copyWith({
    CheckoutStatus? status,
    CheckoutStep? step,
    CheckoutMode? mode,
    CheckoutMode? Function()? chosen,
    CheckoutStep? firstStep,
    PlanCatalog? catalog,
    Subscription? Function()? subscription,
    String? Function()? planId,
    bool? codeOpen,
    String? code,
    DiscountQuote? Function()? quote,
    bool? codeError,
    bool? applyingCode,
    PaymentContracts? Function()? contracts,
    CheckoutStatus? contractsStatus,
    PaymentMethodKind? methodKind,
    CardDetails? card,
    String? phone,
    bool? accepted,
    bool? showErrors,
    PaymentMethod? Function()? method,
    NequiRequest? Function()? nequi,
    bool? authorized,
    bool? busy,
    bool? verifying,
    PurchaseOutcome? Function()? outcome,
    CheckoutNotice? notice,
  }) => CheckoutState(
    status: status ?? this.status,
    step: step ?? this.step,
    mode: mode ?? this.mode,
    chosen: chosen != null ? chosen() : this.chosen,
    firstStep: firstStep ?? this.firstStep,
    catalog: catalog ?? this.catalog,
    subscription: subscription != null ? subscription() : this.subscription,
    planId: planId != null ? planId() : this.planId,
    codeOpen: codeOpen ?? this.codeOpen,
    code: code ?? this.code,
    quote: quote != null ? quote() : this.quote,
    codeError: codeError ?? this.codeError,
    applyingCode: applyingCode ?? this.applyingCode,
    contracts: contracts != null ? contracts() : this.contracts,
    contractsStatus: contractsStatus ?? this.contractsStatus,
    methodKind: methodKind ?? this.methodKind,
    card: card ?? this.card,
    phone: phone ?? this.phone,
    accepted: accepted ?? this.accepted,
    showErrors: showErrors ?? this.showErrors,
    method: method != null ? method() : this.method,
    nequi: nequi != null ? nequi() : this.nequi,
    authorized: authorized ?? this.authorized,
    busy: busy ?? this.busy,
    verifying: verifying ?? this.verifying,
    outcome: outcome != null ? outcome() : this.outcome,
    notice: notice ?? this.notice,
    today: today,
    noticeId: notice != null && notice != CheckoutNotice.none
        ? noticeId + 1
        : noticeId,
  );
}
