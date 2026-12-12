import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Texto con formato mínimo para las respuestas del coach (propuesto: sin
/// paquetes de markdown). Entiende `**negrita**`, viñetas con «- » o «• » al
/// inicio de línea y saltos de línea. Lo demás se ve tal cual.
class ElsaRichText extends StatelessWidget {
  const ElsaRichText(this.text, {super.key, this.style});

  final String text;

  /// Por defecto `body.sm`.
  final TextStyle? style;

  static final _bullet = RegExp(r'^\s*[-•]\s+');

  /// Trozos de [line] con la negrita aplicada.
  static List<TextSpan> spans(String line, TextStyle base) {
    final parts = line.split('**');
    // Con un «**» sin cerrar no hay negrita: se ve el texto tal cual.
    if (parts.length.isEven) return [TextSpan(text: line, style: base)];
    return [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          TextSpan(
            text: parts[i],
            style: i.isOdd
                ? base.copyWith(fontWeight: ElsaFontWeight.bold)
                : base,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final base = style ?? context.elsaText.bodySm;
    final lines = text.split('\n');
    if (lines.length == 1 && !_bullet.hasMatch(text)) {
      return Text.rich(TextSpan(children: spans(text, base)));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in lines)
          if (_bullet.hasMatch(line))
            Padding(
              padding: const EdgeInsets.only(top: ElsaSpace.space1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•', style: base),
                  const SizedBox(width: ElsaSpace.space2),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: spans(line.replaceFirst(_bullet, ''), base),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Text.rich(TextSpan(children: spans(line, base))),
      ],
    );
  }
}
