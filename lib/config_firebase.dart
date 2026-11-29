import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase (avisos da casa por notificação).
///
/// Pegue em: Firebase → Configurações do projeto → Geral → Seus apps:
///   - app Android br.com.apesync (ou o google-services.json dele):
///       apiKey -> "current_key", appId -> "mobilesdk_app_id" (1:...:android:...)
///   - app iOS br.com.apesync (ou o GoogleService-Info.plist dele):
///       iosApiKey -> "API_KEY", iosAppId -> "GOOGLE_APP_ID" (1:...:ios:...)
///   - messagingSenderId -> "project_number" (o mesmo nos dois)
///   - projectId         -> "project_id"     (o mesmo nos dois)
///
/// Como o lib/config.dart, este arquivo fica com os valores de exemplo no
/// GitHub e cada um preenche o seu (git update-index --skip-worktree).
/// Sem ele preenchido o app funciona normal, só sem os avisos da casa.
/// Passo a passo no README, seção "Notificações".
class FirebaseConfig {
  static const _senderId = String.fromEnvironment(
    'FIREBASE_SENDER_ID',
    defaultValue: 'SEU-SENDER-ID',
  );
  static const _projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'SEU-PROJETO',
  );

  static const android = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_API_KEY',
      defaultValue: 'SUA-API-KEY',
    ),
    appId: String.fromEnvironment(
      'FIREBASE_APP_ID',
      defaultValue: 'SEU-APP-ID',
    ),
    messagingSenderId: _senderId,
    projectId: _projectId,
  );

  static const ios = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_IOS_API_KEY',
      defaultValue: 'SUA-API-KEY-IOS',
    ),
    appId: String.fromEnvironment(
      'FIREBASE_IOS_APP_ID',
      defaultValue: 'SEU-APP-ID-IOS',
    ),
    messagingSenderId: _senderId,
    projectId: _projectId,
    iosBundleId: 'br.com.apesync',
  );

  static FirebaseOptions get options =>
      defaultTargetPlatform == TargetPlatform.iOS ? ios : android;

  static bool get configurado =>
      !options.apiKey.startsWith('SUA-') && !options.appId.startsWith('SEU-');
}
