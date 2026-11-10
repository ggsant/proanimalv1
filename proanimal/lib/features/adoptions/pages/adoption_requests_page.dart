import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../design_system/design_system.dart';
import '../../../shared/load_state.dart';
import '../../animals/state/animals_controller.dart';
import '../models/adoption_request.dart';
import '../state/adoption_requests_controller.dart';
import '../widgets/adoption_request_dialog.dart';
import '../widgets/adoption_requests_list_items.dart';

/// Pedidos de adoção da gestão (`/admin/pedidos`): mesmo layout da lista de
/// animais (tabela no computador, cartões nas demais larguras).
class AdoptionRequestsPage extends StatelessWidget {
  const AdoptionRequestsPage({super.key});

  Future<void> _open(
    BuildContext context,
    AdoptionRequestsController controller,
    String Function(String) animalName,
    AdoptionRequest request,
  ) async {
    final result = await showDialog<AdoptionDialogResult>(
      context: context,
      builder: (_) => AdoptionRequestDialog(
        controller: controller,
        requestId: request.id,
        animalName: animalName,
      ),
    );
    if (result == AdoptionDialogResult.openAnimal && context.mounted) {
      context.go('/admin/animais/${request.animalId}/editar');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AdoptionRequestsController>();
    final animals = context.watch<AnimalsController>();
    final size = context.windowSize;

    String animalName(String id) {
      for (final a in animals.animals) {
        if (a.id == id) return a.name;
      }
      return animalNameOrFallback(null);
    }

    void open(AdoptionRequest r) => _open(context, controller, animalName, r);

    final state = controller.state;
    final requests = controller.requests;
    return PaPage(
      title: 'Pedidos de adoção',
      subtitle:
          'Pessoas que pediram para adotar um animal. Entre em contato pelo '
          'telefone ou e-mail informado e marque o andamento.',
      child: switch (state) {
        LoadStateLoading<List<AdoptionRequest>>() => Semantics(
          label: 'Carregando pedidos',
          liveRegion: true,
          child: Column(
            children: [
              for (var i = 0; i < 3; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: PaSpace.md),
                  child: PaSkeleton(height: 76, radius: PaRadii.md + 2),
                ),
            ],
          ),
        ),
        LoadStateError<List<AdoptionRequest>>() => PaEmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Não foi possível carregar os pedidos',
          message:
              'Verifique a conexão e tente de novo. Se o problema continuar, '
              'confira se sua conta está na lista de administradores.',
          action: PaButton(
            label: 'Tentar novamente',
            icon: Icons.refresh,
            onPressed: controller.start,
          ),
        ),
        LoadStateData<List<AdoptionRequest>>() when requests.isEmpty =>
          const PaEmptyState(
            icon: Icons.mail_outline,
            title: 'Nenhum pedido de adoção ainda',
            message:
                'Quando alguém pedir para adotar um animal disponível, o '
                'pedido aparece aqui.',
          ),
        LoadStateData<List<AdoptionRequest>>() =>
          size == PaWindowSize.expanded
              ? AdoptionRequestsTable(
                  requests: requests,
                  animalName: animalName,
                  animalsRequestedBy: controller.animalsRequestedBy,
                  onOpen: open,
                )
              : Column(
                  children: [
                    for (final request in requests)
                      Padding(
                        padding: const EdgeInsets.only(bottom: PaSpace.md),
                        child: AdoptionRequestCard(
                          request: request,
                          animalName: animalName(request.animalId),
                          animalsRequested: controller.animalsRequestedBy(
                            request.email,
                          ),
                          onOpen: () => open(request),
                        ),
                      ),
                  ],
                ),
      },
    );
  }
}
