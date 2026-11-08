import '../models/animal.dart';

/// Acesso aos animais. A tela e os controladores só conhecem esta interface;
/// a implementação real usa o Firestore (ADR 0008).
abstract class AnimalRepository {
  /// Todos os animais, do mais recentemente alterado para o mais antigo.
  /// Só administradores conseguem ler (regras do Firestore). Emite a lista
  /// atual ao começar a ouvir e a cada mudança; erro de permissão ou rede
  /// chega como erro do fluxo.
  Stream<List<Animal>> watchAll();

  /// Só os animais publicados, do publicado mais recentemente para o mais
  /// antigo. Qualquer visitante pode ler.
  Stream<List<Animal>> watchPublished();

  /// Um animal **publicado**, em tempo real. Emite `null` quando ele não
  /// existe, é rascunho ou teve a publicação retirada (a página pública não
  /// distingue os casos). Qualquer visitante pode ler.
  Stream<Animal?> watchPublishedAnimal(String id);

  /// Lê um animal com as observações internas. `null` se não existir.
  Future<Animal?> get(String id);

  /// Identificador novo para um animal ainda não salvo.
  String newId();

  /// Grava o animal (cria ou atualiza o mesmo `id`) e as observações
  /// internas. Nunca publica nem retira a publicação: isso é com
  /// [publish] e [unpublish].
  Future<Animal> save(Animal animal);

  /// Publica o animal (registra o horário da publicação no servidor).
  Future<void> publish(String id);

  /// Volta o animal para rascunho (some da home; os dados ficam).
  Future<void> unpublish(String id);
}
