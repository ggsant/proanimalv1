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

/// Disponibilidade exibida no anúncio (opções do protótipo). Obrigatória para
/// publicar.
enum AnimalAvailability {
  available('Disponível'),
  underEvaluation('Em avaliação de pedidos'),
  reserved('Reservado');

  const AnimalAvailability(this.label);
  final String label;
}

/// Situação do animal: rascunho (só a gestão vê) ou publicado (aparece na home).
enum AnimalStatus {
  draft('Rascunho'),
  published('Publicado');

  const AnimalStatus(this.label);
  final String label;
}
