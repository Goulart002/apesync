import 'package:firebase_core/firebase_core.dart';

/// Firebase (avisos da casa por notificação).
///
/// Pegue em: Firebase → Configurações do projeto → Geral → Seus apps →
/// app Android br.com.apesync (ou abra o google-services.json dele):
///   - apiKey            -> "current_key"
///   - appId             -> "mobilesdk_app_id"  (1:...:android:...)
///   - messagingSenderId -> "project_number"
///   - projectId         -> "project_id"
///
/// Como o lib/config.dart, este arquivo fica com os valores de exemplo no
/// GitHub e cada um preenche o seu (git update-index --skip-worktree).
/// Sem ele preenchido o app funciona normal, só sem os avisos da casa.
/// Passo a passo no README, seção "Notificações".
class FirebaseConfig {
  static const options = FirebaseOptions(
    apiKey:
        String.fromEnvironment('FIREBASE_API_KEY', defaultValue: 'SUA-API-KEY'),
    appId:
        String.fromEnvironment('FIREBASE_APP_ID', defaultValue: 'SEU-APP-ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID',
        defaultValue: 'SEU-SENDER-ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID',
        defaultValue: 'SEU-PROJETO'),
  );

  static bool get configurado =>
      !options.apiKey.startsWith('SUA-') && !options.appId.startsWith('SEU-');
}
