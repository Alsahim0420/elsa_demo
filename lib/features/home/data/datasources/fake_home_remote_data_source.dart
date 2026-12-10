import '../../domain/entities/home_header.dart';
import '../models/home_account_model.dart';
import '../models/home_highlights_model.dart';
import '../models/social_post_model.dart';
import 'home_exception.dart';
import 'home_remote_data_source.dart';

/// Servidor simulado de Inicio, con los datos de Penpot (INI-002):
///
/// - Premium en prueba con 5 días ([premiumPeriod], [premiumDaysLeft]) y 3
///   notificaciones sin leer ([unreadNotifications]; más de 9 → «9+»).
/// - Próximo evento «Gran Fondo Medellín» en 12 días ([eventInDays];
///   `null` sin evento). Con [eventInRaceWindow] la carrera ya está en la
///   ventana del plan de carrera.
/// - «Tu coach dice»: [coachMessage].
/// - Feed social con [socialPosts] publicaciones (0 → «Aún no hay
///   actividad»).
/// - [failAccount], [failHighlights] y [failSocialFeed] hacen fallar cada
///   parte, para ver los errores por sección.
class FakeHomeRemoteDataSource implements HomeRemoteDataSource {
  FakeHomeRemoteDataSource({
    this.latency = const Duration(milliseconds: 600),
    this.premiumPeriod = PremiumPeriod.trial,
    this.premiumDaysLeft = 5,
    this.unreadNotifications = 3,
    this.eventInDays = 12,
    this.eventInRaceWindow = false,
    this.coachMessage = '¡Vamos con todo! Vas al día con tu plan…',
    this.socialPosts = 4,
    this.failAccount = false,
    this.failHighlights = false,
    this.failSocialFeed = false,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration latency;
  PremiumPeriod premiumPeriod;
  int premiumDaysLeft;
  int unreadNotifications;
  int? eventInDays;
  bool eventInRaceWindow;
  String coachMessage;
  int socialPosts;
  bool failAccount;
  bool failHighlights;
  bool failSocialFeed;
  final DateTime Function() _now;

  static const _authors = [
    'Laura Gómez',
    'Andrés Ríos',
    'Club ELSA',
    'Sara M.',
  ];

  Future<void> _load(bool fail) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (fail) throw const HomeException(HomeException.network);
  }

  @override
  Future<HomeAccountModel> fetchAccount() async {
    await _load(failAccount);
    return HomeAccountModel(
      premiumPeriod: premiumPeriod,
      premiumDaysLeft: premiumDaysLeft,
      unreadNotifications: unreadNotifications,
    );
  }

  @override
  Future<HomeHighlightsModel> fetchHighlights() async {
    await _load(failHighlights);
    final days = eventInDays;
    final now = _now();
    return HomeHighlightsModel(
      coachMessage: coachMessage,
      event: days == null
          ? null
          : CommunityEventModel(
              id: 'e-gran-fondo-medellin',
              name: 'Gran Fondo Medellín',
              date: DateTime(now.year, now.month, now.day + days),
              inRaceWindow: eventInRaceWindow,
            ),
    );
  }

  @override
  Future<List<SocialPostModel>> fetchSocialFeed() async {
    await _load(failSocialFeed);
    return [
      for (var i = 0; i < socialPosts; i++)
        SocialPostModel(id: 'p-$i', author: _authors[i % _authors.length]),
    ];
  }
}
