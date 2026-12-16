import '../models/home_highlights_model.dart';

/// API de Inicio. Lanza `HomeException`.
abstract interface class HomeRemoteDataSource {
  Future<HomeHighlightsModel> fetchHighlights();
}
