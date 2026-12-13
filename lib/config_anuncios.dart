/// Anúncios (Google AdMob) da versão grátis.
///
/// Os valores abaixo são os **IDs de teste oficiais do Google**: mostram um
/// anúncio de exemplo marcado "Test Ad", não geram receita e não precisam de
/// conta no AdMob. Podem ficar no repositório.
///
/// Para publicar: crie o app no AdMob (admob.google.com), crie um bloco de
/// anúncio do tipo **Banner** para Android e outro para iPhone e passe os IDs
/// na hora de gerar o app:
///   flutter build appbundle --dart-define=ADMOB_BANNER_ANDROID=ca-app-pub-...
/// O ID do **app** no AdMob vai em android/app/src/main/AndroidManifest.xml
/// e ios/Runner/Info.plist (GADApplicationIdentifier). Ver docs/monetizacao.md.
class AnunciosConfig {
  static const bannerAndroid = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111',
  );
  static const bannerIos = String.fromEnvironment(
    'ADMOB_BANNER_IOS',
    defaultValue: 'ca-app-pub-3940256099942544/2934735716',
  );

  /// true enquanto estiver com os IDs de teste do Google.
  static bool get deTeste =>
      bannerAndroid.startsWith('ca-app-pub-3940256099942544/') &&
      bannerIos.startsWith('ca-app-pub-3940256099942544/');
}
