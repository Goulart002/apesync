import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Páginas públicas do app, exigidas pela Google Play e pela App Store
/// (o mesmo endereço vai na ficha de cada loja). O texto fica em docs/.
class LinksApp {
  LinksApp._();

  static const privacidade =
      'https://github.com/Goulart002/apesync/blob/main/docs/privacidade.md';
  static const excluirConta =
      'https://github.com/Goulart002/apesync/blob/main/docs/excluir-conta.md';

  /// Abre no navegador do celular; avisa se não der.
  static Future<void> abrir(BuildContext context, String url) async {
    final avisos = ScaffoldMessenger.of(context);
    var abriu = false;
    try {
      abriu =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!abriu) {
      avisos.showSnackBar(
          SnackBar(content: Text('Não deu para abrir o navegador. $url')));
    }
  }
}
