import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/usecases/update_preferences.dart';
import '../../../profile/domain/usecases/watch_profile.dart';

/// Las preferencias de notificación viven en el perfil (PER-014): aquí solo
/// se leen y se guardan por su dominio.
class WatchNotificationPrefs {
  const WatchNotificationPrefs(this._profile);
  final WatchProfile _profile;

  NotificationPrefs get current =>
      _profile.current?.preferences.notifications ?? const NotificationPrefs();

  Stream<NotificationPrefs> call() =>
      _profile().map((p) => p.preferences.notifications);
}

class SaveNotificationPrefs extends UseCase<void, NotificationPrefs> {
  const SaveNotificationPrefs(this._profile, this._update);
  final WatchProfile _profile;
  final UpdatePreferences _update;

  @override
  Future<Result<void>> call(NotificationPrefs params) async {
    final p = _profile.current?.preferences ?? const ProfilePreferences();
    return switch (await _update(p.copyWith(notifications: params))) {
      Ok() => const Ok(null),
      Err(:final failure) => Err(failure),
    };
  }
}
