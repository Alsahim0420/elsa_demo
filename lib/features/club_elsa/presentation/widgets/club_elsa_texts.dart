import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_elsa.dart';
import '../../domain/entities/club_elsa_failure.dart';
import '../../domain/entities/club_store.dart';
import '../../domain/validators/club_elsa_validators.dart';

/// Textos e iconos de los enums del Club ELSA.
extension ClubElsaTexts on AppStrings {
  String movementKind(MovementKind k) => switch (k) {
    MovementKind.earned => clubElsaFilterEarned,
    MovementKind.redeemed => clubElsaFilterRedeemed,
    MovementKind.returned => clubElsaKindReturned,
    MovementKind.adjusted => clubElsaKindAdjusted,
    MovementKind.expired => clubElsaKindExpired,
  };

  String movementFilter(MovementFilter f) => switch (f) {
    MovementFilter.all => clubElsaFilterAll,
    MovementFilter.earned => clubElsaFilterEarned,
    MovementFilter.redeemed => clubElsaFilterRedeemed,
  };

  String productCategory(ProductCategory? c) => switch (c) {
    null => storeAll,
    ProductCategory.rides => storeRides,
    ProductCategory.runs => storeRuns,
    ProductCategory.experiences => storeExperiences,
    ProductCategory.jersey => storeJersey,
    ProductCategory.allies => storeAllies,
  };

  String orderStatus(OrderStatus s) => switch (s) {
    OrderStatus.awaitingPayment => orderAwaitingPayment,
    OrderStatus.paymentPending => orderPaymentPending,
    OrderStatus.paymentRejected => orderPaymentRejected,
    OrderStatus.paid => orderPaid,
    OrderStatus.shipped => orderShipped,
    OrderStatus.delivered => orderDelivered,
    OrderStatus.returnRequested => orderReturnRequested,
    OrderStatus.returned => orderReturned,
    OrderStatus.cancelled => orderCancelled,
  };

  String returnReason(ReturnReason r) => switch (r) {
    ReturnReason.sizeDoesNotFit => returnSizeDoesNotFit,
    ReturnReason.defective => returnDefective,
    ReturnReason.other => returnOther,
  };

  String referralPlan(ReferralPlan p) => switch (p) {
    ReferralPlan.monthly => clubElsaPlanMonthly,
    ReferralPlan.quarterly => clubElsaPlanQuarterly,
    ReferralPlan.semiannual => clubElsaPlanSemiannual,
    ReferralPlan.annual => clubElsaPlanAnnual,
  };

  String benefit(LevelBenefit b) => switch (b.kind) {
    BenefitKind.coachChats => clubElsaBenefitCoachChats(b.value),
    BenefitKind.freeRide => clubElsaBenefitFreeRide,
    BenefitKind.levelDiscount => clubElsaBenefitDiscount(b.value),
    BenefitKind.redeem => clubElsaBenefitRedeem,
    BenefitKind.raceBonus => clubElsaBenefitRaceBonus(b.value),
    BenefitKind.weeklyReport => clubElsaBenefitWeeklyReport,
  };

  String missedProgress(MissedChallenge c) {
    final done = c.done.round();
    final target = c.target.round();
    return switch (c.unit) {
      MissedUnit.km => clubElsaMissedKm(done, target),
      MissedUnit.activities => clubElsaMissedActivities(done, target),
      MissedUnit.percent => clubElsaMissedPercent(done, target),
    };
  }

  String? redeemBlock(RedeemBlock? b) => switch (b) {
    null => null,
    RedeemBlock.level => cartBlockLevel,
    RedeemBlock.minimum => cartBlockMinimum,
    RedeemBlock.storeDisabled => cartBlockStore,
  };

  String? fieldError(ClubFieldError? e) => switch (e) {
    null => null,
    ClubFieldError.sizeRequired => storeSizeRequired,
    ClubFieldError.reasonRequired => returnReasonRequired,
    ClubFieldError.detailRequired => returnDetailRequired,
    ClubFieldError.detailTooLong => returnDetailTooLong,
  };

  /// Mensaje corto de un error del Club (avisos y toasts).
  String clubFailure(ClubElsaFailureType? t) => switch (t) {
    ClubElsaFailureType.offline => clubElsaOfflineMessage,
    ClubElsaFailureType.notEligible => clubElsaNotEligible,
    ClubElsaFailureType.insufficientPoints => clubElsaInsufficient,
    ClubElsaFailureType.storeDisabled => clubElsaStoreDisabled,
    ClubElsaFailureType.outOfStock => clubElsaOutOfStock,
    ClubElsaFailureType.quotaExhausted => clubElsaQuotaExhausted,
    ClubElsaFailureType.alreadyClaimed => clubElsaAlreadyClaimed,
    ClubElsaFailureType.returnWindowClosed => clubElsaReturnClosed,
    ClubElsaFailureType.priceChanged => cartPriceChanged,
    ClubElsaFailureType.gatewayFailed => clubElsaGatewayFailed,
    ClubElsaFailureType.notFound => orderNotFound,
    ClubElsaFailureType.loadFailed => clubElsaLoadFailed,
    _ => clubElsaSaveFailed,
  };
}

IconData benefitIcon(BenefitKind k) => switch (k) {
  BenefitKind.coachChats => ElsaIcons.chatCircleDots,
  BenefitKind.freeRide => ElsaIcons.bicycle,
  BenefitKind.levelDiscount => ElsaIcons.tag,
  BenefitKind.redeem => ElsaIcons.storefront,
  BenefitKind.raceBonus => ElsaIcons.ticket,
  BenefitKind.weeklyReport => ElsaIcons.chartLineUp,
};

IconData productIcon(ProductCategory c) => switch (c) {
  ProductCategory.rides => ElsaIcons.bicycle,
  ProductCategory.runs => ElsaIcons.personSimpleRun,
  ProductCategory.experiences => ElsaIcons.star,
  ProductCategory.jersey => ElsaIcons.tag,
  ProductCategory.allies => ElsaIcons.handHeart,
};

ElsaStatus orderStatusKind(OrderStatus s) => switch (s) {
  OrderStatus.paymentRejected || OrderStatus.cancelled => ElsaStatus.danger,
  OrderStatus.awaitingPayment ||
  OrderStatus.paymentPending ||
  OrderStatus.returnRequested => ElsaStatus.warning,
  OrderStatus.returned => ElsaStatus.info,
  _ => ElsaStatus.success,
};
