/// Opções dos campos de seleção do cadastro de animais.
///
/// Hipótese da demanda 001: as opções vêm do protótipo, não do `produto.md`.
enum AnimalSpecies {
  dog('Cão'),
  cat('Gato');

  const AnimalSpecies(this.label);
  final String label;
}

enum AnimalSex {
  female('Fêmea'),
  male('Macho');

  const AnimalSex(this.label);
  final String label;
}

enum AnimalSize {
  small('Pequeno'),
  medium('Médio'),
  large('Grande');

  const AnimalSize(this.label);
  final String label;
}

enum AnimalAgeGroup {
  puppy('Filhote'),
  young('Jovem'),
  adult('Adulto'),
  senior('Idoso');

  const AnimalAgeGroup(this.label);
  final String label;
}
