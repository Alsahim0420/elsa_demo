import 'training_zones.dart';

/// Periodo de «Estadísticas históricas».
enum StatsPeriod { days7, days30, year, total }

/// Deporte de las estadísticas (chips Todos · Ciclismo · Running).
enum StatsSport { all, cycling, running }

enum ClubRole { member, admin }

class ProfileStats {
  const ProfileStats({
    this.distanceKm = 0,
    this.minutes = 0,
    this.elevationM = 0,
    this.activities = 0,
    this.events = 0,
    this.challenges = 0,
  });

  final double distanceKm;
  final int minutes;
  final int elevationM;
  final int activities;
  final int events;
  final int challenges;

  bool get isEmpty => activities == 0;
}

class RecentActivity {
  const RecentActivity({
    required this.name,
    required this.sport,
    required this.distanceKm,
    required this.minutes,
    required this.date,
  });

  final String name;
  final ProfileSport sport;
  final double distanceKm;
  final int minutes;
  final DateTime date;
}

class ClubMembership {
  const ClubMembership({required this.name, required this.role});
  final String name;
  final ClubRole role;
}

/// Lo que muestra Mi Perfil (PER-004/005) además del perfil.
class ProfileSummary {
  const ProfileSummary({
    this.streakDays = 0,
    this.following = 0,
    this.followers = 0,
    this.stats = const ProfileStats(),
    this.recent = const [],
    this.clubs = const [],
  });

  final int streakDays;
  final int following;
  final int followers;
  final ProfileStats stats;
  final List<RecentActivity> recent;
  final List<ClubMembership> clubs;
}
