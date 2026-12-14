import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config_anuncios.dart';
import '../routes.dart';
import '../services/anuncios.dart';
import '../theme.dart';

/// Banner do AdMob da versão grátis, no rodapé das abas Início e Gastos.
///
/// Fica fora das telas de dinheiro (novo gasto, acertos, PIX) para não haver
/// clique sem querer, e some no Premium. Se o anúncio não carregar (sem
/// internet, sem anúncio disponível), não ocupa espaço nenhum.
class BannerAnuncio extends StatefulWidget {
  const BannerAnuncio({super.key});

  @override
  State<BannerAnuncio> createState() => _BannerAnuncioState();
}

class _BannerAnuncioState extends State<BannerAnuncio> {
  BannerAd? _anuncio;
  bool _carregado = false;

  Anuncios get _anuncios => Anuncios.instance;

  @override
  void initState() {
    super.initState();
    _anuncios.premium.addListener(_mudouPlano);
    _carregar();
  }

  @override
  void dispose() {
    _anuncios.premium.removeListener(_mudouPlano);
    _anuncio?.dispose();
    super.dispose();
  }

  void _mudouPlano() {
    if (_anuncios.premium.value) {
      _descartar();
    } else {
      _carregar();
    }
  }

  void _descartar() {
    _anuncio?.dispose();
    _anuncio = null;
    if (_carregado && mounted) setState(() => _carregado = false);
  }

  Future<void> _carregar() async {
    _descartar();
    if (!_anuncios.suportado || _anuncios.premium.value) return;
    // Banner padrão (320 x 50): o menor formato, para não roubar espaço
    // da tela. O adaptativo "grande" ocupava quase 15% da altura.
    const tamanho = AdSize.banner;
    final anuncio = BannerAd(
      adUnitId: Platform.isIOS
          ? AnunciosConfig.bannerIos
          : AnunciosConfig.bannerAndroid,
      size: tamanho,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted || _anuncio != ad) {
            ad.dispose();
            return;
          }
          setState(() => _carregado = true);
        },
        onAdFailedToLoad: (ad, erro) {
          debugPrint('Banner não carregou: ${erro.message}');
          ad.dispose();
          if (mounted && _anuncio == ad) {
            setState(() {
              _anuncio = null;
              _carregado = false;
            });
          }
        },
      ),
    );
    _anuncio = anuncio;
    await anuncio.load();
  }

  @override
  Widget build(BuildContext context) {
    final anuncio = _anuncio;
    if (!_carregado || anuncio == null) return const SizedBox.shrink();
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 4, 0),
            child: Row(
              children: [
                const Text('Anúncio',
                    style: TextStyle(fontSize: 11, color: AppColors.hint)),
                const Spacer(),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  onPressed: () => Navigator.pushNamed(context, Rotas.premium),
                  child: const Text('Remover anúncios'),
                ),
              ],
            ),
          ),
          SizedBox(
            width: anuncio.size.width.toDouble(),
            height: anuncio.size.height.toDouble(),
            child: AdWidget(ad: anuncio),
          ),
        ],
      ),
    );
  }
}
