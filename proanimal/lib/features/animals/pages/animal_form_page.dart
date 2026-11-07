import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../data/animal_repository.dart';
import '../data/photo_compressor.dart';
import '../models/animal_enums.dart';
import '../models/animal_field.dart';
import '../state/animal_form_controller.dart';
import '../state/photo_picker.dart';
import '../state/unsaved_changes_guard.dart';
import '../widgets/format.dart';

enum _LeaveChoice { save, keepEditing, discard }

const _listPath = '/admin/animais';

/// Cadastro (sem [animalId]) e edição de animal.
///
/// Rascunho: só o nome é obrigatório. Animal publicado: todos os campos
/// (menos as observações internas); salvar atualiza o anúncio na hora.
class AnimalFormPage extends StatefulWidget {
  const AnimalFormPage({super.key, this.animalId});

  final String? animalId;

  @override
  State<AnimalFormPage> createState() => _AnimalFormPageState();
}

class _AnimalFormPageState extends State<AnimalFormPage> {
  late final AnimalRepository _repository;
  late final PhotoCompressor _compressor;
  late final UnsavedChangesGuard _guard;
  late final Future<bool> Function() _leave = _confirmLeave;

  AnimalFormController? _form;
  bool _loading = false;
  bool _loadFailed = false;
  bool _notFound = false;
  String _title = 'Cadastrar animal';

  @override
  void initState() {
    super.initState();
    _repository = context.read<AnimalRepository>();
    _compressor = context.read<PhotoCompressor>();
    _guard = context.read<UnsavedChangesGuard>();
    if (widget.animalId == null) {
      _form = AnimalFormController(
        repository: _repository,
        compressor: _compressor,
      );
      _guard.attach(_leave);
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
      _notFound = false;
    });
    try {
      final animal = await _repository.get(widget.animalId!);
      if (!mounted) return;
      if (animal == null) {
        setState(() {
          _loading = false;
          _notFound = true;
        });
        return;
      }
      final form = AnimalFormController(
        repository: _repository,
        compressor: _compressor,
        existing: animal,
      );
      _guard.attach(_leave);
      setState(() {
        _form = form;
        _title = 'Editar ${animal.name}';
        _loading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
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
          label: 'Salvar e sair',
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
        final saved = await form.save();
        if (saved == null) return false;
        if (mounted) {
          showPaSnackBar(context, _savedMessage(saved.name, saved.isPublished));
        }
        return true;
      case _LeaveChoice.discard:
        return true;
      case _LeaveChoice.keepEditing:
      case null:
        return false;
    }
  }

  String _savedMessage(String name, bool published) => published
      ? 'Alterações em $name salvas e já no site.'
      : 'Rascunho de $name salvo.';

  Future<void> _save() async {
    final saved = await _form!.save();
    if (saved == null || !mounted) return;
    showPaSnackBar(context, _savedMessage(saved.name, saved.isPublished));
    context.go(_listPath);
  }

  void _cancel() => context.go(_listPath);

  @override
  Widget build(BuildContext context) {
    if (_loading) return const _LoadingForm();
    if (_notFound) return const _AnimalNotFound();
    if (_loadFailed) return _LoadFailed(onRetry: _load);
    final form = _form;
    if (form == null) return const _LoadingForm();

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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (form.saveError != null) ...[
                PaBanner(
                  tone: PaTone.error,
                  title: 'Não foi possível salvar.',
                  message: form.saveError!.replaceFirst(
                    'Não foi possível salvar. ',
                    '',
                  ),
                  action: PaButton(
                    label: 'Tentar novamente',
                    dense: true,
                    isLoading: form.isSaving,
                    loadingLabel: 'Salvando…',
                    onPressed: _save,
                  ),
                ),
                const SizedBox(height: PaSpace.lg),
              ] else if (form.hasErrors) ...[
                PaBanner(
                  tone: PaTone.error,
                  title: 'Não foi possível salvar.',
                  message: form.current.isPublished
                      ? 'Este animal está publicado: preencha os campos indicados. '
                            'O que você digitou continua aqui.'
                      : 'Informe o nome do animal. O que você digitou continua aqui.',
                ),
                const SizedBox(height: PaSpace.lg),
              ],
              if (form.current.isPublished)
                const PaBanner(
                  tone: PaTone.success,
                  title: 'Este animal está publicado.',
                  message:
                      'As alterações aparecem no site assim que você salvar, e '
                      'todos os campos (menos as observações internas) são obrigatórios.',
                )
              else
                const PaBanner(
                  tone: PaTone.info,
                  message:
                      'Para salvar como rascunho basta o nome. Para publicar '
                      '(na lista de animais), todos os campos, exceto as '
                      'informações internas, precisam estar preenchidos.',
                ),
              const SizedBox(height: PaSpace.xl - 4),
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

    List<PaChoiceOption<T>> options<T extends Enum>(
      List<T> values,
      String Function(T) label,
    ) => [for (final v in values) PaChoiceOption(value: v, label: label(v))];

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
            errorText: form.errorFor(AnimalField.name),
            onChanged: form.setName,
            textInputAction: TextInputAction.next,
          ),
          PaChoiceField<AnimalSpecies>(
            label: 'Espécie',
            options: options(AnimalSpecies.values, (v) => v.label),
            value: a.species,
            errorText: form.errorFor(AnimalField.species),
            onChanged: form.setSpecies,
          ),
          PaChoiceField<AnimalSex>(
            label: 'Sexo',
            options: options(AnimalSex.values, (v) => v.label),
            value: a.sex,
            errorText: form.errorFor(AnimalField.sex),
            onChanged: form.setSex,
          ),
          PaChoiceField<AnimalSize>(
            label: 'Porte',
            options: options(AnimalSize.values, (v) => v.label),
            value: a.size,
            errorText: form.errorFor(AnimalField.size),
            onChanged: form.setSize,
          ),
          PaChoiceField<AnimalAgeGroup>(
            label: 'Faixa etária',
            options: options(AnimalAgeGroup.values, (v) => v.label),
            value: a.ageGroup,
            errorText: form.errorFor(AnimalField.ageGroup),
            onChanged: form.setAgeGroup,
          ),
          PaTextField(
            label: 'Idade estimada em anos',
            initialValue: a.ageYears?.toString(),
            errorText: form.errorFor(AnimalField.ageYears),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 2,
            suffixText: 'anos',
            onChanged: form.setAgeYears,
          ),
          PaTextField(
            label: 'Raça',
            helper: 'Se não tiver raça definida, escreva SRD.',
            initialValue: a.breed,
            errorText: form.errorFor(AnimalField.breed),
            onChanged: form.setBreed,
          ),
          PaTextField(
            label: 'Localização pública',
            helper: 'Cidade ou bairro que aparece no anúncio.',
            initialValue: a.publicLocation,
            errorText: form.errorFor(AnimalField.publicLocation),
            onChanged: form.setPublicLocation,
          ),
          PaChoiceField<AnimalAvailability>(
            label: 'Disponibilidade',
            options: options(AnimalAvailability.values, (v) => v.label),
            value: a.availability,
            errorText: form.errorFor(AnimalField.availability),
            onChanged: form.setAvailability,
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
            errorText: form.errorFor(AnimalField.description),
            minLines: 5,
            maxLines: 10,
            counterText: '${a.description.trim().length} caracteres',
            onChanged: form.setDescription,
          ),
          PaTextField(
            label: 'Cuidados e características de convivência',
            hint: 'Alimentação, rotina, convivência com crianças e outros animais.',
            initialValue: a.care,
            errorText: form.errorFor(AnimalField.care),
            minLines: 3,
            maxLines: 8,
            onChanged: form.setCare,
          ),
        ],
      ),
      PaFormSection(
        title: 'Foto',
        badge: publicBadge,
        children: [
          PaPhotoField(
            label: 'Foto do animal',
            helper:
                'Uma foto por animal. JPG, PNG ou WebP, até 5 MB; ela é '
                'reduzida automaticamente antes de salvar.',
            image: a.photo == null ? null : MemoryImage(a.photo!.bytes),
            imageLabel: a.photo?.fileName,
            message: form.photoMessage,
            errorText: form.errorFor(AnimalField.photo),
            isProcessing: form.isProcessingPhoto,
            onPick: () => form.pickPhoto(picker),
            onRemove: form.removePhoto,
          ),
        ],
      ),
      PaFormSection(
        title: 'Informações internas',
        tone: PaSectionTone.internal,
        description: 'Visível só para a equipe. Não entra no anúncio público e é opcional.',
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

String _saveLabel(AnimalFormController form) =>
    form.current.isPublished ? 'Salvar alterações' : 'Salvar rascunho';

PaStatusBadge _statusBadge(AnimalFormController form) {
  if (form.current.isPublished) {
    return const PaStatusBadge(
      label: 'Publicado',
      tone: PaBadgeTone.success,
      icon: Icons.public,
    );
  }
  return PaStatusBadge(label: form.isNew ? 'Novo cadastro' : 'Rascunho');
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
                _statusBadge(form),
              ],
            ),
            const SizedBox(height: PaSpace.sm),
            Semantics(
              liveRegion: true,
              child: Text(_stamp(form), style: pa.text.bodySmall),
            ),
            const SizedBox(height: PaSpace.lg),
            PaButton(
              label: _saveLabel(form),
              icon: Icons.save_outlined,
              isLoading: form.isSaving,
              loadingLabel: 'Salvando…',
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
                      label: _saveLabel(form),
                      isLoading: form.isSaving,
                      loadingLabel: 'Salvando…',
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

class _LoadingForm extends StatelessWidget {
  const _LoadingForm();

  @override
  Widget build(BuildContext context) {
    return PaPage(
      title: 'Carregando…',
      child: Semantics(
        label: 'Carregando animal',
        liveRegion: true,
        child: const Column(
          children: [
            PaSkeleton(height: 56, radius: PaRadii.md),
            SizedBox(height: PaSpace.md),
            PaSkeleton(height: 220, radius: PaRadii.lg),
          ],
        ),
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return PaPage(
      title: 'Não foi possível abrir o animal',
      child: PaEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Não foi possível carregar este animal',
        message: 'Verifique a conexão e tente de novo.',
        action: PaButton(
          label: 'Tentar novamente',
          icon: Icons.refresh,
          onPressed: onRetry,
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
        message: 'Ele pode ter sido removido ou o endereço está incorreto. Volte à lista para ver os animais cadastrados.',
        action: PaButton(
          label: 'Voltar à lista',
          icon: Icons.arrow_back,
          onPressed: () => context.go(_listPath),
        ),
      ),
    );
  }
}
