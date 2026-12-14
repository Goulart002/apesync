import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/plano.dart';
import '../services/anuncios.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// ApêSync Premium (demonstração da proposta de monetização).
///
/// Mostra o plano por casa, os preços e quanto sai por morador. "Começar
/// teste grátis" desliga os anúncios e os limites só neste celular:
/// nenhuma cobrança é feita. Na versão da loja o pagamento seria pela Google Play / App Store
/// (ver docs/monetizacao.md).
class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  bool _anual = true;
  bool _salvando = false;

  Anuncios get _anuncios => Anuncios.instance;

  Future<void> _comecar() async {
    setState(() => _salvando = true);
    await _anuncios.comecarTeste();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Premium ativado (demonstração): sem anúncios e sem limites')));
    Navigator.pop(context);
  }

  Future<void> _voltarParaGratis() async {
    setState(() => _salvando = true);
    await _anuncios.voltarParaGratis();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('De volta ao plano grátis (demonstração)')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final moradores = AppData.instance.moradores.length;
    final ativo = _anuncios.premium.value;
    final ate = _anuncios.premiumAte;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SquareIconButton(
                  icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                AppLogo(size: 48),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ApêSync Premium',
                          style: TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w700)),
                      Text('Um plano para a casa toda',
                          style:
                              TextStyle(fontSize: 14, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppCard(
              color: AppColors.amberLight,
              border: Border.all(color: AppColors.amberLight),
              padding: const EdgeInsets.all(12),
              child: const Row(
                children: [
                  Icon(Icons.science_outlined, color: AppColors.amber),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Demonstração: nenhuma cobrança é feita e o Premium '
                      'vale só neste celular. Na versão da loja, o pagamento '
                      'é pela Google Play ou App Store e vale para a casa '
                      'toda.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SectionHeader('O que o Premium libera'),
            const AppCard(
              child: Column(
                children: [
                  _Beneficio(
                      Icons.document_scanner_outlined,
                      'Scanner de nota fiscal ilimitado',
                      'Na versão grátis: '
                          '${PlanoPremium.notasGratisPorMes} notas por mês'),
                  _Beneficio(
                      Icons.checklist,
                      'Tarefas da casa ilimitadas',
                      'Com rodízio, placar e lembretes. Na versão grátis: '
                          'até ${PlanoPremium.tarefasGratis} tarefas'),
                  _Beneficio(Icons.block, 'Sem anúncios',
                      'Para todos os moradores da casa'),
                  _Beneficio(
                      Icons.insights_outlined,
                      'Relatórios do mês e exportação',
                      'Gráficos por categoria e planilha',
                      emBreve: true),
                ],
              ),
            ),
            const SectionHeader('Sempre grátis, sem limite'),
            const AppCard(
              child: Column(
                children: [
                  _Beneficio(Icons.receipt_long_outlined, 'Divisão de contas',
                      'E o resumo de quanto cada um deve'),
                  _Beneficio(Icons.pix, 'Pagamentos com PIX',
                      'Chave, copia e cola e QR code'),
                ],
              ),
            ),
            if (ativo) ..._premiumAtivo(ate) else ..._escolherPlano(moradores),
          ],
        ),
      ),
    );
  }

  List<Widget> _escolherPlano(int moradores) {
    final parte = PlanoPremium.parteMensalPorMorador(moradores);
    return [
      const SectionHeader('Escolha o plano'),
      _Plano(
        titulo: 'Anual',
        preco: '${formatarReais(PlanoPremium.precoAnualCentavos)} por ano',
        detalhe: 'Sai ${formatarReais(PlanoPremium.anualPorMesCentavos)} por '
            'mês · economize '
            '${formatarReais(PlanoPremium.economiaAnualCentavos)}',
        selo: 'Mais vantajoso',
        escolhido: _anual,
        onTap: () => setState(() => _anual = true),
      ),
      const SizedBox(height: 10),
      _Plano(
        titulo: 'Mensal',
        preco: '${formatarReais(PlanoPremium.precoMensalCentavos)} por mês',
        detalhe: 'Cancele quando quiser',
        escolhido: !_anual,
        onTap: () => setState(() => _anual = false),
      ),
      const SizedBox(height: 14),
      AppCard(
        color: AppColors.primaryLight,
        border: Border.all(color: AppColors.primaryLight),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.groups_outlined, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                moradores > 1
                    ? 'O administrador assina e a casa divide: com $moradores '
                        'moradores, o plano mensal sai ${formatarReais(parte)} '
                        'por pessoa. É só lançar a assinatura como gasto fixo.'
                    : 'O administrador assina e a casa divide: quando mais '
                        'gente entrar, o valor é repartido entre todos.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: _salvando ? null : _comecar,
        child: Text('Começar ${PlanoPremium.diasTeste} dias grátis'),
      ),
      const SizedBox(height: 8),
      const Text(
        'Depois do teste, a assinatura renova pela loja até você cancelar. '
        'Se cancelar, a casa volta para a versão grátis sem perder nada.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, color: AppColors.muted),
      ),
    ];
  }

  List<Widget> _premiumAtivo(DateTime? ate) {
    final data = ate == null
        ? ''
        : ' até ${ate.day.toString().padLeft(2, '0')}/'
            '${ate.month.toString().padLeft(2, '0')}';
    return [
      const SizedBox(height: 20),
      AppCard(
        color: AppColors.positiveLight,
        border: Border.all(color: AppColors.positiveLight),
        child: Row(
          children: [
            const Icon(Icons.verified, color: AppColors.positive),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Premium ativo$data (teste grátis)',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      OutlinedButton(
        onPressed: _salvando ? null : _voltarParaGratis,
        child: const Text('Voltar para o plano grátis'),
      ),
    ];
  }
}

class _Beneficio extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String? subtitulo;
  final bool emBreve;
  const _Beneficio(this.icone, this.titulo, this.subtitulo,
      {this.emBreve = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icone, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                if (subtitulo != null)
                  Text(subtitulo!,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.muted)),
              ],
            ),
          ),
          if (emBreve)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('em breve',
                  style: TextStyle(fontSize: 11, color: AppColors.muted)),
            ),
        ],
      ),
    );
  }
}

class _Plano extends StatelessWidget {
  final String titulo;
  final String preco;
  final String detalhe;
  final String? selo;
  final bool escolhido;
  final VoidCallback onTap;
  const _Plano({
    required this.titulo,
    required this.preco,
    required this.detalhe,
    required this.escolhido,
    required this.onTap,
    this.selo,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AppCard(
        border: Border.all(
            color: escolhido ? AppColors.primary : AppColors.border,
            width: escolhido ? 2 : 1),
        child: Row(
          children: [
            Icon(
                escolhido ? Icons.radio_button_checked : Icons.radio_button_off,
                color: escolhido ? AppColors.primary : AppColors.hint),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(titulo,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      if (selo != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(selo!,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(preco, style: const TextStyle(fontSize: 14)),
                  Text(detalhe,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
