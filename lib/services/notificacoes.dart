import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../config_firebase.dart';
import '../data/app_data.dart';
import '../data/lembretes.dart';

/// Notificações do app:
/// - **Lembretes de tarefas**: agendados no próprio celular (funcionam
///   offline), reagendados sempre que as tarefas mudam.
/// - **Avisos da casa** (gasto lançado, pagamento, tarefa feita no seu
///   lugar, sua vez): chegam pelo Firebase. O app registra este celular no
///   servidor (registrar_aparelho) e, depois de sincronizar, pede à função
///   `notificar` do Supabase que avise os outros moradores.
class Notificacoes {
  Notificacoes._();
  static final instance = Notificacoes._();

  final _local = FlutterLocalNotificationsPlugin();
  bool _iniciado = false;
  bool _conectado = false;
  String? _token;
  Timer? _espera;

  /// Avisos da casa disponíveis (Firebase configurado e iniciado). O
  /// Firebase termina de iniciar alguns segundos depois de o app abrir: a tela
  /// de Ajustes escuta [pushPronto] para não ficar com o valor antigo.
  final pushPronto = ValueNotifier<bool>(false);
  bool get pushDisponivel => pushPronto.value;

  static const _canalAvisos = AndroidNotificationChannel(
    'avisos',
    'Avisos da casa',
    description: 'Gastos, pagamentos e tarefas dos outros moradores',
    importance: Importance.high,
  );
  static const _canalLembretes = AndroidNotificationChannel(
    'lembretes',
    'Lembretes de tarefas',
    description: 'Avisa no dia em que é a sua vez',
    importance: Importance.high,
  );

  bool get _suportado => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _local.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _local.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

  /// Uma vez, ao abrir o app.
  Future<void> iniciar() async {
    if (_iniciado || !_suportado) return;
    _iniciado = true;
    try {
      tzdata.initializeTimeZones();
      try {
        final fuso = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(fuso.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
      }
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          // No iPhone a permissão é pedida depois do login (pedirPermissao).
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
      );
      await _android?.createNotificationChannel(_canalAvisos);
      await _android?.createNotificationChannel(_canalLembretes);
    } catch (e) {
      debugPrint('Notificações locais indisponíveis: $e');
    }
    await _iniciarFirebase();
  }

  Future<void> _iniciarFirebase() async {
    if (!FirebaseConfig.configurado) return;
    try {
      await Firebase.initializeApp(options: FirebaseConfig.options);
      if (Platform.isIOS) {
        // iPhone: com o app aberto o próprio sistema mostra o aviso.
        await FirebaseMessaging.instance
            .setForegroundNotificationPresentationOptions(
                alert: true, badge: true, sound: true);
      } else {
        // Com o app aberto o Android não mostra o aviso sozinho: mostramos.
        FirebaseMessaging.onMessage.listen(_mostrarAviso);
      }
      FirebaseMessaging.instance.onTokenRefresh.listen((t) {
        _token = t;
        registrarAparelho();
      });
      pushPronto.value = true;
    } catch (e) {
      debugPrint('Firebase indisponível: $e');
    }
  }

  void _mostrarAviso(RemoteMessage m) {
    final n = m.notification;
    if (n == null) return;
    _local.show(
      id: m.messageId.hashCode & 0x3ff, // < 1000: não bate com lembretes
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _canalAvisos.id,
          _canalAvisos.name,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  /// Depois do login (ou ao abrir já logado): registra o celular, pede
  /// permissão na primeira vez e mantém os lembretes em dia.
  Future<void> conectar() async {
    if (!_suportado) return;
    await iniciar();
    final data = AppData.instance;
    if (!_conectado) {
      _conectado = true;
      data.addListener(_reagendarDepois);
    }
    await _pedirPermissaoUmaVez();
    _reagendarDepois();
    await registrarAparelho();
  }

  /// Ao sair da conta: para de avisar este celular e apaga os lembretes.
  /// Precisa ser chamado ANTES do signOut (o servidor confere a conta).
  Future<void> desconectar() async {
    if (!_suportado) return;
    if (_conectado) {
      AppData.instance.removeListener(_reagendarDepois);
      _conectado = false;
    }
    _espera?.cancel();
    await _cancelarLembretes();
    final token = _token;
    if (token == null) return;
    try {
      await Supabase.instance.client
          .rpc('esquecer_aparelho', params: {'p_token': token});
    } catch (_) {
      // Sem internet: na próxima conta que entrar aqui o servidor troca o
      // dono do aparelho (registrar_aparelho).
    }
  }

  // ---------------------------------------------------------------------
  // Permissão
  // ---------------------------------------------------------------------

  Future<void> _pedirPermissaoUmaVez() async {
    final data = AppData.instance;
    if (await data.lerMeta('notificacoes_pediu') == '1') return;
    await data.gravarMeta('notificacoes_pediu', '1');
    await pedirPermissao();
  }

  /// Mostra o pedido do sistema (Android 13+ / iPhone).
  Future<bool> pedirPermissao() async {
    if (!_suportado) return false;
    try {
      if (Platform.isAndroid) {
        return await _android?.requestNotificationsPermission() ?? false;
      }
      return await _ios?.requestPermissions(
              alert: true, badge: true, sound: true) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// null = não dá para saber.
  Future<bool?> permitidas() async {
    if (!_suportado) return null;
    try {
      if (Platform.isAndroid) return await _android?.areNotificationsEnabled();
      return (await _ios?.checkPermissions())?.isEnabled;
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------
  // Avisos da casa (Firebase)
  // ---------------------------------------------------------------------

  /// Diz ao servidor que este celular é da conta logada e quais avisos quer.
  Future<void> registrarAparelho() async {
    if (!pushDisponivel) return;
    if (Supabase.instance.client.auth.currentUser == null) return;
    try {
      // iPhone: o Firebase só dá o token depois que a Apple libera o push
      // para este aparelho (chave APNs no Firebase). Sem isso, não avisa.
      if (Platform.isIOS && !await _apnsPronto()) return;
      _token ??= await FirebaseMessaging.instance.getToken();
      final token = _token;
      if (token == null) return;
      final p = await AppData.instance.lerPreferenciasNotificacao();
      await Supabase.instance.client.rpc('registrar_aparelho', params: {
        'p_token': token,
        'p_plataforma': Platform.isIOS ? 'ios' : 'android',
        'p_gastos': p.gastos,
        'p_pagamentos': p.pagamentos,
        'p_tarefas': p.tarefas,
      });
    } catch (e) {
      debugPrint('Não registrou o aparelho para avisos: $e');
    }
  }

  /// O token da Apple chega alguns instantes depois de abrir o app.
  Future<bool> _apnsPronto() async {
    for (var i = 0; i < 5; i++) {
      if (await FirebaseMessaging.instance.getAPNSToken() != null) return true;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return false;
  }

  // ---------------------------------------------------------------------
  // Lembretes de tarefas (agendados no celular)
  // ---------------------------------------------------------------------

  void _reagendarDepois() {
    _espera?.cancel();
    _espera = Timer(const Duration(seconds: 2), reagendarLembretes);
  }

  Future<void> _cancelarLembretes() async {
    try {
      for (final p in await _local.pendingNotificationRequests()) {
        await _local.cancel(id: p.id);
      }
    } catch (_) {}
  }

  Future<void> reagendarLembretes() async {
    if (!_iniciado) return;
    final data = AppData.instance;
    await _cancelarLembretes();
    if (!data.temCasa) return;
    final p = await data.lerPreferenciasNotificacao();
    if (!p.lembretes) return;
    final lista = Lembretes.calcular(
      tarefas: data.tarefas,
      euId: data.euId,
      hora: p.hora,
      minuto: p.minuto,
      agora: DateTime.now(),
    );
    for (final l in lista.take(50)) {
      try {
        await _local.zonedSchedule(
          id: l.id,
          scheduledDate: tz.TZDateTime.from(l.quando, tz.local),
          title: l.titulo,
          body: l.texto,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _canalLembretes.id,
              _canalLembretes.name,
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: const DarwinNotificationDetails(),
          ),
        );
      } catch (e) {
        debugPrint('Lembrete não agendado: $e');
      }
    }
  }
}
