# Guia para PMEs brasileiras

Este guia complementa o README com o que muda no Brasil: funil, Pix, LGPD e modelos de mensagem prontos para clínica, barbearia e prestador de serviço.

## 1. Funil padrão

Quando você cria o primeiro funil, o wacrm-br já monta quatro etapas:

| Etapa | Quando usar |
|---|---|
| Novo | Chegou mensagem e ninguém respondeu ainda |
| Em conversa | Você está entendendo o que o cliente precisa |
| Orçamento enviado | O valor já está com o cliente |
| Fechado | Pagou (Pix, cartão ou boleto) e virou cliente |

Dá para renomear, mudar a cor ou criar outras etapas em **Funis**. A moeda padrão das contas novas é o Real (R$), definida na migration `061_br_defaults.sql`.

## 2. Automações prontas

Em **Automações → Modelos para começar rápido** aparecem sete modelos. Os três últimos foram criados para este fork:

| Modelo | Gatilho | O que faz |
|---|---|---|
| Mensagem de boas-vindas | Primeira mensagem do contato | Responde na hora e marca uma tag |
| Fora do horário | Mensagem fora das 18h às 9h | Avisa o horário de atendimento |
| Pedido de orçamento | Palavras como "preço", "orçamento", "quanto custa" | Pergunta serviço, prazo e bairro e distribui para a equipe |
| Retomar conversa parada | Sem resposta em 24 horas | Manda um lembrete gentil |
| **Dados para pagamento via Pix** | "pix", "pagamento", "comprovante" | Envia a chave Pix e pede o comprovante |
| **Agendamento** | "agendar", "marcar", "horário", "consulta" | Pede serviço, dia e período e distribui para a equipe |
| **Descadastro (LGPD)** | "sair", "parar", "descadastrar" | Confirma o descadastro e aplica uma tag |

Antes de ativar o modelo de Pix, **troque a chave e o nome do recebedor** no texto da mensagem. O texto padrão usa um CNPJ fictício (`00.000.000/0001-00`).

O wacrm-br não gera QR Code nem confirma pagamento sozinho. Para baixa automática, ligue o webhook do seu banco ou intermediador (Mercado Pago, Asaas, Efí, Banco Inter etc.) à API pública (`/api/v1`, veja `docs/public-api.md`) e mova o negócio para "Fechado".

## 3. LGPD e opt-in

A Meta e a LGPD exigem que você só mande mensagens ativas (disparos e modelos de marketing) para quem aceitou recebê-las. Na prática:

1. **Registre o consentimento.** Crie a tag `opt-in-whatsapp` em Configurações → Tags e campos. Aplique em quem aceitou (formulário do site, balcão, primeira conversa). Se quiser guardar a data, crie o campo personalizado `data_opt_in`.
2. **Dispare só para quem aceitou.** No assistente de disparo, escolha **Filtrar por tags → opt-in-whatsapp**.
3. **Respeite o descadastro.** Ative a automação "Descadastro (LGPD)" com a tag `sem-campanhas` e use essa tag em **Excluir do público por tags** em todo disparo.
4. **Responder é sempre permitido.** Dentro da janela de 24 horas depois da última mensagem do cliente, você pode conversar normalmente.
5. **Dados pessoais.** Telefones, nomes e conversas ficam no seu projeto Supabase. Escolha a região `sa-east-1` (São Paulo) ao criar o projeto, se quiser os dados no Brasil, e informe isso na sua política de privacidade.

Isto não é parecer jurídico. Para casos sensíveis (saúde, por exemplo), fale com quem cuida da sua conformidade.

## 4. Modelos de mensagem (WhatsApp Cloud API)

Mensagens ativas fora da janela de 24 horas precisam de **modelo aprovado pela Meta**. Crie em Configurações → Modelos de mensagem. Sugestões (idioma `pt_BR`, as variáveis `{{1}}`, `{{2}}`... são preenchidas no envio):

### Clínica (categoria: Utilidade)

Nome: `confirmacao_consulta`

```
Olá, {{1}}! Sua consulta com {{2}} está marcada para {{3}} às {{4}}.
Responda SIM para confirmar ou REMARCAR se precisar trocar o horário.
```

Nome: `lembrete_retorno`

```
Oi, {{1}}! Já faz {{2}} meses desde sua última consulta na {{3}}. Quer agendar o retorno? É só responder esta mensagem.
```

### Barbearia e estética (categoria: Utilidade)

Nome: `lembrete_horario`

```
Fala, {{1}}! Lembrete do seu horário amanhã, {{2}}, às {{3}}, com {{4}}.
Se não puder vir, avise por aqui que a gente libera a vaga.
```

Nome: `volta_cliente` (categoria: Marketing, só para quem tem opt-in)

```
Oi, {{1}}! Faz um tempinho que você não aparece por aqui. Esta semana o corte + barba sai por {{2}}. Quer que eu reserve um horário?
```

### Prestador de serviço (categoria: Utilidade)

Nome: `orcamento_enviado`

```
Olá, {{1}}! Segue o orçamento de {{2}}: valor total de {{3}}, com prazo de {{4}}.
Aceitamos Pix e cartão. Posso confirmar o serviço?
```

Nome: `cobranca_pix`

```
Oi, {{1}}! O pagamento de {{2}}, no valor de {{3}}, vence em {{4}}.
Chave Pix: {{5}}. Depois é só mandar o comprovante por aqui.
```

Dicas de aprovação: não use só variáveis no começo ou no fim do texto, preencha os exemplos de cada variável e evite promessas promocionais em modelos de Utilidade.

## 5. Número de demonstração

Para mostrar o CRM a clientes sem expor um número real, use o **número de teste** que a Meta cria no app (WhatsApp → API Setup) e ligue `WHATSAPP_TEMPLATES_DRY_RUN=true` no ambiente de demonstração.
