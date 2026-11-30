/// Login com Google: IDs de cliente criados no Google Cloud (Google Auth
/// Platform → Clientes).
///
/// - [webClientId]: cliente do tipo **Aplicativo da Web** (o mesmo colado no
///   Supabase → Authentication → Providers → Google). Vale para Android e
///   iPhone: é para ele que o Google emite o token entregue ao Supabase.
/// - [iosClientId]: cliente do tipo **iOS** (ID do pacote br.com.apesync).
///   Só o iPhone usa; o mesmo valor, ao contrário, vai em
///   ios/Runner/Info.plist (CFBundleURLSchemes).
///
/// Não são segredos (vão dentro de todo app instalado), por isso ficam no
/// repositório e valem para a equipe toda. O segredo do cliente fica só no
/// Supabase, nunca aqui.
///
/// Para testar com outro projeto: --dart-define=GOOGLE_WEB_CLIENT_ID=...
/// e --dart-define=GOOGLE_IOS_CLIENT_ID=...
/// Passo a passo no README, seção "Login com Google".
class GoogleConfig {
  static const webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '672831525600-ccjepsth5v8r9gbufj1adpqi6dnq2prd.apps.googleusercontent.com',
  );

  static const iosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue:
        '672831525600-tort8trcr99q4sttak5bvr1tej01s46a.apps.googleusercontent.com',
  );

  static bool get configurado => !webClientId.startsWith('SEU-CLIENT-ID');

  static bool get iosConfigurado =>
      configurado && !iosClientId.startsWith('SEU-CLIENT-ID');
}
