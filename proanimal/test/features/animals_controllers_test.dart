import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/models/photo_rules.dart';
import 'package:proanimal/features/animals/state/animal_form_controller.dart';
import 'package:proanimal/features/animals/state/animals_controller.dart';
import 'package:proanimal/features/animals/state/photo_picker.dart';

import '../support/test_app.dart';

void main() {
  group('AnimalsController', () {
    test('começa vazio (CA-06, CA-17)', () {
      expect(AnimalsController().animals, isEmpty);
    });

    test('salvar o mesmo id atualiza sem duplicar (CA-11)', () {
      var now = DateTime(2026, 11, 7, 10);
      final repo = AnimalsController(clock: () => now);
      final blank = repo.createBlank();

      final first = repo.save(blank.copyWith(name: 'Thor'));
      now = now.add(const Duration(minutes: 5));
      final second = repo.save(first.copyWith(name: 'Thor Jr.'));

      expect(repo.animals, hasLength(1));
      expect(second.id, first.id);
      expect(repo.byId(first.id)!.name, 'Thor Jr.');
      expect(second.updatedAt.isAfter(first.updatedAt), isTrue);
    });

    test('ids novos são diferentes e nomes repetidos são permitidos', () {
      final repo = AnimalsController();
      final a = repo.save(repo.createBlank().copyWith(name: 'Mel'));
      final b = repo.save(repo.createBlank().copyWith(name: 'Mel'));

      expect(a.id, isNot(b.id));
      expect(repo.animals, hasLength(2));
    });

    test('lista do mais recente para o mais antigo', () {
      var now = DateTime(2026, 11, 7);
      final repo = AnimalsController(clock: () => now);
      final a = repo.save(repo.createBlank().copyWith(name: 'A'));
      now = now.add(const Duration(minutes: 1));
      repo.save(repo.createBlank().copyWith(name: 'B'));
      now = now.add(const Duration(minutes: 1));
      repo.save(a.copyWith(name: 'A2'));

      expect(repo.animals.map((e) => e.name), ['A2', 'B']);
    });
  });

  group('AnimalFormController', () {
    late AnimalsController repo;
    late AnimalFormController form;

    setUp(() {
      repo = AnimalsController();
      form = AnimalFormController(repository: repo);
    });

    test('formulário novo não tem alterações pendentes (CA-15)', () {
      expect(form.isNew, isTrue);
      expect(form.isDirty, isFalse);
    });

    test('digitar marca alterações e voltar ao valor original desmarca', () {
      form.setName('Thor');
      expect(form.isDirty, isTrue);
      form.setName('');
      expect(form.isDirty, isFalse);
    });

    test(
      'sem nome não salva, mostra erro e mantém o que foi digitado (CA-10)',
      () {
        form.setBreed('SRD');
        expect(form.save(), isNull);

        expect(repo.animals, isEmpty);
        expect(form.nameError, 'Informe o nome do animal.');
        expect(form.current.breed, 'SRD');
        expect(form.isDirty, isTrue);
      },
    );

    test('nome só com espaços também é recusado', () {
      form.setName('   ');
      expect(form.save(), isNull);
    });

    test('só o nome basta para salvar o rascunho (CA-09)', () {
      form.setName('  Thor ');
      final saved = form.save();

      expect(saved, isNotNull);
      expect(saved!.name, 'Thor');
      expect(repo.animals, hasLength(1));
      expect(form.isDirty, isFalse);
      expect(form.isNew, isFalse);
    });

    test('salvar duas vezes não duplica', () {
      form.setName('Thor');
      form.save();
      form.setName('Thor 2');
      form.save();

      expect(repo.animals, hasLength(1));
      expect(repo.animals.single.name, 'Thor 2');
    });

    test('campos de seleção e idade em anos', () {
      form
        ..setName('Thor')
        ..setSpecies(AnimalSpecies.dog)
        ..setSex(AnimalSex.male)
        ..setSize(AnimalSize.large)
        ..setAgeGroup(AnimalAgeGroup.adult)
        ..setAgeYears('4');

      expect(form.current.summary, 'Cão · Macho · Adulto · 4 anos');
      form.setAgeYears('');
      expect(form.current.ageYears, isNull);
    });

    group('fotos', () {
      test(
        'aceita formatos permitidos e a primeira vira principal (CA-12)',
        () async {
          final picker = FakePhotoPicker([
            fakeFile('a.JPG'),
            fakeFile('b.png'),
          ]);
          await form.addPhotosFrom(picker);

          expect(form.current.photos, hasLength(2));
          expect(form.current.mainPhotoId, form.current.photos.first.id);
          expect(form.photoMessages, isEmpty);
        },
      );

      test('recusa formato, tamanho e excesso com mensagem (CA-13)', () async {
        final picker = FakePhotoPicker([
          fakeFile('ficha.pdf'),
          fakeFile('grande.png', size: PhotoRules.maxBytes + 1),
          fakeFile('ok.webp', size: PhotoRules.maxBytes),
        ]);
        await form.addPhotosFrom(picker);

        expect(form.current.photos.map((p) => p.fileName), ['ok.webp']);
        expect(form.photoMessages, hasLength(2));
        expect(form.photoMessages[0], contains('formato não aceito'));
        expect(form.photoMessages[1], contains('5 MB'));
      });

      test('respeita o máximo de fotos', () async {
        final files = [
          for (var i = 0; i < PhotoRules.maxCount + 2; i++) fakeFile('f$i.jpg'),
        ];
        await form.addPhotosFrom(FakePhotoPicker(files));

        expect(form.current.photos, hasLength(PhotoRules.maxCount));
        expect(form.photoMessages, hasLength(2));
        expect(form.photoMessages.first, contains('limite'));
      });

      test('trocar a principal e remover (CA-12)', () async {
        await form.addPhotosFrom(
          FakePhotoPicker([
            fakeFile('a.jpg'),
            fakeFile('b.jpg'),
            fakeFile('c.jpg'),
          ]),
        );
        final ids = form.current.photos.map((p) => p.id).toList();

        form.setMainPhoto(ids[1]);
        expect(form.current.mainPhotoId, ids[1]);

        // remover a principal: a próxima passa a ser a principal
        form.removePhoto(ids[1]);
        expect(form.current.photos, hasLength(2));
        expect(form.current.mainPhotoId, ids[2]);

        // remover a última (principal): a anterior passa a ser a principal
        form.removePhoto(ids[2]);
        expect(form.current.mainPhotoId, ids[0]);

        form.removePhoto(ids[0]);
        expect(form.current.photos, isEmpty);
        expect(form.current.mainPhotoId, isNull);
      });

      test('falha do seletor vira mensagem, não exceção', () async {
        await form.addPhotosFrom(_ThrowingPicker());
        expect(form.photoMessages.single, contains('seletor de fotos'));
        expect(form.isPickingPhotos, isFalse);
      });
    });
  });

  group('PhotoRules', () {
    test('extensão em maiúsculas e sem extensão', () {
      expect(
        PhotoRules.check(fileName: 'A.PNG', sizeInBytes: 1, currentCount: 0),
        isNull,
      );
      expect(
        PhotoRules.check(
          fileName: 'semextensao',
          sizeInBytes: 1,
          currentCount: 0,
        ),
        isNotNull,
      );
    });
  });
}

class _ThrowingPicker extends FakePhotoPicker {
  @override
  Future<List<PickedPhotoFile>> pick() async => throw Exception('falhou');
}
