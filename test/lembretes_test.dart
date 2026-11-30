import 'package:apesync/data/lembretes.dart';
import 'package:apesync/data/modelos.dart';
import 'package:flutter_test/flutter_test.dart';

Tarefa _t(String id, String? vez, DateTime proxima,
        {bool concluida = false, bool deleted = false}) =>
    Tarefa(
      id: id,
      casaId: 'c',
      titulo: 'Tarefa $id',
      responsavelId: vez,
      proxima: proxima,
      concluida: concluida,
      deleted: deleted,
    );

void main() {
  // Terça 17/11/2026, 08:00.
  final agora = DateTime(2026, 11, 17, 8);

  group('Lembretes de tarefas', () {
    test('Só as minhas, no dia da vez, no horário escolhido', () {
      final l = Lembretes.calcular(
        tarefas: [
          _t('lixo', 'eu', DateTime(2026, 11, 18)),
          _t('louca', 'bia', DateTime(2026, 11, 18)), // vez da Bia
          _t('compras', null, DateTime(2026, 11, 18)), // qualquer pessoa
        ],
        euId: 'eu',
        hora: 9,
        minuto: 30,
        agora: agora,
      );
      expect(l.length, 1);
      expect(l.single.quando, DateTime(2026, 11, 18, 9, 30));
      expect(l.single.texto, 'Tarefa lixo');
    });

    test('Hoje ainda avisa se o horário não passou; o que passou, não', () {
      List<Lembrete> calc(int hora) => Lembretes.calcular(
            tarefas: [_t('lixo', 'eu', DateTime(2026, 11, 17))],
            euId: 'eu',
            hora: hora,
            minuto: 0,
            agora: agora,
          );
      expect(calc(9).length, 1); // 09:00 > 08:00
      expect(calc(7), isEmpty); // 07:00 já passou
    });

    test('Ignora concluídas, excluídas e atrasadas', () {
      final l = Lembretes.calcular(
        tarefas: [
          _t('a', 'eu', DateTime(2026, 11, 20), concluida: true),
          _t('b', 'eu', DateTime(2026, 11, 20), deleted: true),
          _t('c', 'eu', DateTime(2026, 11, 10)), // atrasada
        ],
        euId: 'eu',
        hora: 9,
        minuto: 0,
        agora: agora,
      );
      expect(l, isEmpty);
    });

    test('Id estável por tarefa e diferente entre tarefas', () {
      expect(Lembretes.idDe('t-lixo'), Lembretes.idDe('t-lixo'));
      expect(Lembretes.idDe('t-lixo'), isNot(Lembretes.idDe('t-louca')));
      expect(Lembretes.idDe('t-lixo'), greaterThanOrEqualTo(1000));
    });
  });

  group('Preferências de notificação', () {
    test('Salva e lê de volta', () {
      const p = PreferenciasNotificacao(
          lembretes: false, hora: 20, minuto: 15, pagamentos: false);
      final lida = PreferenciasNotificacao.fromJson(p.toJson());
      expect(lida.lembretes, isFalse);
      expect(lida.horario, '20:15');
      expect(lida.pagamentos, isFalse);
      expect(lida.gastos, isTrue);
    });

    test('Sem nada salvo (ou texto inválido): tudo ligado às 09:00', () {
      for (final texto in [null, 'xyz']) {
        final p = PreferenciasNotificacao.fromJson(texto);
        expect(p.lembretes && p.gastos && p.pagamentos && p.tarefas, isTrue);
        expect(p.horario, '09:00');
      }
    });
  });
}
