import '../entities/app_notification.dart';

/// Encabezados de la bandeja (propuesto: Penpot no agrupa).
enum NotificationDay { today, yesterday, thisWeek, earlier }

class NotificationGroup {
  const NotificationGroup(this.day, this.items);
  final NotificationDay day;
  final List<AppNotification> items;
}

/// Cuánto hace («hace 5 min», NOT-005).
enum AgeUnit { now, minutes, hours, days, date }

class NotificationAge {
  const NotificationAge(this.unit, [this.value = 0]);
  final AgeUnit unit;
  final int value;

  @override
  bool operator ==(Object other) =>
      other is NotificationAge && other.unit == unit && other.value == value;

  @override
  int get hashCode => Object.hash(unit, value);

  @override
  String toString() => 'NotificationAge($unit, $value)';
}

/// Agrupar por día y decir cuánto hace. Puro: recibe `now` en hora local.
abstract final class NotificationGrouping {
  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static NotificationDay dayOf(DateTime at, DateTime now) {
    final days = _day(now).difference(_day(at.toLocal())).inDays;
    if (days <= 0) return NotificationDay.today;
    if (days == 1) return NotificationDay.yesterday;
    if (days < 7) return NotificationDay.thisWeek;
    return NotificationDay.earlier;
  }

  /// Respeta el orden de la lista (más nuevas primero).
  static List<NotificationGroup> group(
    List<AppNotification> items,
    DateTime now,
  ) {
    final groups = <NotificationGroup>[];
    for (final n in items) {
      final day = dayOf(n.createdAt, now);
      if (groups.isEmpty || groups.last.day != day) {
        groups.add(NotificationGroup(day, []));
      }
      groups.last.items.add(n);
    }
    return groups;
  }

  static NotificationAge age(DateTime at, DateTime now) {
    final d = now.difference(at);
    if (d.inMinutes < 1) return const NotificationAge(AgeUnit.now);
    if (d.inHours < 1) return NotificationAge(AgeUnit.minutes, d.inMinutes);
    if (d.inDays < 1) return NotificationAge(AgeUnit.hours, d.inHours);
    if (d.inDays < 7) return NotificationAge(AgeUnit.days, d.inDays);
    return const NotificationAge(AgeUnit.date);
  }
}
