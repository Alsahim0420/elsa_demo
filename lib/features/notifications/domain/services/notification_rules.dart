import '../../../profile/domain/entities/profile.dart';
import '../entities/app_notification.dart';
import '../entities/push_permission.dart';

/// Preferencias y horario de silencio. Puro: recibe `now` en hora local.
abstract final class NotificationRules {
  /// ¿La persona quiere avisos de esta categoría?
  static bool enabled(NotificationPrefs p, NotificationCategory c) =>
      switch (c) {
        NotificationCategory.social => p.social,
        NotificationCategory.clubs => p.clubs,
        NotificationCategory.events => p.events,
        NotificationCategory.challenges => p.challenges,
        NotificationCategory.training => p.trainingReminders,
        NotificationCategory.coach => p.coach,
        NotificationCategory.account => true,
      };

  static int _minutes(DateTime at) => at.hour * 60 + at.minute;

  /// ¿[at] cae dentro del horario de silencio? Incluye el inicio y no el
  /// final; si cruza la medianoche, 22:00 → 07:00 va de noche a mañana.
  static bool isQuiet(QuietHours q, DateTime at) {
    if (!q.enabled || q.start == q.end) return false;
    final m = _minutes(at);
    return q.start < q.end
        ? m >= q.start && m < q.end
        : m >= q.start || m < q.end;
  }

  /// La primera hora en que ya no hay silencio (o [at] si no lo hay).
  static DateTime nextAllowed(QuietHours q, DateTime at) {
    if (!isQuiet(q, at)) return at;
    var end = DateTime(at.year, at.month, at.day, q.end ~/ 60, q.end % 60);
    if (!end.isAfter(at)) end = end.add(const Duration(days: 1));
    return end;
  }

  /// ¿Mostrar el aviso dentro de la app al llegar [n]?
  static bool shouldAlert(
    AppNotification n,
    NotificationPrefs prefs,
    DateTime now,
  ) => enabled(prefs, n.category) && !isQuiet(prefs.quietHours, now);

  /// Recordatorios a programar: solo los de categorías activas y por venir;
  /// los que caen en silencio se corren al final del silencio.
  static List<Reminder> plan(
    List<Reminder> reminders,
    NotificationPrefs prefs,
    DateTime now,
  ) => [
    for (final r in reminders)
      if (enabled(prefs, r.category) && r.at.isAfter(now))
        r.movedTo(nextAllowed(prefs.quietHours, r.at)),
  ];
}
