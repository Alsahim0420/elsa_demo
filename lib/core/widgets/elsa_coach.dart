import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_avatar.dart';
import 'elsa_button.dart';
import 'elsa_card.dart';
import 'elsa_icons.dart';
import 'elsa_notice.dart';
import 'elsa_pressable.dart';
import 'elsa_text_link.dart';

/// Fila de un agente de «Tu equipo» (COA-003): avatar con la inicial,
/// nombre `title.md`, especialidad `body.sm` secundaria y CaretRight.
class ElsaAgentRow extends StatelessWidget {
  const ElsaAgentRow({
    super.key,
    required this.name,
    required this.role,
    required this.onTap,
  });

  final String name;
  final String role;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaPressable(
      onTap: onTap,
      semanticLabel: '$name, $role',
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space3),
        child: Row(
          children: [
            ElsaAvatar(name: name),
            const SizedBox(width: ElsaSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: t.titleMd),
                  Text(role, style: t.bodySm.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
            Icon(
              ElsaIcons.caretRight,
              size: ElsaSize.iconMd,
              color: c.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Opción de [ElsaChatOptionCard].
class ElsaChatOption {
  const ElsaChatOption({required this.title, required this.body});
  final String title;
  final String body;
}

/// Tarjeta de elección dentro del chat («Elige tu estilo de coaching»,
/// COA-005): título, subtítulo, opciones (`Opción` seleccionable) y el
/// botón de confirmar, deshabilitado hasta elegir.
class ElsaChatOptionCard extends StatelessWidget {
  const ElsaChatOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.confirmLabel,
    required this.onConfirm,
    this.loading = false,
  });

  final String title;
  final String subtitle;
  final List<ElsaChatOption> options;

  /// Índice elegido o `null`.
  final int? selected;
  final ValueChanged<int>? onSelected;
  final String confirmLabel;

  /// `null` deshabilita el botón.
  final VoidCallback? onConfirm;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: t.titleMd),
          const SizedBox(height: ElsaSpace.space2),
          Text(subtitle, style: t.bodySm.copyWith(color: c.textSecondary)),
          const SizedBox(height: ElsaSpace.space3),
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(height: ElsaSpace.space2),
            ElsaSelectableCard(
              title: options[i].title,
              body: options[i].body,
              selected: selected == i,
              onTap: onSelected == null ? null : () => onSelected!(i),
            ),
          ],
          const SizedBox(height: ElsaSpace.space4),
          ElsaButton(
            label: confirmLabel,
            expand: true,
            loading: loading,
            onPressed: onConfirm,
          ),
        ],
      ),
    );
  }
}

/// Fila de datos («Carga planificada» · «TSS 68»).
class ElsaDataRow {
  const ElsaDataRow(this.label, this.value);
  final String label;
  final String value;
}

/// Filas alternas: etiqueta secundaria a la izquierda y valor `text.brand`
/// a la derecha; la segunda de cada par con fondo `bg.surface-raised`.
class _DataRows extends StatelessWidget {
  const _DataRows(this.rows);

  final List<ElsaDataRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: ElsaSpace.space3,
              vertical: ElsaSpace.space2_5,
            ),
            decoration: BoxDecoration(
              color: i.isOdd ? c.bgSurfaceRaised : null,
              borderRadius: ElsaRadius.xsAll,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].label,
                    style: t.bodySm.copyWith(color: c.textSecondary),
                  ),
                ),
                Text(
                  rows[i].value,
                  style: t.bodySm.copyWith(color: c.textBrand),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Tarjeta de datos dentro del chat: resumen de sesión o métricas
/// (propuesta: parte de las filas de COA-006).
class ElsaChatDataCard extends StatelessWidget {
  const ElsaChatDataCard({super.key, required this.title, required this.rows});

  final String title;
  final List<ElsaDataRow> rows;

  @override
  Widget build(BuildContext context) => ElsaCard(
    padding: const EdgeInsets.all(ElsaSpace.space4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.elsaText.titleMd),
        const SizedBox(height: ElsaSpace.space3),
        _DataRows(rows),
      ],
    ),
  );
}

/// Estados de [ElsaProposalCard] (COA-006).
enum ElsaProposalState { pending, applying, applied, rejected, failed }

/// `Tarjeta de propuesta` (COA-006): título, filas de carga, explicación y
/// «Confirmar» / «Cancelar». Aplicada: «Cambio ya aplicado». Con error:
/// aviso rojo sobre los botones. Rechazada (propuesto): una línea gris.
class ElsaProposalCard extends StatelessWidget {
  const ElsaProposalCard({
    super.key,
    required this.title,
    required this.rows,
    required this.explanation,
    required this.state,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.appliedLabel,
    required this.rejectedLabel,
    required this.errorText,
    this.onConfirm,
    this.onCancel,
  });

  final String title;
  final List<ElsaDataRow> rows;
  final String explanation;
  final ElsaProposalState state;
  final String confirmLabel;
  final String cancelLabel;
  final String appliedLabel;
  final String rejectedLabel;
  final String errorText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final applying = state == ElsaProposalState.applying;
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: t.titleMd),
          const SizedBox(height: ElsaSpace.space3),
          _DataRows(rows),
          const SizedBox(height: ElsaSpace.space3),
          Text(explanation, style: t.bodySm.copyWith(color: c.textSecondary)),
          const SizedBox(height: ElsaSpace.space4),
          ...switch (state) {
            ElsaProposalState.applied => [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ElsaSpace.space3,
                    vertical: ElsaSpace.space2,
                  ),
                  decoration: BoxDecoration(
                    color: c.statusSuccessBg,
                    borderRadius: ElsaRadius.mdAll,
                  ),
                  child: Text(
                    appliedLabel,
                    style: t.bodySm.copyWith(color: c.textBrand),
                  ),
                ),
              ),
            ],
            ElsaProposalState.rejected => [Text(rejectedLabel, style: t.label)],
            _ => [
              if (state == ElsaProposalState.failed) ...[
                ElsaNotice(message: errorText, kind: ElsaNoticeKind.danger),
                const SizedBox(height: ElsaSpace.space3),
              ],
              ElsaButton(
                label: confirmLabel,
                expand: true,
                loading: applying,
                onPressed: applying ? null : onConfirm,
              ),
              const SizedBox(height: ElsaSpace.space2),
              Center(
                child: ElsaButton(
                  label: cancelLabel,
                  variant: ElsaButtonVariant.text,
                  onPressed: applying ? null : onCancel,
                ),
              ),
            ],
          },
        ],
      ),
    );
  }
}

/// `Cupo agotado` (COA-007): icono, «Usaste tu mensaje de hoy», cuándo
/// vuelve y, en Free, el enlace «Quiero ser Premium».
class ElsaQuotaCard extends StatelessWidget {
  const ElsaQuotaCard({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Semantics(
      liveRegion: true,
      child: ElsaCard(
        padding: const EdgeInsets.all(ElsaSpace.space4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: ElsaSize.iconXl,
              height: ElsaSize.iconXl,
              decoration: BoxDecoration(
                borderRadius: ElsaRadius.mdAll,
                border: Border.all(color: c.borderDefault),
              ),
              child: Icon(
                ElsaIcons.chatCircleDots,
                size: ElsaSize.iconMd,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(width: ElsaSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMd),
                  const SizedBox(height: ElsaSpace.space2),
                  Text(body, style: t.bodySm),
                  if (actionLabel != null) ...[
                    const SizedBox(height: ElsaSpace.space4),
                    ElsaTextLink(
                      label: actionLabel!,
                      size: ElsaTextLinkSize.small,
                      onPressed: onAction,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
