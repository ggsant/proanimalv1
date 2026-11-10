/// Campos do cadastro, usados para dizer o que falta para publicar.
enum AnimalField {
  name('Nome'),
  species('Espécie'),
  sex('Sexo'),
  size('Porte'),
  ageGroup('Faixa etária'),
  ageYears('Idade em anos'),
  breed('Raça'),
  description('Descrição e história'),
  care('Cuidados e características de convivência'),
  publicLocation('Localização pública'),
  availability('Disponibilidade'),
  photo('Foto');

  const AnimalField(this.label);
  final String label;
}
