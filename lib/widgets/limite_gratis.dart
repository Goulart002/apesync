import 'package:flutter/material.dart';

import '../data/plano.dart';
import '../routes.dart';
import '../theme.dart';

/// Aviso de que a casa chegou ao limite da versão grátis, com o caminho
/// para o ApêSync Premium. Nada é apagado: só não dá para passar do limite.
Future<void> mostrarLimiteGratis(
  BuildContext context, {
  required String titulo,
  required String texto,
}) async {
  final verPremium = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.workspace_premium_outlined,
                size: 44, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(titulo,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(texto,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.muted)),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Conhecer o Premium'),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Agora não'),
            ),
          ],
        ),
      ),
    ),
  );
  if (verPremium == true && context.mounted) {
    await Navigator.pushNamed(context, Rotas.premium);
  }
}

Future<void> avisarLimiteDeTarefas(BuildContext context) => mostrarLimiteGratis(
      context,
      titulo: 'Limite de ${PlanoPremium.tarefasGratis} tarefas',
      texto: 'Na versão grátis, a casa pode ter até '
          '${PlanoPremium.tarefasGratis} tarefas abertas. As que já existem '
          'continuam funcionando. Para criar outra, exclua uma delas ou use o '
          'ApêSync Premium, com tarefas sem limite.',
    );

Future<void> avisarLimiteDeNotas(BuildContext context) => mostrarLimiteGratis(
      context,
      titulo: 'Limite de ${PlanoPremium.notasGratisPorMes} notas no mês',
      texto: 'Você já leu ${PlanoPremium.notasGratisPorMes} notas fiscais '
          'neste mês, o máximo da versão grátis. Dá para preencher o gasto à '
          'mão, sem limite, ou usar o ApêSync Premium para ler quantas notas '
          'quiser.',
    );
