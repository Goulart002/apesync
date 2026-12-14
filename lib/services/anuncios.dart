import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../data/app_data.dart';
import '../data/plano.dart';

/// Anúncios da versão grátis e o ApêSync Premium (demonstração).
///
/// - O SDK do AdMob é iniciado uma vez, ao abrir o app.
/// - [premium] diz se os anúncios estão desligados. Nesta demonstração o
///   Premium é ligado na tela Premium, sem cobrança, e vale só neste
///   celular e nesta conta (fica no banco local, chave `premium_demo_ate`).
///   Na versão da loja ele viria da compra na Google Play / App Store e
///   valeria para a casa toda (ver docs/monetizacao.md).
/// - Também conta as notas fiscais lidas no mês, para o limite da versão
///   grátis (PlanoPremium.notasGratisPorMes). A contagem fica neste celular.
class Anuncios {
  Anuncios._();
  static final instance = Anuncios._();

  static const _chave = 'premium_demo_ate';

  bool _iniciado = false;

  /// true = sem anúncios. A barra de anúncio escuta.
  final premium = ValueNotifier<bool>(false);
  DateTime? premiumAte;

  bool get suportado => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Uma vez, ao abrir o app.
  Future<void> iniciar() async {
    if (_iniciado || !suportado) return;
    _iniciado = true;
    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      debugPrint('AdMob indisponível: $e');
    }
  }

  /// Lê o Premium da conta logada (chamado ao abrir a tela principal).
  Future<void> carregar() async {
    final texto = await AppData.instance.lerMeta(_chave);
    premiumAte = texto == null ? null : DateTime.tryParse(texto);
    premium.value = PlanoPremium.ativo(premiumAte, DateTime.now());
  }

  /// Notas fiscais lidas neste mês, nesta conta e neste celular.
  Future<int> notasLidasNoMes() async {
    final chave = PlanoPremium.chaveNotasDoMes(DateTime.now());
    return int.tryParse(await AppData.instance.lerMeta(chave) ?? '') ?? 0;
  }

  /// Soma uma leitura e devolve o total do mês.
  Future<int> registrarNotaLida() async {
    final total = await notasLidasNoMes() + 1;
    await AppData.instance
        .gravarMeta(PlanoPremium.chaveNotasDoMes(DateTime.now()), '$total');
    return total;
  }

  /// Demonstração: liga o Premium pelo período de teste grátis.
  Future<void> comecarTeste() async {
    premiumAte = PlanoPremium.fimDoTeste(DateTime.now());
    await AppData.instance.gravarMeta(_chave, premiumAte!.toIso8601String());
    premium.value = true;
  }

  /// Demonstração: volta para o plano grátis (com anúncios).
  Future<void> voltarParaGratis() async {
    premiumAte = null;
    await AppData.instance.gravarMeta(_chave, '');
    premium.value = false;
  }
}
