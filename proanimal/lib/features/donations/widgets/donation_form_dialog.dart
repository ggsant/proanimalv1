import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/formatters.dart';
import '../../adoptions/widgets/adoption_input_formatters.dart';
import '../models/donation_limits.dart';
import '../models/donation_status.dart';
import '../models/donation_type.dart';
import '../state/donation_form_controller.dart';
import 'money_input_formatter.dart';

/// Janela com o formulário de doação: aviso público de Pix, aviso público de
/// materiais ou registro manual da equipe. Fecha com `true` quando a doação é
/// enviada.
class DonationFormDialog extends StatefulWidget {
  const DonationFormDialog({
    super.key,
    required this.controller,
    required this.title,
    required this.description,
    required this.submitLabel,
  });

  final DonationFormController controller;
  final String title;
  final String description;
  final String submitLabel;

  @override
  State<DonationFormDialog> createState() => _DonationFormDialogState();
}

class _DonationFormDialogState extends State<DonationFormDialog> {
  final Map<DonationField, FocusNode> _focus = {
    for (final f in DonationField.values) f: FocusNode(),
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
    } else if (widget.controller.isSent && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _pickDate(DonationFormController c) async {
    final now = c.clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: c.date,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Data da doação',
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

  Widget _buildForm(BuildContext context, DonationFormController c) {
    final pa = context.pa;
    final sending = c.isSending;
    final money = c.type == DonationType.money;
    final fields = c.fields;

    Widget gap = const SizedBox(height: PaSpace.lg);

    final children = <Widget>[
      Semantics(
        header: true,
        child: Text(
          widget.title,
          style: pa.text.headline.copyWith(fontSize: 22),
        ),
      ),
      const SizedBox(height: PaSpace.sm),
      Text(widget.description, style: pa.text.body),
      gap,
      if (!c.isPublic) ...[
        PaChoiceField<DonationType>(
          label: 'Tipo de doação',
          allowClear: false,
          options: [
            for (final t in DonationType.values)
              PaChoiceOption(value: t, label: t.label),
          ],
          value: c.type,
          onChanged: (t) {
            if (t != null && !sending) c.setType(t);
          },
        ),
        gap,
      ],
      for (final field in fields) ...[
        switch (field) {
          DonationField.amount => PaTextField(
            label: 'Valor doado (R\$)',
            isRequired: true,
            hint: '0,00',
            controller: _amount,
            inputFormatters: const [MoneyInputFormatter()],
            focusNode: _focus[field],
            enabled: !sending,
            keyboardType: TextInputType.number,
            errorText: c.errorFor(field),
            onChanged: (text) => c.setAmountCents(parseCents(text)),
          ),
          DonationField.item =>
            c.isPublic
                ? PaChoiceField<String>(
                    label: 'Item',
                    isRequired: true,
                    allowClear: false,
                    options: [
                      for (final i in c.itemOptions)
                        PaChoiceOption(value: i, label: i),
                    ],
                    value: c.item.isEmpty ? null : c.item,
                    errorText: c.errorFor(field),
                    onChanged: (i) {
                      if (i != null && !sending) c.setItem(i);
                    },
                  )
                : PaTextField(
                    label: 'Item',
                    isRequired: true,
                    initialValue: c.item,
                    focusNode: _focus[field],
                    enabled: !sending,
                    maxLength: DonationLimits.itemMax + 20,
                    errorText: c.errorFor(field),
                    onChanged: c.setItem,
                  ),
          DonationField.quantity => PaTextField(
            label: 'Quantidade',
            isRequired: true,
            hint: 'Ex.: 10 kg ou 3 caixas',
            focusNode: _focus[field],
            enabled: !sending,
            maxLength: DonationLimits.quantityMax + 20,
            counterText:
                '${c.quantity.trim().length}/${DonationLimits.quantityMax}',
            errorText: c.errorFor(field),
            onChanged: c.setQuantity,
          ),
          DonationField.name => PaTextField(
            label: c.isPublic ? 'Seu nome' : 'Nome do doador',
            isRequired: true,
            initialValue: c.name,
            focusNode: _focus[field],
            enabled: !sending,
            maxLength: DonationLimits.nameMax + 20,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.next,
            errorText: c.errorFor(field),
            onChanged: c.setName,
          ),
          DonationField.phone => PaTextField(
            label: 'Telefone ou WhatsApp',
            isRequired: c.isPublic,
            hint: '(16) 99999-9999',
            helper: c.isPublic
                ? 'Com DDD. A equipe usa para confirmar a doação.'
                : 'Com DDD. Pode ficar em branco.',
            initialValue: c.phone,
            inputFormatters: const [PhoneInputFormatter()],
            focusNode: _focus[field],
            enabled: !sending,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            textInputAction: TextInputAction.next,
            errorText: c.errorFor(field),
            onChanged: c.setPhone,
          ),
          DonationField.method => PaChoiceField<String>(
            label: money ? 'Meio de pagamento' : 'Como entregar',
            isRequired: true,
            allowClear: false,
            options: [
              for (final m in c.methods) PaChoiceOption(value: m, label: m),
            ],
            value: c.method.isEmpty ? null : c.method,
            errorText: c.errorFor(field),
            onChanged: (m) {
              if (m != null && !sending) c.setMethod(m);
            },
          ),
          DonationField.date => _DateField(
            date: c.date,
            error: c.errorFor(field),
            onPressed: sending ? null : () => _pickDate(c),
          ),
          DonationField.receipt => PaFileField(
            label: 'Comprovante do Pix (PDF ou imagem)',
            isRequired: true,
            fileName: c.receipt?.name,
            focusNode: _focus[field],
            isProcessing: c.isPickingReceipt,
            helper: c.isPublic
                ? 'Anexe o comprovante do Pix. Só a equipe o vê.'
                : 'Anexe o comprovante da doação. Só a equipe o vê.',
            errorText: c.errorFor(field),
            onPick: sending ? null : c.pickReceipt,
            onRemove: sending ? null : c.removeReceipt,
          ),
          DonationField.message => PaTextField(
            label: 'Mensagem (opcional)',
            initialValue: c.message,
            focusNode: _focus[field],
            enabled: !sending,
            minLines: 2,
            maxLines: 4,
            counterText:
                '${c.message.trim().length}/${DonationLimits.messageMax}',
            errorText: c.errorFor(field),
            onChanged: c.setMessage,
          ),
        },
        gap,
      ],
      PaCheckboxField(
        label: c.isPublic
            ? 'Autorizo divulgar meu nome na prestação de contas'
            : 'O doador autoriza divulgar o nome',
        value: c.showName,
        onChanged: sending ? null : c.setShowName,
      ),
      if (!c.isPublic) ...[
        gap,
        PaChoiceField<DonationStatus>(
          label: 'Situação',
          allowClear: false,
          options: [
            for (final s in DonationStatus.values)
              PaChoiceOption(value: s, label: s.label),
          ],
          value: c.status,
          onChanged: (s) {
            if (s != null && !sending) c.setStatus(s);
          },
        ),
      ],
      if (c.isPublic) ...[
        // Campo-isca: fora da tela, sem foco e sem leitura de tela. Pessoas
        // nunca o veem; só um robô o preencheria.
        ExcludeSemantics(
          child: ExcludeFocus(
            child: SizedBox(
              height: 0,
              child: Opacity(
                opacity: 0,
                child: TextField(
                  onChanged: c.setWebsite,
                  autofillHints: const [AutofillHints.url],
                ),
              ),
            ),
          ),
        ),
        gap,
        Text(DonationTexts.privacy, style: pa.text.bodySmall),
      ],
      if (c.submitError != null) ...[
        gap,
        PaBanner(tone: PaTone.error, message: c.submitError!),
      ],
      const SizedBox(height: PaSpace.xl),
      PaButton(
        label: widget.submitLabel,
        icon: Icons.send_outlined,
        expanded: true,
        isLoading: sending,
        loadingLabel: 'Enviando…',
        onPressed: _submit,
      ),
      const SizedBox(height: PaSpace.sm),
      PaButton(
        label: 'Cancelar',
        variant: PaButtonVariant.secondary,
        expanded: true,
        onPressed: sending ? null : () => Navigator.of(context).pop(false),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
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
        Text(
          'Data da doação',
          style: pa.text.labelSmall.copyWith(fontSize: 14),
        ),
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
