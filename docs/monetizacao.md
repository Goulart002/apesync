# Proposta de Monetização — ApêSync

Sprint 5 · Projeto Integrado · PUC Minas · dezembro de 2026

Equipe: Vitor Goulart, Raphael Rodrigues, Gabriel Maia e João Pedro

## 1. Resumo

O ApêSync divide gastos, acertos e tarefas entre pessoas que moram juntas. A proposta é um
modelo **híbrido freemium**, com três fontes de receita que se reforçam:

| Fonte | Como funciona | Situação |
|---|---|---|
| **Banner (Google AdMob)** | Um banner discreto no rodapé das telas Início e Gastos, só na versão grátis | **Implementado** no app (anúncios de teste) |
| **ApêSync Premium** | Assinatura **por casa**: R$ 19,90/mês ou R$ 179,90/ano, 14 dias grátis, sem anúncios para todos | **Tela implementada** em modo demonstração |
| **Anúncio com recompensa** | Opcional: assistir um vídeo para liberar leituras extras de nota fiscal | Proposta (fase 2) |
| **Afiliados** | Ofertas de compras e serviços da casa, sempre opcionais | Proposta (fase 3) |

O diferencial: a assinatura é **da casa**, e o próprio app mostra quanto ela sai por morador
(R$ 4,98 por pessoa numa casa de 4).

## 2. O app e o público

- **O que resolve**: quem pagou a luz, quanto cada um deve, de quem é a vez de lavar a louça. Sem
  planilha e sem cobrança no grupo.
- **Público principal**: estudantes universitários em repúblicas e jovens que dividem
  apartamento. Público secundário: casais e famílias que dividem despesas.
- **Comportamento**: usam o celular para tudo, pagam com PIX, têm orçamento apertado e
  sensibilidade a preço. Por isso a versão grátis precisa ser completa e o Premium, barato por
  pessoa.
- **Concorrência**: apps estrangeiros de divisão de contas, em inglês, sem PIX e com assinatura
  individual cobrada em dólar.
- **Diferenciais do ApêSync**: português, **PIX copia e cola e QR code** nos acertos,
  **tarefas em rodízio**, funciona **offline**, leitura de **nota fiscal** e assinatura por casa.

## 3. Banner com Google AdMob

### Por que o AdMob

Pelo material da disciplina, o AdMob é a maior rede de anúncios para Android e iOS, tem SDK
oficial para Flutter (`google_mobile_ads`) e se integra ao Firebase, que o ApêSync já usa para as
notificações.

### Formato escolhido: banner

| Formato | CPM | Uso no ApêSync |
|---|---|---|
| **Banner** | Baixo | **Sim.** Fixo no rodapé, pouco intrusivo, indicado para apps utilitários |
| Interstitial (tela cheia) | Médio | **Não.** Interromperia quem está lançando um gasto ou pagando |
| Rewarded (recompensa) | Alto | **Fase 2, opcional**: liberar leituras extras de nota fiscal |
| Native | Muito alto | Futuro: um card patrocinado na lista de gastos, se a retenção permitir |

### Onde o banner aparece (e onde não)

- **Aparece**: rodapé das telas **Início** e **Gastos**, acima da barra de navegação, com a
  etiqueta "Anúncio" e o atalho **"Remover anúncios"**, que leva ao Premium.
- **Não aparece**: login, cadastro, novo gasto, acertos e PIX, tarefas, ajustes e a própria tela
  Premium. Telas de dinheiro sem anúncio evitam clique sem querer e preservam a confiança.
- **Limite de frequência**: um banner por tela e nenhum anúncio de tela cheia. O formato
  320 × 50 ocupa pouco espaço.

### O que já está implementado no app

- Pacote `google_mobile_ads` 9.3.0 com os **IDs de teste oficiais do Google**: o anúncio aparece
  com o selo "Test Ad", sem gerar receita e sem precisar de conta.
- Componente `BannerAnuncio` (`lib/widgets/banner_anuncio.dart`): carrega o banner, some quando a
  casa é Premium e não ocupa espaço se o anúncio não carregar.
- Tela **ApêSync Premium** (`lib/screens/premium_screen.dart`), aberta pelo "Remover anúncios" e
  por **Ajustes → Plano**: planos, preço por morador e teste grátis em modo demonstração, que
  desliga os anúncios.
- Política de privacidade e respostas de "Segurança dos dados" da Google Play atualizadas para
  os anúncios (identificador de publicidade).

| Versão grátis: banner em Gastos | Tela Premium | Escolha do plano |
|---|---|---|
| ![Gastos com o banner de teste no rodapé](monetizacao/1-gastos-gratis.png) | ![Tela ApêSync Premium](monetizacao/2-premium.png) | ![Planos anual e mensal e preço por morador](monetizacao/3-planos.png) |

| Premium ativo (teste grátis) | Gastos no Premium: sem anúncio | Ajustes → Plano |
|---|---|---|
| ![Premium ativo até 25/12](monetizacao/4-premium-ativo.png) | ![Gastos sem o banner](monetizacao/5-gastos-premium.png) | ![Item ApêSync Premium em Ajustes](monetizacao/6-ajustes-plano.png) |

### Para ativar a receita de verdade

1. Criar a conta no AdMob, cadastrar o app e criar um bloco de anúncio **Banner** para Android e
   outro para iPhone.
2. Trocar os IDs de teste pelos reais (`lib/config_anuncios.dart`, `AndroidManifest.xml` e
   `Info.plist`).
3. Publicar o arquivo **app-ads.txt** no site do app (o mesmo informado na ficha da loja).
4. Cadastrar os dados de pagamento no AdMob.

## 4. Estratégias de comercialização

### 4.1 Grátis × Premium

| | Grátis | Premium (por casa) |
|---|---|---|
| Gastos, acertos, PIX, tarefas, sincronização, notificações | ✓ | ✓ |
| Anúncios | Banner no Início e em Gastos | **Nenhum, para todos os moradores** |
| Leitura de nota fiscal | Limite mensal (proposta: 10 por casa) | **Ilimitada** |
| Relatórios do mês (gráficos por categoria e por morador) | — | ✓ |
| Exportar para planilha ou PDF | — | ✓ |
| Lembretes de cobrança automáticos | — | ✓ |

A versão grátis continua completa no essencial: o material lembra que o plano grátis precisa ter
valor sozinho para reter usuários, e o Premium precisa de valor percebido claro.

### 4.2 Preço

- **Mensal**: R$ 19,90 por casa. **Anual**: R$ 179,90 por casa (sai R$ 15,00 por mês, economia de
  R$ 58,90 no ano).
- **Teste grátis de 14 dias**: segundo o material, o teste aumenta a conversão em até 3 vezes.
- **Preço em reais**, definido para o Brasil. A Google Play e a App Store ajustam por país.
- **Preço por pessoa**: numa casa de 4 moradores, o mensal sai R$ 4,98 por pessoa, menos que um
  lanche. O app mostra esse valor na tela Premium.
- **Comissão das lojas**: 15% (programas para pequenos desenvolvedores e assinaturas). De cada
  R$ 19,90 ficam cerca de R$ 16,92 antes dos impostos.
- **Teste A/B**: usar os experimentos de preço da Google Play (ex.: R$ 14,90 × R$ 19,90) antes
  de fixar o valor.

### 4.3 Funil e metas

Pelo funil freemium do material, de todos os usuários grátis, de 30% a 40% ficam engajados, de
10% a 15% fazem o teste e de 2% a 5% viram assinantes.

| Métrica | Meta do 1º ano |
|---|---|
| DAU/MAU | Acima de 20% (o app é usado várias vezes por semana) |
| Casas que assinam o Premium | 4% |
| Teste grátis → assinatura paga | 15% |
| Churn mensal dos assinantes | Abaixo de 5% |
| Retenção D30 | Acima de 30% |

### 4.4 Simulação de receita (premissas para validar)

Cenário ao fim do 1º ano, com **1.000 casas ativas** e 3,5 moradores por casa (3.500 usuários):

| Item | Premissa | Receita mensal |
|---|---|---|
| Premium mensal | 20 casas × R$ 16,92 líquidos | R$ 338 |
| Premium anual | 20 casas × R$ 179,90 × 85% ÷ 12 | R$ 255 |
| Banner AdMob | 3.360 usuários grátis, 30% ativos por dia, 6 exibições por dia, eCPM de R$ 1,50 | R$ 272 |
| **Total** | | **≈ R$ 865 por mês** |

Custos previstos: Google Play (US$ 25 uma vez), Apple Developer (US$ 99 por ano) e, ao passar do
plano grátis, Supabase Pro (US$ 25 por mês). O modelo cobre os custos a partir de algumas
centenas de casas ativas. Os valores de eCPM e conversão são estimativas e devem ser
substituídos pelos números reais do AdMob e do Play Console nos primeiros meses.

### 4.5 Como conquistar usuários

- **Convite da casa** (já existe no app): cada casa nova traz de 3 a 5 usuários. É o principal
  motor de crescimento.
- **Indique uma casa**: quem indica e quem entra ganham 1 mês de Premium.
- **Início de semestre** (fevereiro e agosto): campanhas com diretórios acadêmicos, grupos de
  calouros e repúblicas, cartazes com QR code nos murais das universidades, começando pela PUC
  Minas.
- **Redes sociais**: vídeos curtos (Instagram e TikTok) sobre as situações de quem divide casa.
- **ASO** (otimização na loja): palavras-chave "dividir contas", "república", "despesas da
  casa", boas capturas de tela e pedido de avaliação depois de um acerto concluído.
- **Parcerias B2B** (futuro): plano para administradoras de repúblicas, moradias estudantis e
  coliving, com várias casas na mesma conta.

### 4.6 Afiliados (fase 3, opcional)

- Programas nacionais (Lomadee, Amazon Associates): sugestões de compra nas **tarefas de compras**
  ("Comprar papel higiênico").
- Comparação de planos de internet e energia para a casa.
- Sempre identificados como oferta e **nunca** nas telas de gastos, acertos e PIX.

### 4.7 Métricas que vamos acompanhar

- **ARPU** (receita por usuário ativo) e **LTV** (receita ao longo da vida do usuário).
- **eCPM** do banner, para comparar com outras redes ou mediação no futuro.
- **DAU/MAU**, **churn** dos assinantes e **retenção D1/D7/D30** por safra de usuários.
- Fontes: relatórios do AdMob, Google Play Console, App Store Connect e Firebase Analytics, a
  ser adicionado.

### 4.8 Boas práticas aplicadas

| Boa prática (material da disciplina) | No ApêSync |
|---|---|
| Monetizar pelo valor | Grátis completo; Premium por recursos que economizam tempo |
| Combinar modelos | Banner + assinatura + recompensa (+ afiliados) |
| Teste A/B de preços | Experimentos de preço da Google Play |
| Respeitar o usuário | Um banner, sem tela cheia, nada nas telas de dinheiro |
| Monitorar retenção | Coortes D1/D7/D30 |
| Preço por região | Preço em reais, ajuste automático das lojas |

## 5. Canais de distribuição

| Canal | Papel | Situação |
|---|---|---|
| **Google Play** | Canal principal: a maioria dos celulares no Brasil é Android | App pronto: pacote de release assinado, ícone, política de privacidade, ficha e formulários escritos (`docs/lojas.md`). Falta a conta (US$ 25) e o teste fechado (12 testadores por 14 dias) |
| **Apple App Store** | Segundo canal | App compila para iPhone (build automático no GitHub). Falta a conta Apple Developer (US$ 99/ano), TestFlight, push e "Entrar com Apple" |
| **Site do app** | Página com links das lojas, política de privacidade e app-ads.txt | Proposta (GitHub Pages, sem custo) |
| **Convite e indicação** | Links de convite da casa compartilhados pelo WhatsApp | Convite já existe no app |
| **Universidades e redes sociais** | Divulgação que leva para as lojas | Proposta (seção 4.5) |
| **APK direto** | Só para testes internos da equipe | Em uso. Não serve ao público: alerta de segurança e sem atualização automática |

### Cronograma

1. **Janeiro**: conta na Google Play, teste fechado com 12 testadores, AdMob com IDs reais.
2. **Fevereiro** (início do semestre): publicação na Google Play e campanha nas universidades.
3. **Março e abril**: assinatura Premium real (Google Play Billing, com RevenueCat para validar
   as compras no servidor e liberar o Premium para a casa toda) e anúncio com recompensa.
4. **Segundo semestre**: App Store, afiliados e plano para administradoras de moradias.

## 6. Próximos passos técnicos

- **Cobrança real**: Google Play Billing e App Store pelo pacote `in_app_purchase` ou RevenueCat,
  com validação no servidor. O Premium passa a ser guardado **na casa** (Supabase), protegido
  para que só o servidor o altere, e vale para todos os moradores.
- **Limites do plano grátis** (leituras de nota fiscal) e os recursos Premium marcados "em
  breve" na tela.
- **Firebase Analytics** para medir funil, retenção e conversão.
- **IDs reais do AdMob** e **app-ads.txt** no site do app.

## 7. Conclusão

O ApêSync gera receita sem prejudicar o que tem de melhor: dividir contas sem atrito. O banner
discreto monetiza a maioria grátis, a assinatura por casa transforma o valor percebido em receita
recorrente com preço baixo por pessoa, e o convite da casa faz o app crescer sozinho. O banner e a
tela Premium já estão no app, prontos para ganhar os IDs reais e a cobrança pela loja.
