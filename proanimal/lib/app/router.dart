import 'package:flutter/widgets.dart' show ValueKey;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../features/admin/admin_shell.dart';
import '../features/about/pages/about_page.dart';
import '../features/adoptions/data/adoption_repository.dart';
import '../features/adoptions/pages/adoption_requests_page.dart';
import '../features/adoptions/state/adoption_requests_controller.dart';
import '../features/animals/data/animal_repository.dart';
import '../features/animals/pages/animal_form_page.dart';
import '../features/animals/pages/animal_detail_page.dart';
import '../features/animals/pages/animals_list_page.dart';
import '../features/animals/state/animals_controller.dart';
import '../features/animals/state/published_animal_controller.dart';
import '../features/animals/state/published_animals_controller.dart';
import '../features/animals/state/unsaved_changes_guard.dart';
import '../features/donations/data/donation_catalog_repository.dart';
import '../features/donations/data/donation_repository.dart';
import '../features/donations/pages/donations_page.dart';
import '../features/donations/pages/how_to_help_page.dart';
import '../features/donations/state/donation_catalog_controller.dart';
import '../features/donations/state/donations_controller.dart';
import '../features/finance/data/finance_repository.dart';
import '../features/finance/pages/finance_page.dart';
import '../features/finance/pages/public_ledger_page.dart';
import '../features/finance/state/finance_controller.dart';
import '../features/finance/state/public_ledger_controller.dart';
import '../shared/app_clock.dart';
import '../features/auth/pages/login_page.dart';
import '../features/auth/state/auth_controller.dart';
import '../features/animals/pages/animals_catalog_page.dart';
import '../features/home/home_page.dart';
import 'not_found_page.dart';

/// Rotas do app (ADR 0004). Acesso à gestão exige login de administrador
/// (ADR 0006).
///
/// | Rota                         | Tela                                  |
/// |------------------------------|---------------------------------------|
/// | `/`                          | Home com os animais publicados        |
/// | `/animais/:id`               | Página de um animal publicado         |
/// | `/como-ajudar`               | Como ajudar (doar dinheiro e materiais) |
/// | `/sobre`                   | Sobre a ONG (público)                 |
/// | `/entrar`                    | Login do administrador                |
/// | `/admin`                     | Redireciona para `/admin/animais`     |
/// | `/admin/animais`             | Lista de animais                      |
/// | `/admin/animais/novo`        | Cadastro                              |
/// | `/admin/animais/:id/editar`  | Edição                                |
/// | `/admin/pedidos`             | Pedidos de adoção                     |
/// | `/admin/doacoes`            | Doações                               |
/// | `/admin/financas`          | Finanças (receitas e despesas)        |
/// | `/prestacao-de-contas`     | Prestação de contas (público)         |
GoRouter createRouter({
  required AuthController auth,
  required UnsavedChangesGuard guard,
  String initialLocation = '/',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: auth,
    errorBuilder: (context, state) => const NotFoundPage(),
    redirect: (context, state) {
      final path = state.uri.path;
      final inAdmin = path == '/admin' || path.startsWith('/admin/');

      if (inAdmin && !auth.isAdmin) {
        // "Sair" leva à home; sessão expirada ou sem login leva ao login e
        // depois volta para onde a pessoa queria ir.
        if (auth.takeLeftByChoice()) return '/';
        return Uri(
          path: '/entrar',
          queryParameters: {'voltar': state.uri.toString()},
        ).toString();
      }
      if (path == '/entrar' && auth.isAdmin) {
        return safeBackPath(state.uri.queryParameters['voltar']) ??
            '/admin/animais';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) =>
              PublishedAnimalsController(context.read<AnimalRepository>())
                ..start(),
          child: const HomePage(),
        ),
      ),
      GoRoute(
        path: '/animais',
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) =>
              PublishedAnimalsController(context.read<AnimalRepository>())
                ..start(),
          child: const AnimalsCatalogPage(),
        ),
      ),
      GoRoute(
        path: '/animais/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ChangeNotifierProvider(
            key: ValueKey('animal-publico-$id'),
            create: (context) =>
                PublishedAnimalController(context.read<AnimalRepository>(), id)
                  ..start(),
            child: const AnimalDetailPage(),
          );
        },
      ),
      GoRoute(
        path: '/como-ajudar',
        builder: (context, state) => MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) => DonationCatalogController(
                context.read<DonationCatalogRepository>(),
              )..start(),
            ),
            ChangeNotifierProvider(
              create: (context) =>
                  PublishedAnimalsController(context.read<AnimalRepository>())
                    ..start(),
            ),
          ],
          child: const HowToHelpPage(),
        ),
      ),
      GoRoute(path: '/sobre', builder: (context, state) => const AboutPage()),
      GoRoute(
        path: '/prestacao-de-contas',
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) => PublicLedgerController(
            context.read<FinanceRepository>(),
            clock: context.read<AppClock>(),
          )..start(),
          child: const PublicLedgerPage(),
        ),
      ),
      GoRoute(path: '/entrar', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/admin', redirect: (context, state) => '/admin/animais'),
      ShellRoute(
        builder: (context, state, child) => MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) =>
                  AnimalsController(context.read<AnimalRepository>())..start(),
            ),
            ChangeNotifierProvider(
              create: (context) =>
                  AdoptionRequestsController(context.read<AdoptionRepository>())
                    ..start(),
            ),
            ChangeNotifierProvider(
              create: (context) => DonationsController(
                context.read<DonationRepository>(),
                clock: context.read<AppClock>(),
              )..start(),
            ),
            ChangeNotifierProvider(
              create: (context) => DonationCatalogController(
                context.read<DonationCatalogRepository>(),
              )..start(),
            ),
            ChangeNotifierProvider(
              create: (context) => FinanceController(
                context.read<FinanceRepository>(),
                clock: context.read<AppClock>(),
              )..start(),
            ),
          ],
          child: AdminShell(child: child),
        ),
        routes: [
          GoRoute(
            path: '/admin/animais',
            builder: (context, state) => const AnimalsListPage(),
          ),
          GoRoute(
            path: '/admin/pedidos',
            builder: (context, state) => const AdoptionRequestsPage(),
          ),
          GoRoute(
            path: '/admin/doacoes',
            builder: (context, state) => const DonationsPage(),
          ),
          GoRoute(
            path: '/admin/financas',
            builder: (context, state) => const FinancePage(),
          ),
          GoRoute(
            path: '/admin/animais/novo',
            builder: (context, state) =>
                const AnimalFormPage(key: ValueKey('animal-novo')),
            // Pergunta ao formulário se pode sair (alterações não salvas).
            onExit: (context, state) => guard.canLeave(),
          ),
          GoRoute(
            path: '/admin/animais/:id/editar',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return AnimalFormPage(key: ValueKey('animal-$id'), animalId: id);
            },
            onExit: (context, state) => guard.canLeave(),
          ),
        ],
      ),
    ],
  );
}

/// Aceita o destino de volta depois do login só se for da própria gestão
/// (evita redirecionar para endereços de fora).
String? safeBackPath(String? back) {
  if (back == null || back.isEmpty) return null;
  final uri = Uri.tryParse(back);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  final path = uri.path;
  final isAdmin = path == '/admin' || path.startsWith('/admin/');
  if (!isAdmin || path.contains('//')) return null;
  return back;
}
