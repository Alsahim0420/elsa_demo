part of 'oauth_return_bloc.dart';

sealed class OAuthReturnEvent {
  const OAuthReturnEvent();
}

/// Llegó la vuelta de la autorización: si salió bien, sincroniza.
final class OAuthReturnStarted extends OAuthReturnEvent {
  const OAuthReturnStarted();
}

/// «Reintentar» tras el error.
final class OAuthReturnRetried extends OAuthReturnEvent {
  const OAuthReturnRetried();
}
