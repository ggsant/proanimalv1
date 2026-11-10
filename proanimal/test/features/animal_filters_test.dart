import 'package:flutter_test/flutter_test.dart';
import 'package:proanimal/features/animals/models/animal_enums.dart';
import 'package:proanimal/features/animals/models/animal_filters.dart';

import '../support/test_app.dart';

void main() {
  final thor = completeAnimal(
    '1',
    name: 'Thor',
  ).copyWith(breed: 'Pastor alemão', publicLocation: 'São Carlos');
  final mel = completeAnimal('2', name: 'Mel').copyWith(
    species: AnimalSpecies.cat,
    sex: AnimalSex.female,
    size: AnimalSize.small,
    ageGroup: AnimalAgeGroup.puppy,
    breed: 'Siamês',
    publicLocation: 'Araraquara',
  );
  final bob = completeAnimal('3', name: 'Bob').copyWith(
    sex: AnimalSex.male,
    size: AnimalSize.medium,
    ageGroup: AnimalAgeGroup.senior,
    breed: 'SRD',
    publicLocation: 'Ibaté',
  );
  final all = [thor, mel, bob];

  List<String> names(AnimalFilters f) =>
      applyAnimalFilters(all, f).map((a) => a.name).toList();

  group('busca (CA-05)', () {
    test('por nome, ignorando maiúsculas', () {
      expect(names(const AnimalFilters(query: 'THOR')), ['Thor']);
    });

    test('por raça, ignorando acento', () {
      expect(names(const AnimalFilters(query: 'alemao')), ['Thor']);
      expect(names(const AnimalFilters(query: 'siames')), ['Mel']);
    });

    test('por cidade, ignorando acento e maiúsculas', () {
      expect(names(const AnimalFilters(query: 'sao carlos')), ['Thor']);
      expect(names(const AnimalFilters(query: 'IBATÉ')), ['Bob']);
    });

    test('texto digitado com acento acha texto cadastrado sem acento', () {
      final animal = thor.copyWith(breed: 'Pastor alemao');
      expect(
        applyAnimalFilters([animal], const AnimalFilters(query: 'alemão')),
        [animal],
      );
    });

    test('não acha o que não existe e ignora espaços nas pontas', () {
      expect(names(const AnimalFilters(query: 'zebra')), isEmpty);
      expect(names(const AnimalFilters(query: '  mel  ')), ['Mel']);
    });

    test('não busca em descrição nem em cuidados', () {
      expect(names(const AnimalFilters(query: 'rodoviária')), isEmpty);
    });
  });

  group('filtros (CA-06)', () {
    test('espécie', () {
      expect(names(const AnimalFilters(species: AnimalSpecies.cat)), ['Mel']);
      expect(names(const AnimalFilters(species: AnimalSpecies.dog)), [
        'Thor',
        'Bob',
      ]);
    });

    test('porte, sexo e faixa etária', () {
      expect(names(const AnimalFilters(size: AnimalSize.medium)), ['Bob']);
      expect(names(const AnimalFilters(sex: AnimalSex.female)), ['Mel']);
      expect(names(const AnimalFilters(ageGroup: AnimalAgeGroup.senior)), [
        'Bob',
      ]);
    });
  });

  group('combinações (CA-07)', () {
    test('todos os filtros e a busca precisam valer', () {
      expect(
        names(
          const AnimalFilters(
            species: AnimalSpecies.dog,
            sex: AnimalSex.male,
            query: 'srd',
          ),
        ),
        ['Bob'],
      );
      expect(
        names(const AnimalFilters(species: AnimalSpecies.cat, query: 'thor')),
        isEmpty,
      );
    });

    test('sem busca nem filtros devolve a lista inteira, na mesma ordem', () {
      expect(const AnimalFilters().isEmpty, isTrue);
      expect(applyAnimalFilters(all, const AnimalFilters()), same(all));
    });

    test('conta só os filtros de opção, não a busca', () {
      const f = AnimalFilters(
        query: 'x',
        species: AnimalSpecies.dog,
        size: AnimalSize.small,
      );
      expect(f.activeFilterCount, 2);
      expect(f.isEmpty, isFalse);
    });

    test('limpar (AnimalFilters novo) restaura tudo', () {
      expect(names(const AnimalFilters()), ['Thor', 'Mel', 'Bob']);
    });
  });
}
