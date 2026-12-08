/// Informações do grupo mostradas no rodapé público.
///
/// Textos do protótipo; o contato (e-mail, Instagram e CNPJ) é o real,
/// informado pela responsável.
abstract final class PublicInfo {
  static const String name = 'Grupo ProAnimal de São Carlos';
  static const String description =
      'Proteção e adoção responsável de cães e gatos.';
  static const String instagramUrl =
      'https://www.instagram.com/proanimalsaocarlos';
  static const String facebookUrl =
      'https://www.facebook.com/proanimalsaocarlos';

  /// Conversa no WhatsApp do grupo, aberta por "Fale conosco".
  static const String whatsappUrl =
      'https://api.whatsapp.com/send/?phone=5516997326643&text&type=phone_number&app_absent=0';
  static const List<String> contactLines = [
    'Contato: proanimalsaocarlos@gmail.com',
    'Instagram: @proanimalsaocarlos',
    'CNPJ: 42.403.496/0001-94',
  ];
}
