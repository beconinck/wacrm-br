![wacrm-br](./assets/banner.jpg)

# wacrm-br

CRM de WhatsApp auto-hospedável para pequenas e médias empresas brasileiras. A equipe atende vários clientes no mesmo número, organiza os contatos, acompanha os negócios em um funil, faz disparos com modelos aprovados pela Meta e cria automações sem código. Tudo em português, com valores em R$.

> Fork adaptado do **[wacrm](https://github.com/ArnasDon/wacrm)**, de Arnas Donauskas, distribuído sob licença MIT. Veja [Créditos e licença](#créditos-e-licença).

## O que tem aqui

- **Caixa de entrada da equipe** na API oficial do WhatsApp (Cloud API): várias pessoas no mesmo número, atribuição por conversa, status e notas internas.
- **Contatos** com tags, campos personalizados, importação por CSV e remoção de duplicados.
- **Funil de vendas** (Kanban) já criado com as etapas Novo, Em conversa, Orçamento enviado e Fechado, com negócios ligados às conversas.
- **Disparos** com modelos aprovados pela Meta, acompanhamento de entrega e leitura, variáveis por destinatário e exclusão por tag (para respeitar o descadastro).
- **Automações** com gatilhos por mensagem, palavra-chave, contato novo ou horário, condições, esperas, tags e webhooks. Modelos prontos para PME:
  - boas-vindas,
  - fora do horário (no horário de Brasília),
  - pedido de orçamento,
  - retomar conversa parada,
  - **dados para pagamento via Pix**,
  - **agendamento** (clínica, barbearia, estética),
  - **descadastro (LGPD)**.
- **Fluxos** com botões e listas (menu de boas-vindas, bot de dúvidas, captura de leads), com textos para o público brasileiro.
- **Assistente de IA** opcional, com a chave da própria empresa (OpenAI, Anthropic ou compatível) e base de conhecimento.
- **Painel** com tempo de resposta, volume diário, valor do funil e atividades.
- **Equipe** com convites por link e papéis (dono, administrador, agente, visualizador).
- **API REST pública** (`/api/v1`) e **servidor MCP** para assistentes de IA.

O guia [docs/guia-br.md](./docs/guia-br.md) explica o funil, o Pix, as boas práticas de LGPD e opt-in e traz modelos de mensagem prontos para clínica, barbearia e prestador de serviço.

## Stack

| | |
|---|---|
| Framework | Next.js 16 (App Router), React 19, TypeScript |
| Banco, login e arquivos | Supabase (Postgres com RLS, Auth, Storage, Realtime) |
| WhatsApp | WhatsApp Cloud API oficial da Meta (webhook com assinatura HMAC) |
| UI | Tailwind CSS v4, shadcn/ui, lucide-react |
| Idiomas | next-intl (pt, en, es, ko; pt é o padrão neste fork) |
| Testes | Vitest |
| Deploy | Node 22.12+, Docker (`Dockerfile` e `docker-compose.yml`) ou Vercel |

## Como rodar

### 1. Pré-requisitos

- Node.js 22.12 ou mais novo e npm.
- Um projeto no [Supabase](https://supabase.com) (o plano grátis serve para testar). Para manter os dados no Brasil, escolha a região São Paulo (`sa-east-1`).
- Um app na [Meta for Developers](https://developers.facebook.com) com o produto WhatsApp e uma conta do WhatsApp Business (WABA). Para testes, o número de teste da Meta resolve.

### 2. Banco de dados

Aplique **todas** as migrations de `supabase/migrations/` em ordem numérica, da `001` à `061`. Duas formas:

```bash
# Com a Supabase CLI
npx supabase login
npx supabase link --project-ref SEU_PROJECT_REF
npx supabase db push
```

Ou cole cada arquivo, na ordem, no SQL Editor do painel do Supabase.

### 3. Variáveis de ambiente

```bash
cp .env.example .env.local
# preencha as chaves do Supabase, a ENCRYPTION_KEY e o META_APP_SECRET
```

### 4. Rodar

```bash
npm install
npm run dev
```

Abra http://localhost:3000, crie sua conta e conecte o WhatsApp em **Configurações → WhatsApp** (Phone Number ID, WABA ID e token de acesso). Depois, configure o webhook do app da Meta apontando para `https://SEU_DOMINIO/api/whatsapp/webhook`. Para receber webhooks em desenvolvimento, use um túnel (ngrok, Cloudflare Tunnel).

Outros comandos:

```bash
npm run lint        # ESLint
npm run typecheck   # TypeScript
npm test            # Vitest
npm run build       # build de produção (gera .next/standalone)
npm start           # serve o build
docker compose up --build   # sobe com Docker, lendo o .env.local
```

## Variáveis de ambiente

O arquivo [.env.example](./.env.example) tem todas, com explicação. Resumo:

| Variável | Obrigatória | Para que serve |
|---|---|---|
| `NEXT_PUBLIC_SUPABASE_URL` | Sim | URL do projeto Supabase |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Sim | Chave pública (anon) do Supabase |
| `SUPABASE_SERVICE_ROLE_KEY` | Sim | Chave de serviço, só no servidor (webhook, automações, API) |
| `ENCRYPTION_KEY` | Sim | 64 caracteres hex para criptografar os tokens do WhatsApp |
| `META_APP_SECRET` | Sim | Valida a assinatura dos webhooks da Meta |
| `NEXT_PUBLIC_SITE_URL` | Recomendada | URL pública do CRM (links de convite) |
| `NEXT_PUBLIC_APP_LOCALE` | Não | Idioma da interface; padrão `pt` |
| `AUTOMATION_CRON_SECRET` | Se usar "Aguardar" | Protege o endpoint de cron das automações |
| `META_APP_ID` | Se usar imagem em modelos | Upload do cabeçalho de mídia |
| `ALLOWED_INVITE_HOSTS` | Não | Lista de hosts aceitos nos convites |
| `WHATSAPP_TEMPLATES_DRY_RUN` | Não | `true` simula o envio de modelos (testes e demos) |
| `AI_*` | Não | Ajustes do assistente de IA |

Nunca faça commit do `.env.local`. As variáveis `NEXT_PUBLIC_*` vão para o navegador; não coloque segredos nelas.

## O que mudou em relação ao original

- Português do Brasil como idioma padrão, com textos revisados para soar natural e sem travessões.
- Real (BRL) como moeda padrão no código e no banco (migration `061_br_defaults.sql`).
- Funil padrão de PME (Novo, Em conversa, Orçamento enviado, Fechado) no lugar das cinco etapas originais.
- Três automações novas (Pix, agendamento, descadastro LGPD) e os modelos antigos reescritos para PME.
- "Fora do horário" usando o fuso `America/Sao_Paulo`.
- Avisos de opt-in no assistente de disparo e guia de LGPD.
- Guia `docs/guia-br.md` e este README. O README original está em [docs/README.original.md](./docs/README.original.md) e os demais guias de `docs/` seguem em inglês.

## Limitações

- **Não roda sem backend.** Precisa de um projeto Supabase com todas as migrations aplicadas (59 arquivos, da 001 à 061) e das variáveis obrigatórias. Sem isso, o build passa, mas o app não funciona.
- **WhatsApp só pela API oficial.** Exige app na Meta, WABA, número verificado e modelos aprovados para mensagens ativas. Mensagens de marketing e utilidade são cobradas pela Meta por conversa ou mensagem.
- **Pix sem integração bancária.** A automação envia a chave e pede o comprovante; não gera QR Code dinâmico nem dá baixa automática. Para isso, integre um PSP (Mercado Pago, Asaas, Efí etc.) pela API pública.
- **Opt-in por tag.** Não há campo nativo de consentimento: o guia mostra como fazer com tags e campos personalizados.
- **Contas antigas.** A migration 061 muda só o padrão de contas e negócios novos. Contas já criadas mantêm a moeda que tinham.
- Os testes automatizados rodam em inglês (`NEXT_PUBLIC_APP_LOCALE=en` no `vitest.config.ts`), como no original.

## Créditos e licença

Este projeto é um fork adaptado do **wacrm**:

- Repositório original: https://github.com/ArnasDon/wacrm
- Autor: Arnas Donauskas
- Licença original: MIT, Copyright (c) 2026 Arnas Donauskas

O arquivo [LICENSE](./LICENSE) foi mantido sem alterações, como a licença MIT exige. As adaptações para o Brasil são distribuídas sob a mesma licença MIT.

WhatsApp e Meta são marcas da Meta Platforms, Inc. Pix é marca do Banco Central do Brasil. Este projeto não tem vínculo com essas empresas.
