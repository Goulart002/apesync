// deno-lint-ignore-file no-explicit-any
//
// Função "notificar" (Supabase Edge Function) — avisos da casa.
//
// O app chama depois de sincronizar, com o que acabou de subir:
//   { "gastos": [ids], "pagamentos": [ids], "tarefas_feitas": [ids] }
// A função:
//   1. confere quem chamou (JWT) e se é morador da casa de cada registro;
//   2. ignora o que já foi avisado (tabela avisos_enviados) — edições e o
//      mesmo registro vindo de dois celulares não avisam de novo;
//   3. monta as mensagens para os OUTROS moradores e envia pelo Firebase
//      Cloud Messaging (API HTTP v1), respeitando os avisos que cada celular
//      ligou (tabela dispositivos).
//
// Segredo necessário (Supabase → Edge Functions → Secrets):
//   FCM_SERVICE_ACCOUNT = conteúdo do JSON da conta de serviço do Firebase
//   (Firebase → Configurações do projeto → Contas de serviço → Gerar nova
//   chave privada). SUPABASE_URL e SUPABASE_SERVICE_ROLE_KEY já existem.

import { createClient } from "npm:@supabase/supabase-js@2";

type Linha = Record<string, any>;
type Tipo = "gastos" | "pagamentos" | "tarefas";
type Mensagem = { usuarioId: string; tipo: Tipo; titulo: string; texto: string };

const sb = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  { auth: { persistSession: false } },
);

Deno.serve(async (req) => {
  if (req.method !== "POST") return resposta({ erro: "use POST" }, 405);

  const jwt = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  const { data: quem } = await sb.auth.getUser(jwt);
  const eu = quem?.user?.id;
  if (!eu) return resposta({ erro: "não autenticado" }, 401);

  let corpo: Linha = {};
  try {
    corpo = await req.json();
  } catch {
    // corpo vazio
  }

  // Casas de quem chamou: só avisa sobre registros dessas casas.
  const { data: minhas } = await sb.from("moradores").select("casa_id")
    .eq("usuario_id", eu).eq("deleted", false);
  const minhasCasas = new Set((minhas ?? []).map((m: Linha) => m.casa_id));

  const gastos = await novos("gastos", corpo.gastos, minhasCasas, 30);
  const pagamentos = await novos("pagamentos", corpo.pagamentos, minhasCasas, 30);
  const feitas = await novos("tarefas_feitas", corpo.tarefas_feitas, minhasCasas, 2);

  const casas = [...new Set([...gastos, ...pagamentos, ...feitas].map((r) => r.casa_id))];
  if (casas.length === 0) return resposta({ enviados: 0 });

  const { data: todos } = await sb.from("moradores")
    .select("id, casa_id, nome, usuario_id, deleted").in("casa_id", casas);
  const moradores = new Map<string, Linha>((todos ?? []).map((m: Linha) => [m.id, m]));
  /** Morador com conta, ainda na casa, que não é quem chamou. */
  const avisavel = (id?: string | null) => {
    const m = id ? moradores.get(id) : undefined;
    return m && !m.deleted && m.usuario_id && m.usuario_id !== eu ? m : undefined;
  };
  const nome = (id?: string | null) => primeiroNome(moradores.get(id ?? "")?.nome);

  const msgs: Mensagem[] = [];

  // Gastos: quem divide ou quem pagou.
  for (const g of gastos) {
    if (g.categoria === "ajuste") continue;
    const autor = [...moradores.values()].find(
      (m) => m.casa_id === g.casa_id && m.usuario_id && m.usuario_id === g.criado_por,
    );
    const titulo = `${primeiroNome(autor?.nome) || "Alguém"} lançou: ${g.descricao}`;
    const ids = new Set<string>([...(g.dividido_entre ?? []), g.pago_por]);
    for (const id of ids) {
      const m = avisavel(id);
      if (!m) continue;
      const divide = (g.dividido_entre ?? []).includes(id);
      const pagou = id === g.pago_por;
      const partes = [reais(g.valor_centavos)];
      if (divide) partes.push(`sua parte ${reais(parteDe(g, id))}`);
      partes.push(pagou ? "você pagou" : `pago por ${nome(g.pago_por)}`);
      msgs.push({ usuarioId: m.usuario_id, tipo: "gastos", titulo, texto: partes.join(" · ") });
    }
  }

  // Pagamentos: quem recebeu e quem pagou (menos quem registrou).
  for (const p of pagamentos) {
    const para = avisavel(p.para_id);
    if (para) {
      msgs.push({
        usuarioId: para.usuario_id, tipo: "pagamentos", titulo: "Pagamento recebido",
        texto: `${nome(p.de_id)} te pagou ${reais(p.valor_centavos)}`,
      });
    }
    const de = avisavel(p.de_id);
    if (de) {
      msgs.push({
        usuarioId: de.usuario_id, tipo: "pagamentos", titulo: "Pagamento registrado",
        texto: `Seu pagamento de ${reais(p.valor_centavos)} para ${nome(p.para_id)} foi registrado`,
      });
    }
  }

  // Tarefas: feita no lugar de alguém e de quem é a vez agora (rodízio).
  const idsTarefas = [...new Set(feitas.map((f) => f.tarefa_id))];
  const { data: tarefasAtuais } = idsTarefas.length
    ? await sb.from("tarefas").select("*").in("id", idsTarefas)
    : { data: [] as Linha[] };
  const tarefas = new Map<string, Linha>((tarefasAtuais ?? []).map((t: Linha) => [t.id, t]));
  for (const f of feitas) {
    if (f.responsavel_id && f.responsavel_id !== f.feita_por) {
      const dono = avisavel(f.responsavel_id);
      if (dono) {
        msgs.push({
          usuarioId: dono.usuario_id, tipo: "tarefas", titulo: "Fizeram sua tarefa",
          texto: `${nome(f.feita_por)} fez "${f.titulo}" no seu lugar`,
        });
      }
    }
    const t = tarefas.get(f.tarefa_id);
    const rodizio = (t?.rodizio ?? []).length > 1;
    if (t && rodizio && !t.deleted && !t.concluida && t.responsavel_id !== f.responsavel_id) {
      const vez = avisavel(t.responsavel_id);
      if (vez) {
        msgs.push({
          usuarioId: vez.usuario_id, tipo: "tarefas", titulo: "Agora é sua vez",
          texto: `"${t.titulo}" · ${dataCurta(t.proxima)}`,
        });
      }
    }
  }

  return resposta({ enviados: await enviar(msgs) });
});

/** Registros novos (ainda não avisados) de uma tabela, das casas de quem
 *  chamou, recentes (até [dias] atrás). Marca como avisados. */
async function novos(
  tabela: string,
  ids: unknown,
  minhasCasas: Set<string>,
  dias: number,
): Promise<Linha[]> {
  const lista = Array.isArray(ids) ? ids.filter((i) => typeof i === "string").slice(0, 200) : [];
  if (lista.length === 0) return [];
  const { data } = await sb.from(tabela).select("*").in("id", lista).eq("deleted", false);
  const limite = Date.now() - dias * 24 * 3600 * 1000;
  const quando = (r: Linha) => Date.parse(tabela === "tarefas_feitas" ? r.feita_em : r.data);
  const candidatos = (data ?? []).filter(
    (r: Linha) => minhasCasas.has(r.casa_id) && quando(r) >= limite,
  );
  if (candidatos.length === 0) return [];
  const { data: marcados } = await sb.from("avisos_enviados")
    .upsert(
      candidatos.map((r: Linha) => ({ tabela, registro_id: r.id })),
      { onConflict: "tabela,registro_id", ignoreDuplicates: true },
    )
    .select("registro_id");
  const ok = new Set((marcados ?? []).map((m: Linha) => m.registro_id));
  return candidatos.filter((r: Linha) => ok.has(r.id));
}

/** Envia cada mensagem para os celulares do destinatário que querem esse
 *  tipo de aviso. Tokens que o Firebase não reconhece mais são apagados. */
async function enviar(msgs: Mensagem[]): Promise<number> {
  if (msgs.length === 0) return 0;
  const conta = JSON.parse(Deno.env.get("FCM_SERVICE_ACCOUNT") ?? "null");
  if (!conta?.private_key) {
    console.error("Falta o segredo FCM_SERVICE_ACCOUNT");
    return 0;
  }
  const usuarios = [...new Set(msgs.map((m) => m.usuarioId))];
  const { data: aparelhos } = await sb.from("dispositivos").select("*").in("usuario_id", usuarios);
  if (!aparelhos?.length) return 0;

  const acesso = await tokenDoGoogle(conta);
  let enviados = 0;
  for (const m of msgs) {
    for (const a of aparelhos) {
      if (a.usuario_id !== m.usuarioId || !a[`avisos_${m.tipo}`]) continue;
      const r = await fetch(
        `https://fcm.googleapis.com/v1/projects/${conta.project_id}/messages:send`,
        {
          method: "POST",
          headers: { Authorization: `Bearer ${acesso}`, "Content-Type": "application/json" },
          body: JSON.stringify({
            message: {
              token: a.token,
              notification: { title: m.titulo, body: m.texto },
              android: { priority: "HIGH", notification: { channel_id: "avisos" } },
              data: { tipo: m.tipo },
            },
          }),
        },
      );
      if (r.ok) {
        enviados++;
        continue;
      }
      const erro = await r.text();
      if (r.status === 404 || erro.includes("UNREGISTERED")) {
        await sb.from("dispositivos").delete().eq("token", a.token);
      } else {
        console.error("FCM recusou:", r.status, erro);
      }
    }
  }
  return enviados;
}

/** Token de acesso do Google a partir da conta de serviço (JWT assinado). */
async function tokenDoGoogle(conta: Linha): Promise<string> {
  const agora = Math.floor(Date.now() / 1000);
  const cabecalho = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const corpo = b64url(JSON.stringify({
    iss: conta.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: agora,
    exp: agora + 3600,
  }));
  const chave = await crypto.subtle.importKey(
    "pkcs8",
    pemParaBytes(conta.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const assinatura = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    chave,
    new TextEncoder().encode(`${cabecalho}.${corpo}`),
  );
  const r = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${cabecalho}.${corpo}.${b64url(assinatura)}`,
    }),
  });
  const json = await r.json();
  if (!json.access_token) throw new Error(`Google recusou a conta de serviço: ${JSON.stringify(json)}`);
  return json.access_token;
}

function b64url(dado: string | ArrayBuffer): string {
  const bytes = typeof dado === "string" ? new TextEncoder().encode(dado) : new Uint8Array(dado);
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function pemParaBytes(pem: string): ArrayBuffer {
  const b64 = pem.replace(/-----[^-]+-----/g, "").replace(/\s/g, "");
  const bin = atob(b64);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  return bytes.buffer;
}

// ---- formatação (igual ao app) ----

/** Mesma regra do app (Gasto.parteDe): centavos que sobram vão para os primeiros. */
function parteDe(g: Linha, id: string): number {
  const lista: string[] = g.dividido_entre ?? [];
  const i = lista.indexOf(id);
  if (i < 0) return 0;
  const n = lista.length;
  return Math.floor(g.valor_centavos / n) + (i < g.valor_centavos % n ? 1 : 0);
}

function reais(centavos: number): string {
  const abs = Math.abs(centavos);
  const inteiro = Math.floor(abs / 100).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ".");
  const cent = (abs % 100).toString().padStart(2, "0");
  return `${centavos < 0 ? "- " : ""}R$ ${inteiro},${cent}`;
}

function primeiroNome(nome?: string): string {
  return (nome ?? "").trim().split(/\s+/)[0] ?? "";
}

function dataCurta(iso?: string): string {
  const [, m, d] = (iso ?? "").slice(0, 10).split("-");
  return d && m ? `${d}/${m}` : "";
}

function resposta(corpo: unknown, status = 200): Response {
  return new Response(JSON.stringify(corpo), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
