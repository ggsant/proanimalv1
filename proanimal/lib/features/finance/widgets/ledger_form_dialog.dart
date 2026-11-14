import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../../donations/widgets/money_input_formatter.dart';
import '../models/finance_limits.dart';
import '../models/ledger_type.dart';
import '../state/ledger_form_controller.dart';

/// Janela do formulário de lançamento (novo ou edição). Fecha com `true` quando
/// o lançamento é salvo.
class LedgerFormDialog extends StatefulWidget {
  const LedgerFormDialog({super.key, required this.controller});

  final LedgerFormController controller;

  @override
  State<LedgerFormDialog> createState() => _LedgerFormDialogState();
}

class _LedgerFormDialogState extends State<LedgerFormDialog> {
  final Map<LedgerField, FocusNode> _focus = {
    for (final f in LedgerField.values) f: FocusNode(),
  };
  late final TextEditingController _amount = TextEditingController(
    text: formatCentsField(widget.controller.amountCents),
  );

  @override
  void dispose() {
    for (final node in _focus.values) {
      node.dispose();
    }
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final invalid = await widget.controller.submit();
    if (invalid != null) {
      _focus[invalid]!.requestFocus();
    } else if (widget.controller.isSaved && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _pickDate(LedgerFormController c) async {
    final now = c.clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: c.date,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Data do lançamento',
    );
    if (picked != null) c.setDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Dialog(
      backgroundColor: pa.colors.surface,
      insetPadding: const EdgeInsets.all(PaSpace.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PaRadii.xl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: PaSizes.dialogMaxWidth),
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.all(PaSpace.xl),
            child: _buildForm(context, widget.controller),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, LedgerFormController c) {
    final pa = context.pa;
    final saving = c.isSaving;
    const gap = SizedBox(height: PaSpace.lg);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            c.isEditing ? 'Editar lançamento' : 'Novo lançamento',
            style: pa.text.headline.copyWith(fontSize: 22),
          ),
        ),
        const SizedBox(height: PaSpace.sm),
        Text(
          c.isLocked
              ? 'Esta receita veio de uma doação confirmada: valor, data e '
                    'descrição seguem a doação. Você pode mudar a categoria, '
                    'o comprovante e se aparece na prestação de contas.'
              : 'Registre uma receita ou despesa do grupo.',
          style: pa.text.body,
        ),
        gap,
        if (!c.isLocked) ...[
          PaChoiceField<LedgerType>(
            label: 'Tipo',
            allowClear: false,
            options: [
              for (final t in LedgerType.values)
                PaChoiceOption(value: t, label: t.label),
            ],
            value: c.type,
            onChanged: (t) {
              if (t != null && !saving) c.setType(t);
            },
          ),
          gap,
        ],
        for (final field in c.fields) ...[
          switch (field) {
            LedgerField.description => PaTextField(
              label: 'Descrição',
              isRequired: true,
              hint: 'Ex.: Ração do mês',
              initialValue: c.description,
              focusNode: _focus[field],
              enabled: !saving,
              maxLength: FinanceLimits.descriptionMax + 20,
              errorText: c.errorFor(field),
              onChanged: c.setDescription,
            ),
            LedgerField.amount => PaTextField(
              label: 'Valor (R\$)',
              isRequired: true,
              hint: '0,00',
              controller: _amount,
              inputFormatters: const [MoneyInputFormatter()],
              focusNode: _focus[field],
              enabled: !saving,
              keyboardType: TextInputType.number,
              errorText: c.errorFor(field),
              onChanged: (text) => c.setAmountCents(parseCents(text)),
            ),
            LedgerField.date => _DateField(
              date: c.date,
              error: c.errorFor(field),
              onPressed: saving ? null : () => _pickDate(c),
            ),
            LedgerField.receipt => PaFileField(
              label: 'Comprovante (PDF ou imagem)',
              isRequired: true,
              fileName: c.receiptName,
              focusNode: _focus[field],
              isProcessing: c.isPickingReceipt,
              helper: c.type == LedgerType.expense
                  ? LedgerTexts.receiptPublicNotice
                  : 'O comprovante de receita nunca aparece na página pública.',
              errorText: c.errorFor(field),
              onPick: saving ? null : c.pickReceipt,
            ),
          },
          gap,
        ],
        _CategoryChips(
          selected: c.category,
          enabled: !saving,
          onSelected: c.setCategory,
        ),
        gap,
        PaCheckboxField(
          label: 'Mostrar na prestação de contas pública',
          value: c.isPublic,
          onChanged: saving ? null : c.setPublic,
        ),
        if (c.submitError != null) ...[
          gap,
          PaBanner(tone: PaTone.error, message: c.submitError!),
        ],
        const SizedBox(height: PaSpace.xl),
        PaButton(
          label: 'Salvar lançamento',
          expanded: true,
          isLoading: saving,
          loadingLabel: 'Salvando…',
          onPressed: _submit,
        ),
        const SizedBox(height: PaSpace.sm),
        PaButton(
          label: 'Cancelar',
          variant: PaButtonVariant.secondary,
          expanded: true,
          onPressed: saving ? null : () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final LedgerCategory selected;
  final bool enabled;
  final ValueChanged<LedgerCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Categoria', style: pa.text.labelSmall.copyWith(fontSize: 14)),
        const SizedBox(height: PaSpace.sm),
        Wrap(
          spacing: PaSpace.sm,
          runSpacing: PaSpace.sm,
          children: [
            for (final category in LedgerCategory.values)
              PaChoiceChip(
                label: category.label,
                selected: selected == category,
                onPressed: enabled ? () => onSelected(category) : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.error,
    required this.onPressed,
  });

  final DateTime date;
  final String? error;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Data', style: pa.text.labelSmall.copyWith(fontSize: 14)),
        const SizedBox(height: PaSpace.sm - 2),
        Align(
          alignment: Alignment.centerLeft,
          child: PaButton(
            label: formatFullDate(date),
            icon: Icons.calendar_today_outlined,
            variant: PaButtonVariant.secondary,
            onPressed: onPressed,
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: PaSpace.xs),
          Text(error!, style: pa.text.bodySmall),
        ],
      ],
    );
  }
}
