/// Relógio do app. Os testes entregam um relógio controlável; em produção é o
/// relógio do navegador.
class AppClock {
  const AppClock([this.now = DateTime.now]);

  final DateTime Function() now;
}
