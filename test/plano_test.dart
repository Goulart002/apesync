import 'package:apesync/data/plano.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlanoPremium', () {
    test('preços da proposta', () {
      expect(PlanoPremium.precoMensalCentavos, 1990);
      expect(PlanoPremium.precoAnualCentavos, 17990);
      expect(PlanoPremium.diasTeste, 14);
    });

    test('plano anual economiza R\$ 58,90 no ano', () {
      // 12 x 19,90 = 238,80; 238,80 - 179,90 = 58,90
      expect(PlanoPremium.economiaAnualCentavos, 5890);
      // 179,90 / 12 = 14,99... → 15,00 arredondando para cima
      expect(PlanoPremium.anualPorMesCentavos, 1500);
    });

    test('parte de cada morador cobre o preço (arredonda para cima)', () {
      expect(PlanoPremium.parteMensalPorMorador(1), 1990);
      expect(PlanoPremium.parteMensalPorMorador(2), 995);
      expect(PlanoPremium.parteMensalPorMorador(3), 664); // 663,33...
      expect(PlanoPremium.parteMensalPorMorador(4), 498); // 497,5
      expect(PlanoPremium.parteMensalPorMorador(0), 1990);
      for (var n = 1; n <= 12; n++) {
        expect(PlanoPremium.parteMensalPorMorador(n) * n,
            greaterThanOrEqualTo(PlanoPremium.precoMensalCentavos));
      }
    });

    test('Premium ativo só antes do fim', () {
      final agora = DateTime(2026, 12, 11, 10);
      final fim = PlanoPremium.fimDoTeste(agora);
      expect(fim, DateTime(2026, 12, 25, 10));
      expect(PlanoPremium.ativo(fim, agora), isTrue);
      expect(PlanoPremium.ativo(fim, fim), isFalse);
      expect(PlanoPremium.ativo(null, agora), isFalse);
    });
  });
}
