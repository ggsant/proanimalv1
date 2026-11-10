import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/animals/data/animal_mapper.dart';
import 'package:proanimal/features/animals/models/animal.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/models/animal_field.dart';
import 'package:proanimal/features/animals/models/animal_photo.dart';
import 'package:proanimal/features/animals/models/photo_rules.dart';

Animal fullAnimal({
  AnimalStatus status = AnimalStatus.draft,
  DateTime? publishedAt,
}) => Animal(
  id: 'a1',
  name: 'Thor',
  updatedAt: DateTime(2026, 11, 7, 10),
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
  status: status,
  publishedAt: publishedAt,
  photo: AnimalPhoto(
    fileName: 'thor.jpg',
    bytes: Uint8List.fromList([1, 2, 3]),
  ),
  internalNotes: 'contato do resgatante',
);

void main() {
  group('Animal.missingForPublish (CA-20, CA-24)', () {
    test('um animal completo pode ser publicado', () {
      expect(fullAnimal().missingForPublish, isEmpty);
      expect(fullAnimal().canPublish, isTrue);
    });

    test('rascunho só com o nome falta todo o resto, menos as observações internas', () {
      final a = Animal.blank(
        id: 'x',
        now: DateTime(2026),
      ).copyWith(name: 'Mel');
      expect(a.missingForPublish, [
        AnimalField.species,
        AnimalField.sex,
        AnimalField.size,
        AnimalField.ageGroup,
        AnimalField.ageYears,
        AnimalField.breed,
        AnimalField.description,
        AnimalField.care,
        AnimalField.publicLocation,
        AnimalField.availability,
        AnimalField.photo,
      ]);
    });

    test('observações internas são opcionais', () {
      expect(fullAnimal().copyWith(internalNotes: '').canPublish, isTrue);
    });

    for (final field in AnimalField.values) {
      test('sem "${field.label}" não publica', () {
        final full = fullAnimal();
        final a = switch (field) {
          AnimalField.name => full.copyWith(name: '  '),
          AnimalField.species => full.copyWith(species: null),
          AnimalField.sex => full.copyWith(sex: null),
          AnimalField.size => full.copyWith(size: null),
          AnimalField.ageGroup => full.copyWith(ageGroup: null),
          AnimalField.ageYears => full.copyWith(ageYears: null),
          AnimalField.breed => full.copyWith(breed: ' '),
          AnimalField.description => full.copyWith(description: ''),
          AnimalField.care => full.copyWith(care: ''),
          AnimalField.publicLocation => full.copyWith(publicLocation: ''),
          AnimalField.availability => full.copyWith(availability: null),
          AnimalField.photo => full.copyWith(photo: null),
        };
        expect(a.missingForPublish, [field]);
      });
    }
  });

  group('selo "Novo" (CA-29)', () {
    final published = DateTime(2026, 11, 1);

    Animal at(DateTime? when, {AnimalStatus status = AnimalStatus.published}) =>
        fullAnimal(status: status, publishedAt: when);

    test('aparece com menos de 30 dias', () {
      expect(
        at(published)
            .isNewAt(published.add(const Duration(days: 29, hours: 23))),
        isTrue,
      );
      expect(at(published).isNewAt(published), isTrue);
    });

    test('some com 30 dias ou mais', () {
      expect(
        at(published).isNewAt(published.add(const Duration(days: 30))),
        isFalse,
      );
      expect(
        at(published).isNewAt(published.add(const Duration(days: 45))),
        isFalse,
      );
    });

    test('rascunho nunca é novo', () {
      expect(at(null, status: AnimalStatus.draft).isNewAt(published), isFalse);
    });

    test('editar não reinicia; republicar reinicia (a contagem segue o publishedAt)', () {
      final edited = at(published)
          .copyWith(name: 'Thor Jr.', updatedAt: DateTime(2026, 12, 20));
      expect(edited.isNewAt(DateTime(2026, 12, 20)), isFalse);
      final republished = edited.copyWith(publishedAt: DateTime(2026, 12, 19));
      expect(republished.isNewAt(DateTime(2026, 12, 20)), isTrue);
    });
  });

  group('resumos', () {
    test('linha do card: sexo · espécie · porte · idade · localização', () {
      expect(
        fullAnimal().cardSummary,
        'Macho · Cão · Grande · Adulto · São Carlos',
      );
    });

    test('resumo da lista da gestão', () {
      expect(fullAnimal().summary, 'Cão · Macho · Adulto · 4 anos');
    });
  });

  group('AnimalMapper (CA-17, CA-30)', () {
    final serverTime = DateTime(2026, 11, 7, 12);

    test('o documento público nunca contém observações internas', () {
      final data = AnimalMapper.toData(fullAnimal(), serverTime: serverTime);
      expect(data.keys, isNot(contains('internalNotes')));
      expect(data.toString(), isNot(contains('contato do resgatante')));
    });

    test('observações internas vão em documento próprio', () {
      expect(AnimalMapper.notesData('x', serverTime: serverTime), {
        'internalNotes': 'x',
        'updatedAt': serverTime,
      });
    });

    test('ida e volta de um rascunho completo (inclui a foto)', () {
      final original = fullAnimal();
      final back = AnimalMapper.fromData(
        'a1',
        AnimalMapper.toData(
          original,
          serverTime: Timestamp.fromDate(original.updatedAt),
        ),
        internalNotes: original.internalNotes,
        now: DateTime(2000),
      );
      expect(back, original);
    });

    test('ida e volta de um publicado mantém publishedAt', () {
      final original = fullAnimal(
        status: AnimalStatus.published,
        publishedAt: DateTime(2026, 11, 3, 9),
      );
      final data = AnimalMapper.toData(
        original,
        serverTime: Timestamp.fromDate(original.updatedAt),
      );
      expect(data['status'], 'published');
      expect(data['publishedAt'], Timestamp.fromDate(DateTime(2026, 11, 3, 9)));
      final back = AnimalMapper.fromData('a1', data, now: DateTime(2000));
      expect(back.publishedAt, DateTime(2026, 11, 3, 9));
      expect(back.isPublished, isTrue);
    });

    test('rascunho grava publishedAt vazio', () {
      final data = AnimalMapper.toData(fullAnimal(), serverTime: serverTime);
      expect(data['status'], 'draft');
      expect(data['publishedAt'], isNull);
    });

    test('gravar publicado sem publishedAt é erro de programação', () {
      expect(
        () => AnimalMapper.toData(
          fullAnimal(status: AnimalStatus.published),
          serverTime: serverTime,
        ),
        throwsStateError,
      );
    });

    test('rascunho só com o nome volta como rascunho com campos vazios', () {
      final a = AnimalMapper.fromData('b', {
        'name': 'Mel',
        'status': 'draft',
        'updatedAt': Timestamp.fromDate(DateTime(2026)),
      }, now: DateTime(2000));
      expect(a.name, 'Mel');
      expect(a.species, isNull);
      expect(a.photo, isNull);
      expect(a.status, AnimalStatus.draft);
    });

    test('horário do servidor pendente usa o "agora" informado', () {
      final a = AnimalMapper.fromData('b', {
        'name': 'Mel',
        'status': 'published',
        'updatedAt': null,
        'publishedAt': null,
      }, now: DateTime(2026, 11, 7));
      expect(a.updatedAt, DateTime(2026, 11, 7));
      expect(a.publishedAt, DateTime(2026, 11, 7));
    });
  });

  group('PhotoRules (CA-18)', () {
    test('aceita JPG, PNG e WebP até 5 MB', () {
      for (final name in ['a.jpg', 'b.JPEG', 'c.png', 'd.webp']) {
        expect(
          PhotoRules.check(
            fileName: name,
            sizeInBytes: PhotoRules.maxInputBytes,
          ),
          isNull,
          reason: name,
        );
      }
    });

    test('recusa outros formatos e arquivos acima de 5 MB', () {
      expect(
        PhotoRules.check(fileName: 'ficha.pdf', sizeInBytes: 10),
        contains('formato não aceito'),
      );
      expect(
        PhotoRules.check(fileName: 'semextensao', sizeInBytes: 10),
        isNotNull,
      );
      expect(
        PhotoRules.check(
          fileName: 'grande.png',
          sizeInBytes: PhotoRules.maxInputBytes + 1,
        ),
        contains('5 MB'),
      );
    });

    test('o limite da foto reduzida é o mesmo das regras do Firestore', () {
      expect(PhotoRules.maxStoredBytes, 900000);
    });
  });
}
