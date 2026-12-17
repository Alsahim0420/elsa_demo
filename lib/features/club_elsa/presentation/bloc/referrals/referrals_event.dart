part of 'referrals_bloc.dart';

sealed class ReferralsEvent {
  const ReferralsEvent();
}

final class ReferralsStarted extends ReferralsEvent {
  const ReferralsStarted();
}

/// «Compartir enlace».
final class ReferralShareRequested extends ReferralsEvent {
  const ReferralShareRequested(this.text);
  final String text;
}
