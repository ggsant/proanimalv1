import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design_system/design_system.dart';

/// Página mostrada quando o endereço não existe.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PaPublicHeader(onBrandPressed: () => context.go('/')),
          Expanded(
            child: SingleChildScrollView(
              child: PaContentContainer(
                child: PaEmptyState(
                  icon: Icons.search_off,
                  title: 'Página não encontrada',
                  message: 'O endereço que você abriu não existe neste site.',
                  action: PaButton(
                    label: 'Ir para o início',
                    onPressed: () => context.go('/'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
