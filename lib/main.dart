import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection_container.dart';

/// Ambiente: `flutter run --dart-define-from-file=.env.qa` (ver
/// `.env.example`). Sin archivo arranca con el acceso simulado.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment()..validate();
  await initDependencies(config: config);
  runApp(const ElsaApp());
}
