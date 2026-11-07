import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../models/animal_enums.dart';
import '../models/photo_rules.dart';
import '../state/animal_form_controller.dart';
import '../state/animals_controller.dart';
import '../state/photo_picker.dart';
import '../state/unsaved_changes_guard.dart';
import '../widgets/format.dart';

enum _LeaveChoice { save, keepEditing, discard }

const _listPath = '/admin/animais';

/// Cadastro (sem [animalId]) e edição de animal.
///
/// Se o [animalId] não existir mais (por exemplo, depois de atualizar a
/// página, já que os registros ficam só em memória), mostra uma mensagem e
/// oferece o retorno à lista.
class AnimalFormPage extends StatefulWidget {
  const AnimalFormPage({super.key, this.animalId});

  final String? animalId;

  @override
  State<AnimalFormPage> createState() => _AnimalFormPageState();
}

class _AnimalFormPageState extends State<AnimalFormPage> {
  AnimalFormController? _form;
  late final UnsavedChangesGuard _guard;
  late final Future<bool> Function() _leave = _confirmLeave;
  String _title = 'Cadastrar animal';

  @override
  void initState() {
    super.initState();
    final repository = context.read<AnimalsController>();
    _guard = context.read<UnsavedChangesGuard>();
    final id = widget.animalId;
    if (id == null) {
      _form = AnimalFormController(repository: repository);
    } else {
      final existing = repository.byId(id);
      if (existing != null) {
        _form = AnimalFormController(
          repository: repository,
          existing: existing,
        );
        _title = 'Editar ${existing.name}';
      }
    }
    if (_form != null) _guard.attach(_leave);
  }

  @override
  void dispose() {
    _guard.detach(_leave);
    _form?.dispose();
    super.dispose();
  }

  /// Chamado pela rota antes de sair desta tela (navegação interna e botão
  /// voltar do navegador). `true` = pode sair.
  Future<bool> _confirmLeave() async {
    final form = _form;
    if (form == null || !form.isDirty) return true;
    final choice = await showPaConfirmDialog<_LeaveChoice>(
      context,
      title: 'Sair sem salvar?',
      message:
          'Você alterou o cadastro e ainda não salvou. Se sair agora, '
          'essas alterações serão perdidas.',
      actions: const [
        PaDialogAction(
          value: _LeaveChoice.save,
          label: 'Salvar rascunho e sair',
          variant: PaButtonVariant.primary,
        ),
        PaDialogAction(
          value: _LeaveChoice.keepEditing,
          label: 'Continuar editando',
        ),
        PaDialogAction(
          value: _LeaveChoice.discard,
          label: 'Descartar alterações',
          variant: PaButtonVariant.dangerText,
        ),
      ],
    );
    switch (choice) {
      case _LeaveChoice.save:
        final saved = form.save();
        if (saved == null) return false;
        if (mounted) {
          showPaSnackBar(context, 'Rascunho de ${saved.name} salvo.');
        }
        return true;
      case _LeaveChoice.discard:
        return true;
      case _LeaveChoice.keepEditing:
      case null:
        return false;
    }
  }

  void _save() {
    final saved = _form!.save();
    if (saved == null) return;
    showPaSnackBar(context, 'Rascunho de ${saved.name} salvo.');
    context.go(_listPath);
  }

  void _cancel() => context.go(_listPath);

  @override
  Widget build(BuildContext context) {
    final form = _form;
    if (form == null) return const _AnimalNotFound();
    final expanded = context.windowSize == PaWindowSize.expanded;
    final picker = context.read<PhotoPicker>();

    return ListenableBuilder(
      listenable: form,
      builder: (context, _) {
        final sections = _buildSections(context, form, picker);
        final summary = _SummaryPanel(
          form: form,
          onSave: _save,
          onCancel: _cancel,
        );
        return PaPage(
          title: _title,
          backLabel: 'Animais',
          onBack: _cancel,
          sidePanel: expanded ? summary : null,
          bottomBar: expanded
              ? null
              : _BottomBar(form: form, onSave: _save, onCancel: _cancel),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (form.hasErrors) ...[
                const PaBanner(
                  tone: PaTone.error,
                  title: 'Não foi possível salvar.',
                  message: 'Informe o nome do animal. O que você digitou continua aqui.',
                ),
                const SizedBox(height: PaSpace.lg),
              ],
              _spaced(sections),
            ],
          ),
        );
      },
    );
  }

  Widget _spaced(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(height: PaSpace.xl - 4),
        children[i],
      ],
    ],
  );

  List<Widget> _buildSections(
    BuildContext context,
    AnimalFormController form,
    PhotoPicker picker,
  ) {
    final a = form.current;
    const publicBadge = PaStatusBadge(
      label: 'Público · aparece no site',
      tone: PaBadgeTone.brand,
    );

    return [
      PaFormSection(
        title: 'Identificação e características',
        badge: publicBadge,
        children: [
          PaTextField(
            label: 'Nome do animal',
            isRequired: true,
            hint: 'Ex.: Thor',
            initialValue: a.name,
            errorText: form.nameError,
            onChanged: form.setName,
            textInputAction: TextInputAction.next,
          ),
          PaChoiceField<AnimalSpecies>(
            label: 'Espécie',
            options: [
              for (final v in AnimalSpecies.values)
                PaChoiceOption(value: v, label: v.label),
            ],
            value: a.species,
            onChanged: form.setSpecies,
          ),
          PaChoiceField<AnimalSex>(
            label: 'Sexo',
            options: [
              for (final v in AnimalSex.values)
                PaChoiceOption(value: v, label: v.label),
            ],
            value: a.sex,
            onChanged: form.setSex,
          ),
          PaChoiceField<AnimalSize>(
            label: 'Porte',
            options: [
              for (final v in AnimalSize.values)
                PaChoiceOption(value: v, label: v.label),
            ],
            value: a.size,
            onChanged: form.setSize,
          ),
          PaChoiceField<AnimalAgeGroup>(
            label: 'Faixa etária',
            options: [
              for (final v in AnimalAgeGroup.values)
                PaChoiceOption(value: v, label: v.label),
            ],
            value: a.ageGroup,
            onChanged: form.setAgeGroup,
          ),
          PaTextField(
            label: 'Idade estimada em anos',
            helper: 'Opcional. Informe só se souber a idade aproximada.',
            initialValue: a.ageYears?.toString(),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 2,
            suffixText: 'anos',
            onChanged: form.setAgeYears,
          ),
          PaTextField(
            label: 'Raça',
            helper: 'Opcional.',
            initialValue: a.breed,
            onChanged: form.setBreed,
          ),
          PaTextField(
            label: 'Localização pública',
            helper: 'Cidade ou bairro que pode aparecer no anúncio.',
            initialValue: a.publicLocation,
            onChanged: form.setPublicLocation,
          ),
        ],
      ),
      PaFormSection(
        title: 'Descrição do anúncio',
        badge: publicBadge,
        children: [
          PaTextField(
            label: 'Descrição e história',
            hint: 'Conte como o animal chegou ao grupo e como ele é no dia a dia.',
            initialValue: a.description,
            minLines: 5,
            maxLines: 10,
            counterText: '${a.description.trim().length} caracteres',
            onChanged: form.setDescription,
          ),
          PaTextField(
            label: 'Cuidados e características de convivência',
            hint: 'Alimentação, rotina, convivência com crianças e outros animais.',
            initialValue: a.care,
            minLines: 3,
            maxLines: 8,
            onChanged: form.setCare,
          ),
        ],
      ),
      PaFormSection(
        title: 'Fotos',
        badge: publicBadge,
        children: [
          PaImageGalleryField(
            label: 'Fotos do animal',
            helper:
                'JPG, PNG ou WebP, até 5 MB cada, no máximo '
                '${PhotoRules.maxCount} fotos (limites provisórios desta etapa).',
            items: [
              for (final photo in a.photos)
                PaImageItem(
                  id: photo.id,
                  image: MemoryImage(photo.bytes),
                  label: photo.fileName,
                ),
            ],
            mainId: a.mainPhotoId,
            maxItems: PhotoRules.maxCount,
            messages: form.photoMessages,
            onAddPressed: () => form.addPhotosFrom(picker),
            onRemove: form.removePhoto,
            onSetMain: form.setMainPhoto,
          ),
        ],
      ),
      PaFormSection(
        title: 'Informações internas',
        tone: PaSectionTone.internal,
        description: 'Visível só para a equipe. Não entra no anúncio público.',
        badge: const PaStatusBadge(
          label: 'Interno · nunca aparece no site',
          tone: PaBadgeTone.brandStrong,
        ),
        children: [
          PaTextField(
            label: 'Observações internas (não públicas)',
            initialValue: a.internalNotes,
            minLines: 3,
            maxLines: 8,
            onChanged: form.setInternalNotes,
          ),
        ],
      ),
    ];
  }
}

String _stamp(AnimalFormController form) {
  if (form.isDirty) return 'Alterações não salvas';
  final savedAt = form.savedAt;
  if (savedAt != null) return 'Salvo às ${formatTime(savedAt)}';
  return form.isNew ? 'Ainda não salvo' : 'Sem alterações';
}

class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({
    required this.form,
    required this.onSave,
    required this.onCancel,
  });

  final AnimalFormController form;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.surface,
        borderRadius: PaRadii.lgAll,
        border: Border.all(color: pa.colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PaSpace.xl - 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Situação', style: pa.text.subtitle)),
                PaStatusBadge(label: form.isNew ? 'Novo cadastro' : 'Rascunho'),
              ],
            ),
            const SizedBox(height: PaSpace.sm),
            Semantics(
              liveRegion: true,
              child: Text(_stamp(form), style: pa.text.bodySmall),
            ),
            const SizedBox(height: PaSpace.lg),
            PaButton(
              label: 'Salvar rascunho',
              icon: Icons.save_outlined,
              onPressed: onSave,
            ),
            const SizedBox(height: PaSpace.sm),
            PaButton(
              label: 'Cancelar',
              variant: PaButtonVariant.secondary,
              onPressed: onCancel,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.form,
    required this.onSave,
    required this.onCancel,
  });

  final AnimalFormController form;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pa.colors.surface,
        border: Border(top: BorderSide(color: pa.colors.line)),
        boxShadow: PaElevation.bottomBar,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PaSpace.lg,
            vertical: PaSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(_stamp(form), style: pa.text.caption),
              ),
              const SizedBox(height: PaSpace.sm),
              Row(
                children: [
                  Expanded(
                    child: PaButton(
                      label: 'Cancelar',
                      variant: PaButtonVariant.secondary,
                      onPressed: onCancel,
                    ),
                  ),
                  const SizedBox(width: PaSpace.sm),
                  Expanded(
                    child: PaButton(
                      label: 'Salvar rascunho',
                      onPressed: onSave,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimalNotFound extends StatelessWidget {
  const _AnimalNotFound();

  @override
  Widget build(BuildContext context) {
    return PaPage(
      title: 'Animal não encontrado',
      child: PaEmptyState(
        icon: Icons.search_off,
        title: 'Não encontramos este animal',
        message:
            'Nesta etapa, os registros ficam só na memória e somem quando a '
            'página é atualizada. Volte à lista para ver o que está salvo.',
        action: PaButton(
          label: 'Voltar à lista',
          icon: Icons.arrow_back,
          onPressed: () => context.go(_listPath),
        ),
      ),
    );
  }
}
