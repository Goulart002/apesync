import 'dart:convert';

import 'modelos.dart';

/// O que a pessoa quer receber neste celular (Ajustes → Notificações).
/// Fica no banco local (tabela meta); os três "avisos" também vão para o
/// servidor, que decide para quem mandar (tabela dispositivos).
class PreferenciasNotificacao {
  /// Lembrete no dia em que é a sua vez de uma tarefa (agendado no celular).
  final bool lembretes;
  final int hora;
  final int minuto;

  /// Avisos do que os outros moradores fizeram (Firebase).
  final bool gastos;
  final bool pagamentos;
  final bool tarefas;

  const PreferenciasNotificacao({
    this.lembretes = true,
    this.hora = 9,
    this.minuto = 0,
    this.gastos = true,
    this.pagamentos = true,
    this.tarefas = true,
  });

  PreferenciasNotificacao copia({
    bool? lembretes,
    int? hora,
    int? minuto,
    bool? gastos,
    bool? pagamentos,
    bool? tarefas,
  }) =>
      PreferenciasNotificacao(
        lembretes: lembretes ?? this.lembretes,
        hora: hora ?? this.hora,
        minuto: minuto ?? this.minuto,
        gastos: gastos ?? this.gastos,
        pagamentos: pagamentos ?? this.pagamentos,
        tarefas: tarefas ?? this.tarefas,
      );

  String get horario =>
      '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

  String toJson() => jsonEncode({
        'lembretes': lembretes,
        'hora': hora,
        'minuto': minuto,
        'gastos': gastos,
        'pagamentos': pagamentos,
        'tarefas': tarefas,
      });

  /// Texto salvo inválido ou ausente = padrão (tudo ligado, 09:00).
  factory PreferenciasNotificacao.fromJson(String? texto) {
    const padrao = PreferenciasNotificacao();
    if (texto == null) return padrao;
    try {
      final m = jsonDecode(texto) as Map<String, dynamic>;
      return PreferenciasNotificacao(
        lembretes: m['lembretes'] as bool? ?? padrao.lembretes,
        hora: m['hora'] as int? ?? padrao.hora,
        minuto: m['minuto'] as int? ?? padrao.minuto,
        gastos: m['gastos'] as bool? ?? padrao.gastos,
        pagamentos: m['pagamentos'] as bool? ?? padrao.pagamentos,
        tarefas: m['tarefas'] as bool? ?? padrao.tarefas,
      );
    } catch (_) {
      return padrao;
    }
  }
}

/// Um lembrete agendado no celular.
class Lembrete {
  final int id;
  final DateTime quando;
  final String titulo;
  final String texto;
  const Lembrete(this.id, this.quando, this.titulo, this.texto);
}

class Lembretes {
  Lembretes._();

  /// Um lembrete para cada tarefa em que é a SUA vez, no dia da próxima vez,
  /// no horário escolhido. Só datas futuras (o que já passou não avisa).
  static List<Lembrete> calcular({
    required List<Tarefa> tarefas,
    required String euId,
    required int hora,
    required int minuto,
    required DateTime agora,
  }) {
    final lista = <Lembrete>[];
    for (final t in tarefas) {
      if (t.deleted || t.concluida || euId.isEmpty) continue;
      if (t.responsavelId != euId) continue;
      final d = t.proxima;
      final quando = DateTime(d.year, d.month, d.day, hora, minuto);
      if (!quando.isAfter(agora)) continue;
      lista.add(Lembrete(idDe(t.id), quando, 'Hoje é sua vez', t.titulo));
    }
    lista.sort((a, b) => a.quando.compareTo(b.quando));
    return lista;
  }

  /// Id estável da notificação de uma tarefa (o Android pede um int).
  /// Fica acima de 1000 para não bater com os avisos da casa.
  static int idDe(String tarefaId) {
    var h = 0;
    for (final c in tarefaId.codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    return 1000 + h % 1000000000;
  }
}
