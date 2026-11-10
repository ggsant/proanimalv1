import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../models/adoption_application.dart';
import '../state/adoption_form_controller.dart';
import 'adoption_input_formatters.dart';

/// Formulário "Quero adotar": nome completo, telefone, e-mail e a pergunta
/// sobre o animal. Sem login. Mostra a confirmação depois do envio.
class AdoptionForm extends StatefulWidget {
  const AdoptionForm({
    super.key,
    required this.controller,
    required this.animalName,
  });

  final AdoptionFormController controller;
  final String animalName;

  @override
  State<AdoptionForm> createState() => _AdoptionFormState();
}

class _AdoptionFormState extends State<AdoptionForm> {
  final Map<AdoptionField, FocusNode> _focus = {
    for (final f in AdoptionField.values) f: FocusNode(),
  };

  @override
  void dispose() {
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final invalid = await widget.controller.submit();
    if (invalid != null) _focus[invalid]!.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final pa = context.pa;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        if (c.isSent) {
          return PaBanner(
            tone: PaTone.success,
            title: 'Pedido enviado.',
            message:
                'Recebemos o seu pedido para adotar ${widget.animalName}. O '
                'Grupo ProAnimal entrará em contato pelo telefone ou e-mail '
                'informados.',
          );
        }
        return PaFormSection(
          title: 'Quero adotar ${widget.animalName}',
          description: 'Preencha os dados abaixo. Não é preciso criar conta.',
          children: [
            PaTextField(
              label: 'Nome completo',
              isRequired: true,
              focusNode: _focus[AdoptionField.name],
              enabled: !c.isSending,
              maxLength: AdoptionLimits.nameMax + 20,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              errorText: c.errorFor(AdoptionField.name),
              onChanged: c.setName,
            ),
            PaTextField(
              label: 'Telefone',
              isRequired: true,
              hint: '(16) 99999-9999',
              helper: 'Com DDD. Pode ser o número do WhatsApp.',
              inputFormatters: const [PhoneInputFormatter()],
              focusNode: _focus[AdoptionField.phone],
              enabled: !c.isSending,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              textInputAction: TextInputAction.next,
              errorText: c.errorFor(AdoptionField.phone),
              onChanged: c.setPhone,
            ),
            PaTextField(
              label: 'E-mail',
              isRequired: true,
              // Sem espaços e em minúsculas, como o e-mail é guardado.
              inputFormatters: const [EmailInputFormatter()],
              hint:
                  'nome@'
                  'provedor.com',
              focusNode: _focus[AdoptionField.email],
              enabled: !c.isSending,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              errorText: c.errorFor(AdoptionField.email),
              onChanged: c.setEmail,
            ),
            PaTextField(
              label: AdoptionTexts.messageQuestion,
              isRequired: true,
              focusNode: _focus[AdoptionField.message],
              enabled: !c.isSending,
              minLines: 4,
              maxLines: 8,
              counterText:
                  '${c.message.trim().length}/${AdoptionLimits.messageMax}',
              errorText: c.errorFor(AdoptionField.message),
              onChanged: c.setMessage,
            ),
            // Campo-isca (RF-15): fora da tela, sem foco e sem leitura de
            // tela. Pessoas nunca o veem; só um robô o preencheria.
            ExcludeSemantics(
              child: ExcludeFocus(
                child: SizedBox(
                  height: 0,
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      onChanged: c.setWebsite,
                      autofillHints: const [AutofillHints.url],
                    ),
                  ),
                ),
              ),
            ),
            Text(AdoptionTexts.privacy, style: pa.text.bodySmall),
            if (c.submitError != null)
              PaBanner(tone: PaTone.error, message: c.submitError!),
            PaButton(
              label: 'Enviar pedido',
              icon: Icons.send_outlined,
              isLoading: c.isSending,
              loadingLabel: 'Enviando…',
              onPressed: _submit,
            ),
          ],
        );
      },
    );
  }
}
