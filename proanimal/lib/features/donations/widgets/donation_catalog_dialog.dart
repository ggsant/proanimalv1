import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/load_state.dart';
import '../models/donation_limits.dart';
import '../models/donation_need.dart';
import '../state/donation_catalog_controller.dart';

/// Janela "Itens e formas" da gestão: a ONG adiciona e remove os itens de que
/// precisa (com situação e "aparece na lista inicial") e os meios de pagamento
/// e as formas de entrega. A página "Como ajudar" reflete as mudanças.
class DonationCatalogDialog extends StatefulWidget {
  const DonationCatalogDialog({super.key, required this.controller});

  final DonationCatalogController controller;

  @override
  State<DonationCatalogDialog> createState() => _DonationCatalogDialogState();
}

class _DonationCatalogDialogState extends State<DonationCatalogDialog> {
  final _needName = TextEditingController();
  final _payment = TextEditingController();
  final _delivery = TextEditingController();
  NeedStatus _needStatus = NeedStatus.needed;
  bool _needFeatured = false;
  String? _needError;
  String? _paymentError;
  String? _deliveryError;

  @override
  void dispose() {
    _needName.dispose();
    _payment.dispose();
    _delivery.dispose();
    super.dispose();
  }

  Future<void> _addNeed() async {
    final error = await widget.controller.addNeed(
      name: _needName.text,
      status: _needStatus,
      featured: _needFeatured,
    );
    if (!mounted) return;
    setState(() {
      _needError = error;
      if (error == null && widget.controller.actionError == null) {
        _needName.clear();
        _needFeatured = false;
        _needStatus = NeedStatus.needed;
      }
    });
  }

  Future<void> _addOption({
    required TextEditingController field,
    required Future<String?> Function(String) add,
    required void Function(String?) setError,
  }) async {
    final error = await add(field.text);
    if (!mounted) return;
    setState(() {
      setError(error);
      if (error == null && widget.controller.actionError == null) {
        field.clear();
      }
    });
  }

  Future<void> _removeOption(
    Future<String?> Function(String) remove,
    String name,
    void Function(String?) setError,
  ) async {
    final error = await remove(name);
    if (mounted) setState(() => setError(error));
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
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.all(PaSpace.xl),
            child: _content(context),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final pa = context.pa;
    final c = widget.controller;
    final busy = c.isWorking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Itens e formas',
            style: pa.text.headline.copyWith(fontSize: 22),
          ),
        ),
        const SizedBox(height: PaSpace.sm),
        Text(
          'O que a ONG precisa e como a doação pode ser feita. A página '
          '"Como ajudar" usa estas listas.',
          style: pa.text.body,
        ),
        if (c.actionError != null) ...[
          const SizedBox(height: PaSpace.md),
          PaBanner(tone: PaTone.error, message: c.actionError!),
        ],
        const SizedBox(height: PaSpace.xl),
        Semantics(
          header: true,
          child: Text('Itens necessários', style: pa.text.title),
        ),
        const SizedBox(height: PaSpace.sm),
        switch (c.needsState) {
          LoadStateLoading<List<DonationNeed>>() => const PaSkeleton(
            height: 76,
            radius: PaRadii.md,
          ),
          LoadStateError<List<DonationNeed>>() => PaBanner(
            tone: PaTone.error,
            message: 'Não foi possível carregar os itens.',
            action: PaButton(
              label: 'Tentar novamente',
              variant: PaButtonVariant.secondary,
              onPressed: c.start,
            ),
          ),
          LoadStateData<List<DonationNeed>>() when c.needs.isEmpty => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PaBanner(
                tone: PaTone.info,
                message:
                    'A lista de itens está vazia. Use a lista sugerida para '
                    'começar (você pode remover ou acrescentar itens depois).',
              ),
              const SizedBox(height: PaSpace.sm),
              PaButton(
                label: 'Usar lista sugerida',
                icon: Icons.playlist_add,
                isLoading: busy,
                loadingLabel: 'Aplicando…',
                onPressed: c.applySuggestedNeeds,
              ),
            ],
          ),
          LoadStateData<List<DonationNeed>>() => Column(
            children: [
              for (final need in c.needs)
                _NeedRow(need: need, controller: c, busy: busy),
            ],
          ),
        },
        const SizedBox(height: PaSpace.lg),
        _AddNeedForm(
          nameController: _needName,
          status: _needStatus,
          featured: _needFeatured,
          error: _needError,
          busy: busy,
          onStatus: (s) => setState(() => _needStatus = s),
          onFeatured: (f) => setState(() => _needFeatured = f),
          onAdd: _addNeed,
        ),
        const SizedBox(height: PaSpace.xl),
        _OptionsSection(
          title: 'Meios de pagamento',
          hint: 'Ex.: Cartão',
          values: c.paymentMethods,
          field: _payment,
          error: _paymentError,
          busy: busy,
          onAdd: () => _addOption(
            field: _payment,
            add: c.addPaymentMethod,
            setError: (e) => _paymentError = e,
          ),
          onRemove: (name) => _removeOption(
            c.removePaymentMethod,
            name,
            (e) => _paymentError = e,
          ),
        ),
        const SizedBox(height: PaSpace.xl),
        _OptionsSection(
          title: 'Formas de entrega',
          hint: 'Ex.: Entrega em casa',
          values: c.deliveryOptions,
          field: _delivery,
          error: _deliveryError,
          busy: busy,
          onAdd: () => _addOption(
            field: _delivery,
            add: c.addDeliveryOption,
            setError: (e) => _deliveryError = e,
          ),
          onRemove: (name) => _removeOption(
            c.removeDeliveryOption,
            name,
            (e) => _deliveryError = e,
          ),
        ),
        const SizedBox(height: PaSpace.xl),
        PaButton(
          label: 'Fechar',
          expanded: true,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _NeedRow extends StatelessWidget {
  const _NeedRow({
    required this.need,
    required this.controller,
    required this.busy,
  });

  final DonationNeed need;
  final DonationCatalogController controller;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaSpace.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: pa.colors.line),
          borderRadius: PaRadii.mdAll,
        ),
        child: Padding(
          padding: const EdgeInsets.all(PaSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(need.name, style: pa.text.subtitle),
              const SizedBox(height: PaSpace.sm),
              PaChoiceField<NeedStatus>(
                label: 'Situação de ${need.name}',
                allowClear: false,
                options: [
                  for (final s in NeedStatus.values)
                    PaChoiceOption(value: s, label: s.label),
                ],
                value: need.status,
                onChanged: (s) {
                  if (s != null && !busy) {
                    controller.updateNeed(need, status: s);
                  }
                },
              ),
              PaCheckboxField(
                label: 'Aparece na lista inicial',
                value: need.featured,
                onChanged: busy
                    ? null
                    : (v) => controller.updateNeed(need, featured: v),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: PaButton(
                  label: 'Remover ${need.name}',
                  variant: PaButtonVariant.dangerText,
                  dense: true,
                  onPressed: busy ? null : () => controller.removeNeed(need),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddNeedForm extends StatelessWidget {
  const _AddNeedForm({
    required this.nameController,
    required this.status,
    required this.featured,
    required this.error,
    required this.busy,
    required this.onStatus,
    required this.onFeatured,
    required this.onAdd,
  });

  final TextEditingController nameController;
  final NeedStatus status;
  final bool featured;
  final String? error;
  final bool busy;
  final ValueChanged<NeedStatus> onStatus;
  final ValueChanged<bool> onFeatured;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.subtle,
        borderRadius: PaRadii.mdAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(PaSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Adicionar item', style: pa.text.label),
            const SizedBox(height: PaSpace.sm),
            PaTextField(
              label: 'Nome do item',
              controller: nameController,
              maxLength: DonationLimits.itemMax + 20,
              errorText: error,
              enabled: !busy,
            ),
            const SizedBox(height: PaSpace.sm),
            PaChoiceField<NeedStatus>(
              label: 'Situação do novo item',
              allowClear: false,
              options: [
                for (final s in NeedStatus.values)
                  PaChoiceOption(value: s, label: s.label),
              ],
              value: status,
              onChanged: (s) {
                if (s != null) onStatus(s);
              },
            ),
            PaCheckboxField(
              label: 'Aparece na lista inicial',
              value: featured,
              onChanged: onFeatured,
            ),
            const SizedBox(height: PaSpace.xs),
            PaButton(
              label: 'Adicionar item',
              icon: Icons.add,
              variant: PaButtonVariant.secondary,
              isLoading: busy,
              loadingLabel: 'Aguarde…',
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionsSection extends StatelessWidget {
  const _OptionsSection({
    required this.title,
    required this.hint,
    required this.values,
    required this.field,
    required this.error,
    required this.busy,
    required this.onAdd,
    required this.onRemove,
  });

  final String title;
  final String hint;
  final List<String> values;
  final TextEditingController field;
  final String? error;
  final bool busy;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: pa.text.title)),
        const SizedBox(height: PaSpace.sm),
        for (final value in values)
          Row(
            children: [
              Expanded(child: Text(value, style: pa.text.body)),
              PaButton(
                label: 'Remover $value',
                variant: PaButtonVariant.dangerText,
                dense: true,
                onPressed: busy ? null : () => onRemove(value),
              ),
            ],
          ),
        const SizedBox(height: PaSpace.sm),
        PaTextField(
          label: 'Adicionar em "$title"',
          hint: hint,
          controller: field,
          maxLength: DonationLimits.methodMax + 20,
          errorText: error,
          enabled: !busy,
        ),
        const SizedBox(height: PaSpace.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: PaButton(
            label: 'Adicionar',
            icon: Icons.add,
            variant: PaButtonVariant.secondary,
            onPressed: busy ? null : onAdd,
          ),
        ),
      ],
    );
  }
}
