import '../models/home_account_model.dart';
import '../models/home_highlights_model.dart';

/// API de Inicio. Lanza `HomeException`.
abstract interface class HomeRemoteDataSource {
  Future<HomeAccountModel> fetchAccount();

  Future<HomeHighlightsModel> fetchHighlights();
}
