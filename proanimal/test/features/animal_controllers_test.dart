import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/animals/models/animal.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/models/animal_field.dart';
import 'package:proanimal/features/animals/models/animal_photo.dart';
import 'package:proanimal/features/animals/models/photo_rules.dart';
import 'package:proanimal/features/animals/state/animal_form_controller.dart';
import 'package:proanimal/features/animals/state/animals_controller.dart';
import 'package:proanimal/features/animals/state/photo_picker.dart';
import 'package:proanimal/features/animals/state/published_animals_controller.dart';
import 'package:proanimal/shared/load_state.dart';

import '../support/fakes.dart';

Animal complete(String id, {String name = 'Thor'}) => Animal(
  id: id,
  name: name,
  updatedAt: DateTime(2026, 11, 7),
  species: AnimalSpecies.dog,
  sex: AnimalSex.male,
  size: AnimalSize.large,
  ageGroup: AnimalAgeGroup.adult,
  ageYears: 4,
  breed: 'SRD',
  description: 'Encontrado na rodoviária.',
  care: 'Passeios diários.',
  publicLocation: 'São Carlos',
  availability: AnimalAvailability.available,
  photo: AnimalPhoto(fileName: 'a.jpg', bytes: Uint8List.fromList([1, 2, 3])),
);

class OnePhotoPicker extends PhotoPicker {
  OnePhotoPicker(this.file);
  PickedPhotoFile? file;
  @override
  Future<PickedPhotoFile?> pick() async => file;
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late InMemoryAnimalRepository repo;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 11, 7, 10);
    repo = InMemoryAnimalRepository(clock: () => now);
  });

  group('AnimalsController (lista da gestão)', () {
    test('começa carregando e passa a mostrar os dados (CA-14)', () async {
      final c = AnimalsController(repo);
      expect(c.state, isA<LoadStateLoading<List<Animal>>>());
      c.start();
      await settle();
      expect(c.state, isA<LoadStateData<List<Animal>>>());
      c.dispose();
    });

    test('mostra mudanças em tempo real (CA-15)', () async {
      final c = AnimalsController(repo)..start();
      await settle();
      await repo.save(complete('a1'));
      await settle();
      final data = (c.state as LoadStateData<List<Animal>>).value;
      expect(data.map((a) => a.name), ['Thor']);
      c.dispose();
    });

    test('erro de leitura vira estado de erro e "tentar novamente" recupera (CA-14)', () async {
      repo.failWatch = true;
      final c = AnimalsController(repo)..start();
      await settle();
      expect(c.state, isA<LoadStateError<List<Animal>>>());

      repo.failWatch = false;
      c.start();
      await settle();
      expect(c.state, isA<LoadStateData<List<Animal>>>());
      c.dispose();
    });

    test(
      'publicar com campo faltando devolve o que falta e não publica (CA-20)',
      () async {
        final c = AnimalsController(repo)..start();
        final incomplete = repo.seed(
          complete('a1').copyWith(species: null, photo: null),
        );
        final missing = await c.publish(incomplete);
        expect(missing, [AnimalField.species, AnimalField.photo]);
        expect((await repo.get('a1'))!.isPublished, isFalse);
        c.dispose();
      },
    );

    test('publicar um animal completo publica (CA-21)', () async {
      final c = AnimalsController(repo)..start();
      final a = repo.seed(complete('a1'));
      expect(await c.publish(a), isEmpty);
      final stored = (await repo.get('a1'))!;
      expect(stored.isPublished, isTrue);
      expect(stored.publishedAt, now);
      c.dispose();
    });

    test(
      'retirar a publicação volta a rascunho e mantém os dados (CA-22)',
      () async {
        final c = AnimalsController(repo)..start();
        final a = repo.seed(complete('a1'));
        await c.publish(a);
        await c.unpublish((await repo.get('a1'))!);
        final stored = (await repo.get('a1'))!;
        expect(stored.status, AnimalStatus.draft);
        expect(stored.publishedAt, isNull);
        expect(stored.name, 'Thor');
        expect(stored.photo, isNotNull);
        c.dispose();
      },
    );

    test(
      'republicar reinicia o publishedAt (o selo "Novo" recomeça) (CA-29)',
      () async {
        final c = AnimalsController(repo)..start();
        final a = repo.seed(complete('a1'));
        await c.publish(a);
        final first = (await repo.get('a1'))!.publishedAt;
        await c.unpublish((await repo.get('a1'))!);
        now = now.add(const Duration(days: 40));
        await c.publish((await repo.get('a1'))!);
        expect((await repo.get('a1'))!.publishedAt, isNot(first));
        expect((await repo.get('a1'))!.publishedAt, now);
        c.dispose();
      },
    );

    test(
      'falha ao publicar vira mensagem e não deixa o animal "trabalhando"',
      () async {
        final failing = _FailingRepository(repo);
        final c = AnimalsController(failing)..start();
        final a = repo.seed(complete('a1'));
        await c.publish(a);
        expect(c.actionError, contains('Não foi possível publicar Thor'));
        expect(c.isWorking('a1'), isFalse);
        c.clearActionError();
        expect(c.actionError, isNull);
        c.dispose();
      },
    );
  });

  group('PublishedAnimalsController (home)', () {
    test(
      'só traz publicados, do mais recente para o mais antigo (CA-26)',
      () async {
        final c = PublishedAnimalsController(repo)..start();
        repo.seed(complete('rascunho'));
        repo.seed(
          complete('velho', name: 'Velho').copyWith(
            status: AnimalStatus.published,
            publishedAt: DateTime(2026, 10, 1),
          ),
        );
        repo.seed(
          complete('novo', name: 'Novo').copyWith(
            status: AnimalStatus.published,
            publishedAt: DateTime(2026, 11, 5),
          ),
        );
        await settle();
        final data = (c.state as LoadStateData<List<Animal>>).value;
        expect(data.map((a) => a.name), ['Novo', 'Velho']);
        c.dispose();
      },
    );

    test('estado de erro e nova tentativa (CA-27)', () async {
      repo.failWatch = true;
      final c = PublishedAnimalsController(repo)..start();
      await settle();
      expect(c.state, isA<LoadStateError<List<Animal>>>());
      repo.failWatch = false;
      c.start();
      await settle();
      expect(c.state, isA<LoadStateData<List<Animal>>>());
      c.dispose();
    });

    test('retirar a publicação tira da home na hora (CA-22)', () async {
      final c = PublishedAnimalsController(repo)..start();
      repo.seed(
        complete('a1')
            .copyWith(status: AnimalStatus.published, publishedAt: now),
      );
      await settle();
      expect((c.state as LoadStateData<List<Animal>>).value, hasLength(1));
      await repo.unpublish('a1');
      await settle();
      expect((c.state as LoadStateData<List<Animal>>).value, isEmpty);
      c.dispose();
    });
  });

  group('AnimalFormController', () {
    late FakePhotoCompressor compressor;
    late AnimalFormController form;

    setUp(() {
      compressor = FakePhotoCompressor();
      form = AnimalFormController(repository: repo, compressor: compressor);
    });

    tearDown(() => form.dispose());

    PickedPhotoFile file(String name, {int size = 1000}) => PickedPhotoFile(
      name: name,
      sizeInBytes: size,
      readBytes: () async => Uint8List.fromList([9, 9, 9]),
    );

    test('formulário novo não tem alterações pendentes', () {
      expect(form.isNew, isTrue);
      expect(form.isDirty, isFalse);
    });

    test('digitar marca alterações e voltar ao original desmarca', () {
      form.setName('Thor');
      expect(form.isDirty, isTrue);
      form.setName('');
      expect(form.isDirty, isFalse);
    });

    test('rascunho: sem nome não salva, mostra erro e mantém o digitado (CA-10 da 001, CA-11)', () async {
      form.setBreed('SRD');
      expect(await form.save(), isNull);
      expect(form.errorFor(AnimalField.name), 'Informe o nome do animal.');
      expect(
        form.errorFor(AnimalField.species),
        isNull,
        reason: 'em rascunho só o nome é obrigatório',
      );
      expect(form.current.breed, 'SRD');
      expect(repo.all, isEmpty);
    });

    test('rascunho só com o nome salva e fica Rascunho (CA-11)', () async {
      form.setName('  Mel ');
      final saved = (await form.save())!;
      expect(saved.name, 'Mel');
      expect(saved.status, AnimalStatus.draft);
      expect(repo.all, hasLength(1));
      expect(form.isDirty, isFalse);
      expect(form.isNew, isFalse);
    });

    test(
      'salvar de novo atualiza o mesmo registro, sem duplicar (CA-12)',
      () async {
        form.setName('Thor');
        await form.save();
        form.setName('Thor 2');
        await form.save();
        expect(repo.all, hasLength(1));
        expect(repo.all.single.name, 'Thor 2');
      },
    );

    test('mostra "salvando" e ignora toques repetidos (CA-13)', () async {
      form.setName('Thor');
      repo.saveGate = Completer<void>();
      final first = form.save();
      expect(form.isSaving, isTrue);
      expect(await form.save(), isNull);
      repo.saveGate!.complete();
      await first;
      expect(form.isSaving, isFalse);
      expect(repo.saveCalls, 1);
    });

    test('falha ao gravar mostra mensagem e mantém o que foi digitado; tentar de novo funciona (CA-13)', () async {
      form.setName('Thor');
      form.setBreed('SRD');
      repo.failNextSave = true;
      expect(await form.save(), isNull);
      expect(form.saveError, contains('Não foi possível salvar'));
      expect(form.current.name, 'Thor');
      expect(form.current.breed, 'SRD');
      expect(form.isDirty, isTrue);

      expect(await form.save(), isNotNull);
      expect(form.saveError, isNull);
    });

    test('animal publicado: todos os obrigatórios são exigidos para salvar (CA-24)', () async {
      final published = repo.seed(
        complete('p1')
            .copyWith(status: AnimalStatus.published, publishedAt: now),
      );
      final f = AnimalFormController(
        repository: repo,
        compressor: compressor,
        existing: published,
      );
      f.setDescription('');
      f.setAvailability(null);
      expect(await f.save(), isNull);
      expect(f.errorFor(AnimalField.description), 'Preencha este campo.');
      expect(f.errorFor(AnimalField.availability), 'Escolha uma opção.');
      expect(f.hasErrors, isTrue);
      expect(
        (await repo.get('p1'))!.description,
        isNotEmpty,
        reason: 'nada foi gravado',
      );
      f.dispose();
    });

    test(
      'editar animal publicado mantém publicado e publishedAt (CA-23)',
      () async {
        final published = repo.seed(
          complete('p1').copyWith(
            status: AnimalStatus.published,
            publishedAt: DateTime(2026, 11, 1),
          ),
        );
        final f = AnimalFormController(
          repository: repo,
          compressor: compressor,
          existing: published,
        );
        f.setName('Thor Jr.');
        final saved = (await f.save())!;
        expect(saved.status, AnimalStatus.published);
        expect(saved.publishedAt, DateTime(2026, 11, 1));
        expect(saved.name, 'Thor Jr.');
        f.dispose();
      },
    );

    test('observações internas são opcionais para publicar', () {
      expect(complete('x').copyWith(internalNotes: '').canPublish, isTrue);
    });

    group('foto (CA-17, CA-18, CA-19)', () {
      test('escolher reduz a foto e guarda como JPG', () async {
        await form.pickPhoto(OnePhotoPicker(file('thor.PNG')));
        expect(form.current.photo!.fileName, 'thor.jpg');
        expect(form.current.photo!.bytes, [9, 9, 9]);
        expect(compressor.calls, 1);
        expect(form.photoMessage, isNull);
        expect(form.isProcessingPhoto, isFalse);
      });

      test('escolher outra foto substitui a anterior', () async {
        await form.pickPhoto(OnePhotoPicker(file('a.jpg')));
        await form.pickPhoto(OnePhotoPicker(file('b.webp')));
        expect(form.current.photo!.fileName, 'b.jpg');
      });

      test('remover a foto', () async {
        await form.pickPhoto(OnePhotoPicker(file('a.jpg')));
        form.removePhoto();
        expect(form.current.photo, isNull);
      });

      test('cancelar o seletor não muda nada', () async {
        await form.pickPhoto(OnePhotoPicker(null));
        expect(form.current.photo, isNull);
        expect(form.photoMessage, isNull);
        expect(form.isDirty, isFalse);
      });

      test('formato fora do permitido é recusado com mensagem e não chama o compressor', () async {
        await form.pickPhoto(OnePhotoPicker(file('ficha.pdf')));
        expect(form.photoMessage, contains('formato não aceito'));
        expect(form.current.photo, isNull);
        expect(compressor.calls, 0);
      });

      test('arquivo acima de 5 MB é recusado', () async {
        await form.pickPhoto(
          OnePhotoPicker(
            file('grande.png', size: PhotoRules.maxInputBytes + 1),
          ),
        );
        expect(form.photoMessage, contains('5 MB'));
        expect(form.current.photo, isNull);
      });

      test('a recusa não apaga a foto que já estava', () async {
        await form.pickPhoto(OnePhotoPicker(file('a.jpg')));
        await form.pickPhoto(OnePhotoPicker(file('ficha.pdf')));
        expect(form.current.photo!.fileName, 'a.jpg');
        expect(form.photoMessage, isNotNull);
      });

      test('falha ao reduzir vira mensagem', () async {
        compressor.fail = true;
        await form.pickPhoto(OnePhotoPicker(file('a.jpg')));
        expect(form.photoMessage, contains('imagem inválida'));
        expect(form.current.photo, isNull);
        expect(form.isProcessingPhoto, isFalse);
      });
    });
  });
}

class _FailingRepository extends InMemoryAnimalRepository {
  _FailingRepository(InMemoryAnimalRepository inner) : _inner = inner;
  final InMemoryAnimalRepository _inner;

  @override
  Stream<List<Animal>> watchAll() => _inner.watchAll();

  @override
  Future<void> publish(String id) async => throw StateError('falhou');
}
