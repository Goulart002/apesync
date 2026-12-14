# Publicar o ApêSync nas lojas

Guia da equipe para a Google Play e a App Store: textos da ficha, respostas dos formulários e
passo a passo. Imagens prontas em `docs/loja/`.

Links públicos (funcionam depois que o PR for juntado na `main`):
- Política de privacidade: https://github.com/Goulart002/apesync/blob/main/docs/privacidade.md
- Excluir conta: https://github.com/Goulart002/apesync/blob/main/docs/excluir-conta.md
- Contato: maia121004@gmail.com

## Ficha da loja

| Campo | Texto |
|---|---|
| Nome na Google Play (máx. 30) | ApêSync: divida contas de casa |
| Nome na App Store (máx. 30) | ApêSync |
| Subtítulo na App Store (máx. 30) | Contas e tarefas da casa |
| Descrição curta da Google Play (máx. 80) | Divida as contas e as tarefas da casa com quem mora com você, até sem internet. |
| Categoria | Finanças |
| Palavras-chave da App Store (máx. 100) | dividir,contas,república,moradia,aluguel,despesas,rodízio,tarefas,pix,colegas |

**Descrição completa:**

```
Mora com outras pessoas? O ApêSync organiza as contas e as tarefas da casa para ninguém
precisar de planilha nem de cobrança no grupo.

GASTOS DIVIDIDOS
• Lance um gasto em segundos e escolha quem divide.
• Gastos fixos (aluguel, internet, luz) são lançados sozinhos todo mês.
• Leia a nota fiscal com a câmera: valor, data e loja são preenchidos para você.
• Busque qualquer gasto pela descrição.

ACERTOS SIMPLES
• Veja na hora quanto você deve ou tem a receber.
• O app calcula o menor número de pagamentos para zerar a casa.
• Pague com PIX copia e cola, já com o valor, ou cobre com QR code.

TAREFAS EM RODÍZIO
• Faxina, louça, lixo, compras: defina a frequência e a ordem.
• Lembrete no dia em que é a sua vez.
• Placar do mês com quem mais ajudou.

TODO MUNDO SINCRONIZADO
• Funciona sem internet e sincroniza quando a conexão volta.
• Avisos quando alguém lança um gasto, registra um pagamento ou faz a sua tarefa.
• Entrada na casa só por convite, com um administrador.

APÊSYNC PREMIUM (OPCIONAL)
• Um plano para a casa toda: o administrador assina e os moradores dividem.
• Scanner de nota fiscal e tarefas sem limite, e nenhum anúncio.
• Teste grátis de 30 dias. Contas e PIX são sempre grátis.

PRIVACIDADE
• Anúncio discreto só na versão grátis, nunca nas telas de dinheiro.
• Só os moradores da sua casa veem os dados dela.
• Exclua sua conta quando quiser, direto no app.
```

O bloco APÊSYNC PREMIUM só entra na ficha quando a assinatura for publicada: hoje ela é uma
demonstração e não cobra nada.

**Imagens:**
- Ícone 512×512: `docs/loja/icone-512.png`
- Gráfico de recursos 1024×500 (só Google Play): `docs/loja/grafico-destaque.png`
- Capturas de tela: no mínimo 2 (Google Play) e as do iPhone de 6,9" (App Store). Use uma conta
  de demonstração com dados de exemplo, nunca dados reais. No emulador:
  `adb exec-out screencap -p > tela1.png`. A Google Play não aceita imagem com o lado maior
  mais que o dobro do menor: corte as barras do sistema (1080×2400 → 1080×2160).

## Conta para os revisores

As duas lojas testam o app antes de aprovar e pedem um login que funcione. Crie uma conta só
para isso, com e-mail e senha, numa casa de demonstração com alguns gastos e tarefas, e informe
em **Acesso ao app** (Google Play) e **Informações para revisão** (App Store).

## Google Play: Segurança dos dados

| Pergunta | Resposta |
|---|---|
| Coleta ou compartilha dados? | Sim, coleta |
| Dados criptografados em trânsito? | Sim |
| O usuário pode pedir exclusão? | Sim (no app e pela página "Excluir conta") |
| Compartilha com terceiros? | Sim: o SDK do Google AdMob recebe o ID de publicidade para anúncios (Supabase e Firebase são prestadores de serviço, não contam como compartilhamento) |

Dados coletados (obrigatórios, para **funcionalidade do app** e **gerenciamento da conta**,
exceto onde diz publicidade):
- Informações pessoais: **Nome**, **Endereço de e-mail**.
- Informações financeiras: **Outras informações financeiras** (gastos, pagamentos entre
  moradores e chave PIX opcional).
- Mensagens / conteúdo: **Outro conteúdo gerado pelo usuário** (nome da casa, tarefas).
- IDs do dispositivo ou outros: **Sim**: token de notificação do Firebase (funcionalidade) e
  **ID de publicidade** coletado e **compartilhado** pelo SDK do AdMob, para **publicidade**,
  só na versão grátis.
- Atividade no app: **Interações com o app** (toques nos anúncios), pelo SDK do AdMob, para
  **publicidade**.

Não coletados: localização, contatos, fotos e vídeos (a nota fiscal é lida no aparelho e
descartada), histórico de navegação.

## App Store: Privacidade do app

- **Rastreamento**: não. Sem o pedido de rastreamento (App Tracking Transparency), o AdMob no
  iPhone mostra anúncios sem usar o identificador de publicidade (IDFA).
- **Dados não vinculados ao usuário**, para **publicidade de terceiros**: dados de uso
  (interações com anúncios) e diagnóstico, pelo SDK do AdMob.
- **Dados vinculados ao usuário**, para **funcionalidade do app**:
  - Informações de contato: nome, e-mail.
  - Informações financeiras: outras informações financeiras.
  - Conteúdo do usuário: outro conteúdo do usuário.
  - Identificadores: ID do dispositivo (token de notificação), só depois do push no iPhone.

## Outros formulários da Google Play

- **Classificação indicativa (IARC)**: categoria "Utilitário / produtividade". Sem violência,
  sexo, drogas ou apostas. Usuários interagem? **Sim, só dentro da casa, por convite**. Compras
  digitais: **sim** quando a assinatura Premium for publicada (hoje é só demonstração).
- **Público-alvo**: **18 anos ou mais**.
- **Anúncios**: **contém anúncios** (banner do AdMob na versão grátis).
- **Recursos financeiros**: o app **não oferece** nenhum dos serviços da lista (empréstimo,
  pagamento, investimento, criptomoedas...). Ele só registra divisões de gastos; o PIX é feito
  no app do banco.
- **Apps de notícias / saúde / governo**: não.
- **Exclusão de dados**: link da página "Excluir conta".

## Passo a passo: Google Play

1. **Conta de desenvolvedor** (play.google.com/console): taxa única de US$ 25 e verificação de
   identidade com documento, que pode levar alguns dias. Conta pessoal criada depois de
   nov/2023 precisa do **teste fechado** abaixo antes de publicar.
2. **Chave de upload** (uma vez, no PC de quem publica; ver README, "Publicar nas lojas").
3. Gerar o pacote: `flutter build appbundle` → `build/app/outputs/bundle/release/app-release.aab`.
   A cada envio, aumente o número depois do `+` em `version` no `pubspec.yaml`
   (1.0.0+1 → 1.0.0+2).
4. **Criar app** no Console: nome ApêSync, idioma português (Brasil), app, gratuito.
5. Preencher a ficha, os formulários acima e a política de privacidade.
6. **Teste interno** primeiro (até 100 pessoas, sem revisão demorada) para conferir o pacote.
7. **Login com Google na versão da loja**: em Console → Testar e lançar → Integridade do app,
   copie o **SHA-1 da chave de assinatura do app** e crie mais um cliente Android no Google Cloud
   com o pacote `br.com.apesync` e esse SHA-1. Sem isso o login com Google falha no app baixado
   da loja.
8. **Teste fechado**: pelo menos **12 testadores** com o teste ativo por **14 dias seguidos**.
   Crie uma lista de e-mails (contas Google), envie o link de participação e peça para cada um
   instalar e usar. Depois dos 14 dias, peça o **acesso à produção** no Console.
9. Produção: enviar para revisão.

## Passo a passo: App Store

Depende da conta Apple Developer (US$ 99 por ano), da parte paga do iOS (TestFlight, push e
"Entrar com Apple") e de capturas de tela do iPhone. Os textos e as respostas acima servem
para a App Store Connect.
