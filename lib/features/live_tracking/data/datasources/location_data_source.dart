/// Permiso de ubicación del sistema. La real usará un paquete de ubicación
/// en segundo plano (por decidir); por ahora es simulada.
abstract interface class LocationDataSource {
  Future<bool> hasBackgroundPermission();
  Future<void> openSettings();
}

/// Con [granted] en `false` falta el permiso; abrir los ajustes lo concede
/// si [grantOnSettings].
class FakeLocationDataSource implements LocationDataSource {
  FakeLocationDataSource({this.granted = true, this.grantOnSettings = true});

  bool granted;
  bool grantOnSettings;

  @override
  Future<bool> hasBackgroundPermission() async => granted;

  @override
  Future<void> openSettings() async {
    if (grantOnSettings) granted = true;
  }
}
