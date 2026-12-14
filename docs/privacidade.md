# Política de Privacidade do ApêSync

Última atualização: 11 de dezembro de 2026

O **ApêSync** é um aplicativo para dividir gastos e tarefas entre pessoas que moram juntas. Ele é
desenvolvido pela **Equipe ApêSync**, em um projeto acadêmico da PUC Minas, que é a responsável
(controladora) pelos dados tratados no app, nos termos da Lei Geral de Proteção de Dados
(LGPD, Lei nº 13.709/2018).

Contato sobre privacidade: **maia121004@gmail.com**

## 1. Quais dados o app usa

**Conta**
- E-mail e nome.
- Senha: guardada pelo serviço de login apenas de forma criptografada. A equipe não tem acesso a ela.
- Se você entrar com o Google: nome, e-mail e foto de perfil da sua conta Google, enviados pelo
  próprio Google ao serviço de login. O app usa só o nome e o e-mail.
- A cor do app que você escolher.

**Sua casa** (o que você e os outros moradores registram)
- Nome da casa e código de convite.
- Moradores: nome e cor de cada um.
- Gastos e gastos fixos: descrição, valor, categoria, data, quem pagou e quem divide.
- Pagamentos entre moradores: valor, data, quem pagou e quem recebeu.
- Tarefas: nome, tipo, responsável, rodízio, repetição e histórico de quem fez.
- Chave PIX, se você quiser informar uma, para os outros moradores te pagarem.

**Notificações**
- Um identificador do celular para receber avisos (token do Firebase Cloud Messaging), o tipo
  de aparelho (Android ou iPhone) e quais avisos você ligou.
- O horário dos lembretes de tarefas fica só no seu celular.

**Fotos de nota fiscal**
- Ao usar o leitor de nota fiscal, a foto é lida **no próprio celular** (Google ML Kit) só para
  preencher valor, data e descrição do gasto. A foto **não é enviada** a nenhum servidor e não
  é guardada pelo app.
- O app só pede acesso à câmera e às fotos quando você usa o leitor.

**Anúncios (só na versão grátis)**
- A versão grátis mostra um banner de anúncio do **Google AdMob** no rodapé das telas Início e
  Gastos. Para escolher e medir os anúncios, o Google pode usar o **identificador de publicidade**
  do celular, o endereço IP, dados do aparelho (modelo, sistema, idioma) e os toques nos
  anúncios, conforme a [política de privacidade do Google](https://policies.google.com/privacy).
- O app **não envia ao Google** nenhum dado da sua casa: nomes, gastos, pagamentos, tarefas e
  chave PIX nunca vão para os anúncios.
- Você pode apagar ou trocar o identificador de publicidade nas configurações do celular
  (Android: Configurações → Google → Anúncios). No **ApêSync Premium** não há anúncios.

**O que o app não coleta**: localização, contatos e dados de navegação. O app não usa
ferramentas de análise de uso.

## 2. Para que os dados são usados

- Criar e manter sua conta e o login (inclusive recuperar a senha por e-mail).
- Mostrar e calcular os gastos, saldos, acertos e tarefas da casa.
- Sincronizar os dados entre os celulares dos moradores e funcionar sem internet.
- Enviar avisos (gasto lançado, pagamento, tarefa) e lembretes que você ligou.
- Na versão grátis, mostrar anúncios (pelo Google AdMob), que ajudam a manter o app gratuito.

A base legal é a execução do serviço que você pediu ao criar a conta (art. 7º, V, da LGPD).
Os avisos por notificação dependem da sua permissão no celular e podem ser desligados em
**Ajustes → Notificações**.

## 3. Quem vê os seus dados

- **Moradores da mesma casa**: veem o seu nome, os gastos, pagamentos e tarefas da casa e a sua
  chave PIX, se você informar. Quem não é da casa não vê nada.
- **Prestadores de serviço**, que tratam os dados só para o app funcionar:
  - **Supabase**: banco de dados e login.
  - **Google**: login com o Google e envio das notificações (Firebase Cloud Messaging). O texto
    do aviso passa pelo Google para chegar ao celular.
  - **Google AdMob** (só na versão grátis): recebe do próprio celular os dados de anúncio
    descritos no item 1. Nenhum dado da casa é enviado.

A equipe **não vende** seus dados e **não compartilha** os dados da sua casa com mais ninguém.

Esses serviços podem guardar os dados em servidores fora do Brasil. Nesse caso a transferência
segue o art. 33 da LGPD, com as garantias contratuais desses prestadores.

## 4. Segurança

- Toda a comunicação do app usa conexão criptografada (HTTPS).
- O banco de dados só entrega a cada pessoa os dados das casas de que ela participa.
- Uma cópia dos dados da sua casa fica no seu celular, para o app funcionar sem internet. Ela é
  apagada quando você exclui a conta.

## 5. Por quanto tempo os dados ficam guardados

Enquanto a sua conta existir. Você pode excluir a conta quando quiser, como explicado abaixo.

## 6. Como excluir sua conta e seus dados

No app: **Ajustes → Excluir conta**. Página com o passo a passo, inclusive para pedir sem o app:
[Excluir conta do ApêSync](excluir-conta.md).

Ao excluir:
- Seu login, seus aparelhos registrados para avisos e a cópia no celular são apagados.
- Se você for a única pessoa na casa, a casa inteira e todos os dados dela são apagados.
- Se a casa continuar com outros moradores, os gastos e pagamentos que eles precisam para as
  contas continuam lá, mas o seu nome é trocado por **"Ex-morador"** e deixa de ter qualquer
  ligação com o seu e-mail.

## 7. Seus direitos

Pela LGPD (art. 18) você pode pedir: confirmação de que tratamos seus dados, acesso, correção,
anonimização ou eliminação, portabilidade, informação sobre com quem compartilhamos e revogação
do consentimento. Nome, gastos, tarefas e chave PIX podem ser corrigidos no próprio app. Para os
outros pedidos, escreva para **maia121004@gmail.com** usando o e-mail da sua conta. Respondemos
em até 15 dias.

Você também pode reclamar à Autoridade Nacional de Proteção de Dados (ANPD).

## 8. Idade mínima

O ApêSync é destinado a pessoas com **18 anos ou mais**.

## 9. Mudanças nesta política

Se esta política mudar, a data no topo será atualizada. Mudanças importantes também serão
avisadas no app.
