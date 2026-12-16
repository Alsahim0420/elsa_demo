import 'dart:async';

import '../../../goals/domain/entities/session.dart';
import '../../../goals/domain/usecases/watch_session_changes.dart';
import '../../../integrations/domain/usecases/watch_new_activities.dart';

/// Cada actividad nueva: sincronizada desde un dispositivo o una sesión
/// marcada como hecha. La primera abre «Activar notificaciones» (NOT-001).
class WatchActivityDone {
  const WatchActivityDone(this._activities, this._sessions);
  final WatchNewActivities _activities;
  final WatchSessionChanges _sessions;

  Stream<void> call() {
    late final StreamController<void> out;
    final subs = <StreamSubscription<Object?>>[];
    out = StreamController<void>.broadcast(
      onListen: () {
        subs
          ..add(_activities().listen((_) => out.add(null)))
          ..add(
            _sessions().listen((s) {
              if (s.status == SessionStatus.done) out.add(null);
            }),
          );
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
        subs.clear();
      },
    );
    return out.stream;
  }
}
