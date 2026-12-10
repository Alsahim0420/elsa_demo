import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// «Términos del Servicio · Política de Privacidad» en `text.brand`.
///
/// Abrir los documentos queda pendiente: hacen falta las URL y un paquete
/// para abrirlas (url_launcher o webview).
class LegalLinks extends StatelessWidget {
  const LegalLinks({
    super.key,
    this.alignment = WrapAlignment.center,
    this.size = ElsaTextLinkSize.small,
  });

  final WrapAlignment alignment;
  final ElsaTextLinkSize size;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final sep = size == ElsaTextLinkSize.small ? t.label : t.bodySm;
    return Wrap(
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ElsaTextLink(label: s.termsOfService, size: size, onPressed: () {}),
        Text(' · ', style: sep.copyWith(color: context.elsaColors.textBrand)),
        ElsaTextLink(label: s.privacyPolicy, size: size, onPressed: () {}),
      ],
    );
  }
}

/// Línea de términos bajo «Entrar» (Penpot · B4).
class LoginLegalLine extends StatelessWidget {
  const LoginLegalLine({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        context.strings.loginLegalPrefix,
        textAlign: TextAlign.center,
        style: context.elsaText.label.copyWith(
          color: context.elsaColors.textSecondary,
        ),
      ),
      const SizedBox(height: ElsaSpace.space0_5),
      const LegalLinks(),
    ],
  );
}

/// Casilla «He leído y acepto» + enlaces legales (Penpot · B5).
class TermsCheckbox extends StatelessWidget {
  const TermsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) => ElsaCheckbox(
    value: value,
    onChanged: onChanged,
    label: context.strings.acceptTermsLabel,
    errorText: errorText,
    trailing: const LegalLinks(alignment: WrapAlignment.start),
  );
}

/// Pie «¿No tienes cuenta? Regístrate» / «¿Ya tienes cuenta? Inicia sesión».
class AuthFooterPrompt extends StatelessWidget {
  const AuthFooterPrompt({
    super.key,
    required this.prompt,
    required this.action,
    required this.onPressed,
  });

  final String prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: ElsaSpace.space1,
    children: [
      Text(
        prompt,
        style: context.elsaText.bodySm.copyWith(
          color: context.elsaColors.textSecondary,
        ),
      ),
      ElsaTextLink(label: action, onPressed: onPressed),
    ],
  );
}
