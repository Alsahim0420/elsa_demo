import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/social_provider.dart';

/// Proveedores (Penpot · B3): Google (primary), Apple (outline) y el
/// separador «o con tu correo», separación 8. Sin Apple es el estado
/// «Parcial».
class SocialButtons extends StatelessWidget {
  const SocialButtons({
    super.key,
    required this.providers,
    required this.onPressed,
    this.loadingProvider,
    this.enabled = true,
  });

  final List<SocialProvider> providers;
  final ValueChanged<SocialProvider> onPressed;
  final SocialProvider? loadingProvider;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in providers) ...[
          ElsaProviderButton(
            provider: switch (p) {
              SocialProvider.google => ElsaBrandMark.google,
              SocialProvider.apple => ElsaBrandMark.apple,
            },
            label: switch (p) {
              SocialProvider.google => s.continueWithGoogle,
              SocialProvider.apple => s.continueWithApple,
            },
            loading: loadingProvider == p,
            onPressed: enabled ? () => onPressed(p) : null,
          ),
          const SizedBox(height: ElsaSpace.space2),
        ],
        ElsaDivider(label: s.orWithEmail),
      ],
    );
  }
}
