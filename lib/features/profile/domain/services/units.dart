/// Conversiones puras de unidades. Todo se guarda en métrico; solo las
/// distancias pueden mostrarse en millas (Preferencias).
abstract final class Units {
  static const kmPerMile = 1.609344;

  static double kmToMiles(double km) => km / kmPerMile;
  static double milesToKm(double miles) => miles * kmPerMile;

  /// Metros de desnivel → pies (por si algún día se muestran en millas).
  static const feetPerMeter = 3.28084;
  static double metersToFeet(double m) => m * feetPerMeter;

  /// Acepta coma o punto decimal («68,5»).
  static double? parseDecimal(String text) {
    final t = text.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }
}
