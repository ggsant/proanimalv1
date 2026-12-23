/// Área de atuação do voluntariado, com o formulário externo (Google Forms).
class VolunteerArea {
  const VolunteerArea({required this.label, this.formUrl});

  final String label;

  /// Endereço do formulário da área. Nulo enquanto a responsável não envia o
  /// link: o botão fica desabilitado com "Em breve".
  final String? formUrl;
}

/// Textos, números e links da página Sobre a ONG (demanda 006).
///
/// Conteúdo **fixo**, vindo do layout da responsável (grafia revisada, sem
/// mudar o conteúdo). Mudar um número ou texto exige alterar o código.
abstract final class AboutContent {
  static const String historyTitle = 'História ProAnimal';
  static const String historySubtitle = 'Conheça nosso propósito';
  static const List<String> historyParagraphs = [
    'Nossa história começou em 2016, no resgate da cadela Nina. Abandonada e '
        'atropelada na véspera do ano novo, ao saber do caso, um grupo de '
        'voluntários independentes que atuava em resgates de animais na '
        'cidade de São Carlos/SP se uniu para ajudá-la, iniciando a base do '
        'que conhecemos como a ONG ProAnimal. O grupo tinha (e ainda tem) o '
        'objetivo de ajudar animais em situação de risco, abandono e '
        'maus-tratos.',
    'Ao decorrer dos anos, o grupo foi crescendo e se institucionalizou como '
        'organização, mantida por doações de pessoas que acreditam em nosso '
        'propósito de resgatar e acolher animais vulneráveis, oferecendo '
        'abrigo, medicação, cuidados, promovendo a adoção responsável e '
        'conscientizando a sociedade em relação à causa animal.',
  ];
  static const String highlight =
      'Resgatamos, acolhemos e damos\num novo rumo à vida dos peludos';

  static const String impactTitle = 'Não compre, adote!';
  static const String impactSubtitle = 'Veja quantas vidas já mudamos';
  static const List<({String value, String label})> impactNumbers = [
    (value: '+ de 1592', label: 'Animais resgatados'),
    (value: '+ de 37', label: 'Gatos adotados'),
    (value: '+ de 1498', label: 'Cães adotados'),
  ];

  static const String helpTitle =
      'Atuamos com recursos limitados, por isso, a sua ajuda é indispensável';
  static const String helpText =
      'Somos uma organização independente, por isso, estamos em construção de '
      'uma loja virtual com intuito de arrecadar recursos para continuarmos o '
      'tratamento e a recuperação dos animais resgatados. Nossos gastos '
      'incluem tratamentos em clínicas veterinárias, medicamentos, limpeza do '
      'abrigo e alimentação dos cães.';
  static const List<({String title, String text})> expenses = [
    (title: 'Tratamentos', text: 'Clínicas veterinárias'),
    (title: 'Medicamentos', text: 'Para os animais em recuperação'),
    (title: 'Abrigo', text: 'Limpeza e manutenção'),
    (title: 'Alimentação', text: 'Ração para os cães'),
  ];

  static const String volunteerTitle =
      'Faça Parte do Voluntariado da ProAnimal';
  static const List<String> volunteerIntro = [
    'A ProAnimal é feita por pessoas que acreditam que todo animal merece '
        'cuidado, respeito e uma segunda chance. Nosso trabalho só é possível '
        'porque existem voluntários dispostos a doar tempo, carinho e '
        'dedicação.',
    'Se você sente que pode contribuir de alguma forma, saiba que há um '
        'espaço para você aqui!',
    'Temos diferentes áreas de atuação, e cada uma delas é fundamental para '
        'que o nosso trabalho aconteça com responsabilidade, organização e '
        'amor.',
    'Para participar, basta acessar o formulário correspondente à área com a '
        'qual você mais se identifica:',
  ];
  static const List<String> volunteerOutro = [
    'Ao preencher o formulário, nossa equipe entrará em contato para '
        'explicar os próximos passos.',
  ];
  static const String volunteerClosingBold =
      'Ser voluntário é mais do que ajudar — é transformar vidas, inclusive '
      'a sua.';
  static const String volunteerClosing =
      'Venha fazer parte dessa rede de cuidado e amor pelos animais!';

  /// Links dos formulários (Google Forms) de cada área.
  static const List<VolunteerArea> volunteerAreas = [
    VolunteerArea(
      label: 'Limpeza',
      formUrl: 'https://docs.google.com/forms/d/e/1FAIpQLSdBR17UlE_ONdYjFbOtgdOWjjfpRMif8e3KYnjpeGgJnfulpw/viewform',
    ),
    VolunteerArea(
      label: 'Passeio',
      formUrl: 'https://docs.google.com/forms/d/e/1FAIpQLSelYmMex1fpoTBNW2eh1yR2O_cDfTkv3VZVTQT3AewIBu06jQ/viewform',
    ),
    VolunteerArea(
      label: 'Mídias digitais',
      formUrl: 'https://docs.google.com/forms/d/14H4rgqiiQtjQYW09GtTboT8riOdgwpzVifVP8RJv2dQ/viewform?chromeless=1&edit_requested=true',
    ),
    VolunteerArea(
      label: 'Foto e filmagem',
      formUrl: 'https://docs.google.com/forms/d/12huPUCk61xJ7w2Di_Zj3xgRjb5IjEqRFZEBUxe_sBe0/viewform?chromeless=1&edit_requested=true',
    ),
  ];
}
