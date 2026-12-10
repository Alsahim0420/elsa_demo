import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';

/// `Componentes / Campo / TextField` y `TextField · contraseña`.
///
/// Label opcional `label.caps` con 4 px de margen lateral, 8 sobre la caja.
/// Caja 48, padding 10 × 12, borde `border.input`, radio 10, fondo
/// transparente. Texto 14/400; placeholder `text.secondary`. Foco con borde
/// `color.focus`; error con borde y texto `status.danger.fg`.
///
/// Todo campo tiene label accesible aunque no sea visible: si no hay [label],
/// pasa [semanticLabel].
class ElsaTextField extends StatefulWidget {
  const ElsaTextField({
    super.key,
    this.label,
    this.semanticLabel,
    this.placeholder,
    this.controller,
    this.focusNode,
    this.errorText,
    this.enabled = true,
    this.obscureText = false,
    this.leadingIcon,
    this.trailing,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.minLines,
    this.inputFormatters,
  });

  /// Campo de contraseña: oculta el texto y añade el ojo para mostrarlo.
  const ElsaTextField.password({
    super.key,
    this.label = 'Contraseña',
    this.semanticLabel,
    this.placeholder = 'Tu contraseña',
    this.controller,
    this.focusNode,
    this.errorText,
    this.enabled = true,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  }) : obscureText = true,
       leadingIcon = null,
       trailing = null,
       keyboardType = TextInputType.visiblePassword,
       autofillHints = const [AutofillHints.password],
       maxLines = 1,
       minLines = null,
       inputFormatters = null;

  /// Campo de búsqueda: lupa a la izquierda, sin label visible.
  const ElsaTextField.search({
    super.key,
    this.semanticLabel = 'Buscar',
    this.placeholder = 'Buscar',
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
  }) : label = null,
       errorText = null,
       obscureText = false,
       leadingIcon = ElsaIcons.magnifyingGlass,
       trailing = null,
       keyboardType = TextInputType.text,
       textInputAction = TextInputAction.search,
       autofillHints = null,
       maxLines = 1,
       minLines = null,
       inputFormatters = null;

  /// Se muestra en `label.caps` (mayúsculas).
  final String? label;
  final String? semanticLabel;
  final String? placeholder;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Mensaje de error: qué pasó y qué hacer, sin culpar.
  final String? errorText;
  final bool enabled;
  final bool obscureText;
  final IconData? leadingIcon;

  /// Widget al final de la caja (p. ej. botón de enviar en el chat).
  final Widget? trailing;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? maxLines;
  final int? minLines;

  /// Filtros de entrada (p. ej. solo dígitos en códigos).
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<ElsaTextField> createState() => _ElsaTextFieldState();
}

class _ElsaTextFieldState extends State<ElsaTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final hasError = widget.errorText != null;

    Widget? suffix = widget.trailing;
    if (widget.obscureText) {
      suffix = IconButton(
        onPressed: () => setState(() => _obscured = !_obscured),
        tooltip: _obscured ? 'Mostrar contraseña' : 'Ocultar contraseña',
        icon: Icon(
          _obscured ? ElsaIcons.eye : ElsaIcons.eyeSlash,
          size: ElsaSize.iconLg,
          color: c.textPrimary,
        ),
      );
    }

    final field = TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      obscureText: _obscured,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      inputFormatters: widget.inputFormatters,
      style: t.bodySm,
      cursorColor: c.focus,
      decoration: InputDecoration(
        hintText: widget.placeholder,
        errorText: widget.errorText,
        errorMaxLines: 3,
        constraints: const BoxConstraints(minHeight: ElsaSize.controlLg),
        prefixIcon: widget.leadingIcon == null
            ? null
            : Icon(
                widget.leadingIcon,
                size: ElsaSize.iconSm,
                color: c.textSecondary,
              ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 24,
        ),
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints(
          minWidth: ElsaSize.touch,
          minHeight: ElsaSize.iconLg,
        ),
      ),
    );

    // Deshabilitado: opacidad 0,6 en todo el componente (label incluido).
    return Semantics(
      label: widget.label ?? widget.semanticLabel,
      textField: true,
      child: Opacity(
        opacity: widget.enabled ? 1 : ElsaOpacity.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null) ...[
              ExcludeSemantics(
                child: ElsaFieldLabel(widget.label!, error: hasError),
              ),
              const SizedBox(height: ElsaSpace.space2),
            ],
            field,
          ],
        ),
      ),
    );
  }
}

/// Label de campo: `label.caps` (mayúsculas) con 4 px de margen lateral;
/// `status.danger.fg` con [error]. Va 8 sobre el control (p. ej. «SEXO» o
/// «NIVEL DEPORTIVO» sobre un grupo de opciones).
class ElsaFieldLabel extends StatelessWidget {
  const ElsaFieldLabel(this.text, {super.key, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space1),
      child: Text(
        text.toUpperCase(),
        style: context.elsaText.labelCaps.copyWith(
          color: error ? c.statusDangerFg : c.textPrimary,
        ),
      ),
    );
  }
}
