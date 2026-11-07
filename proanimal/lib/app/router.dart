import 'package:flutter/widgets.dart' show ValueKey;
import 'package:go_router/go_router.dart';

import '../features/admin/admin_shell.dart';
import '../features/animals/pages/animal_form_page.dart';
import '../features/animals/pages/animals_list_page.dart';
import '../features/animals/state/unsaved_changes_guard.dart';
import '../features/home/home_page.dart';
import 'not_found_page.dart';

/// Rotas do app (ver ADR 0004).
///
/// | Rota                         | Tela                                  |
/// |------------------------------|---------------------------------------|
/// | `/`                          | Home pública                          |
/// | `/admin`                     | Redireciona para `/admin/animais`     |
/// | `/admin/animais`             | Lista de animais                      |
/// | `/admin/animais/novo`        | Cadastro                              |
/// | `/admin/animais/:id/editar`  | Edição                                |
///
/// O acesso a `/admin` é aberto nesta etapa (sem login).
GoRouter createRouter({
  required UnsavedChangesGuard guard,
  String initialLocation = '/',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
      GoRoute(path: '/admin', redirect: (context, state) => '/admin/animais'),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/admin/animais',
            builder: (context, state) => const AnimalsListPage(),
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
