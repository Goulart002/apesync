/// Plano da casa: grátis (com um banner de anúncio) ou ApêSync Premium.
///
/// Regras puras (sem tela nem banco), para dar para testar. Os preços são
/// os da proposta de monetização (docs/monetizacao.md).
class PlanoPremium {
  PlanoPremium._();

  /// Assinatura por casa, não por pessoa.
  static const precoMensalCentavos = 1990;
  static const precoAnualCentavos = 17990;

  /// Teste grátis antes da primeira cobrança: um mês, para a casa fechar
  /// as contas uma vez com tudo liberado.
  static const diasTeste = 30;

  /// Limites da versão grátis. Tarefas: quantas a casa pode ter abertas ao
  /// mesmo tempo. As que já existem continuam funcionando; só não dá para
  /// criar outra acima do limite.
  static const notasGratisPorMes = 5;
  static const tarefasGratis = 3;

  static bool podeCriarTarefa({required bool premium, required int abertas}) =>
      premium || abertas < tarefasGratis;

  static bool podeLerNota({required bool premium, required int lidasNoMes}) =>
      premium || lidasNoMes < notasGratisPorMes;

  /// Quantas leituras de nota ainda restam no mês, na versão grátis.
  static int notasRestantes(int lidasNoMes) =>
      (notasGratisPorMes - lidasNoMes).clamp(0, notasGratisPorMes);

  /// Nome do contador de notas do mês (muda de mês, começa do zero).
  static String chaveNotasDoMes(DateTime data) =>
      'notas_lidas_${data.year}-${data.month.toString().padLeft(2, '0')}';

  /// Quanto sai o ano no plano mensal menos o plano anual.
  static int get economiaAnualCentavos =>
      precoMensalCentavos * 12 - precoAnualCentavos;

  /// Parte de cada morador se a assinatura for dividida igualmente
  /// (arredondada para cima, para a soma cobrir o preço).
  static int parteMensalPorMorador(int moradores) {
    if (moradores <= 1) return precoMensalCentavos;
    return (precoMensalCentavos + moradores - 1) ~/ moradores;
  }

  /// O plano anual dividido pelos 12 meses (arredondado para cima).
  static int get anualPorMesCentavos => (precoAnualCentavos + 11) ~/ 12;

  /// Premium vale até [ate] (exclusive).
  static bool ativo(DateTime? ate, DateTime agora) =>
      ate != null && agora.isBefore(ate);

  /// Fim do teste grátis começando em [inicio].
  static DateTime fimDoTeste(DateTime inicio) =>
      inicio.add(const Duration(days: diasTeste));
}
