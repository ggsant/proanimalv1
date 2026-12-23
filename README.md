# Pró Animal

Site responsivo para o Grupo ProAnimal de São Carlos, que reúne divulgação de animais para adoção, doações e prestação de contas. É um projeto de faculdade (Sistemas de Informação, UNINTER), identificado no repositório como `proanimalv1`.

## O que o site faz

**Área pública (sem login)**

- Home institucional e página Sobre a ONG
- Catálogo de animais com busca, filtros e página de cada animal
- Pedido de adoção
- Aviso de doação em dinheiro (Pix feito fora do site) e de materiais
- Prestação de contas, com comprovantes das despesas

**Gestão (administradores)**

- Cadastro, edição e publicação de animais
- Acompanhamento dos pedidos de adoção
- Confirmação e registro de doações e lista de itens necessários
- Lançamento de receitas e despesas

> **Protótipo:** o site não processa pagamentos. A chave Pix exibida em "Como ajudar" é real, então um Pix feito para ela é uma transferência de verdade. Não use dados pessoais reais em demonstrações.

## Telas

### Área pública

**Home**

![Home](screenshots/home.png)

**Catálogo de animais**

![Catálogo de animais](screenshots/catalogo.png)

**Página do animal**

![Página do animal](screenshots/animal.png)

**Prestação de contas**

![Prestação de contas](screenshots/prestacao-de-contas.png)

**Como ajudar**

![Como ajudar](screenshots/como-ajudar.png)

**Sobre a ONG**

![Sobre a ONG](screenshots/sobre.png)

### Gestão

**Animais**

![Animais](screenshots/gestao-animais.png)

**Doações**

![Doações](screenshots/gestao-doacoes.png)

**Finanças**

![Finanças](screenshots/gestao-financas.png)

## Tecnologias

- Flutter / Dart, compilado para web
- Firebase: Authentication, Cloud Firestore e App Check
- `go_router`, `provider` com `ChangeNotifier` e `freezed`

## Como rodar

O jeito mais simples é usar os emuladores locais do Firebase, que não exigem um projeto Firebase nem tocam em dados reais.

### Pré-requisitos

- Flutter com Dart 3.13.7 ou mais novo
- Node.js e [Firebase CLI](https://firebase.google.com/docs/cli)
- Java 21 ou mais novo
- Google Chrome

### Com os emuladores

Em um terminal, suba os emuladores e deixe rodando:

```bash
cd proanimal/firebase
npm install
npm run emuladores
```

Em outro terminal, grave os dados de exemplo e abra o app:

```bash
cd proanimal/firebase
npm run semear

cd ..
flutter pub get
flutter run -d chrome -t lib/emulator_main.dart
```

A conta fictícia para entrar na gestão está descrita em [docs/firebase.md](docs/firebase.md#rodar-sem-tocar-no-firebase-real-emuladores-locais).

### Com um projeto Firebase real

Os arquivos de configuração não são versionados. Configure o projeto seguindo [docs/firebase.md](docs/firebase.md) e então rode:

```bash
cd proanimal
dart pub global activate flutterfire_cli
flutterfire configure
flutter run -d chrome
```

## Testes e verificações

A partir de `proanimal/`:

```bash
flutter analyze                  # análise estática
flutter test                     # testes de tela e de código
(cd firebase && npm test)        # regras de segurança do Firestore
```

O `npm test` sobe o próprio emulador: pare o `npm run emuladores` antes de executá-lo.

## Catálogo do design system

```bash
cd proanimal
flutter run -d chrome -t lib/catalog_main.dart
```

## Estrutura

```text
docs/                  documentação do produto e do projeto
proanimal/
  lib/app/             app, rotas e marca
  lib/design_system/   tokens, tema e componentes
  lib/features/        funcionalidades (animais, adoções, doações, finanças...)
  lib/shared/          utilitários
  firebase/            regras do Firestore, testes das regras e emuladores
  test/                testes do app
```

## Documentação

| Assunto | Documento |
|---|---|
| Visão do produto | [docs/produto.md](docs/produto.md) |
| Stack, comandos, rotas e limitações | [docs/projeto.md](docs/projeto.md) |
| Design system | [docs/design-system.md](docs/design-system.md) |
| Firebase | [docs/firebase.md](docs/firebase.md) |
| Decisões de arquitetura | [docs/adr/](docs/adr/README.md) |
| Fluxo de trabalho e demandas | [docs/fluxo.md](docs/fluxo.md) e [docs/demandas/](docs/demandas/README.md) |
