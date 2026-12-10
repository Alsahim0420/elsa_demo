import '../models/home_account_model.dart';
import '../models/home_highlights_model.dart';
import '../models/social_post_model.dart';

/// API de Inicio. Lanza `HomeException`.
abstract interface class HomeRemoteDataSource {
  Future<HomeAccountModel> fetchAccount();

  Future<HomeHighlightsModel> fetchHighlights();

  Future<List<SocialPostModel>> fetchSocialFeed();
}
