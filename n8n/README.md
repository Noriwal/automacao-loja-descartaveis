# Instalar e testar o atendimento

O fluxo [Loja Descartáveis | Atendimento WhatsApp](workflows/workflow_n8n_webhook_principal_limpo.json) usa nós nativos do n8n. O webhook recebe mensagens privadas da instância da loja. A primeira entrega de cada mensagem é registrada no PostgreSQL; reentregas do mesmo evento são descartadas. O catálogo responde com dados do banco, e a OpenAI cuida da transcrição, da busca por foto, da voz e das respostas que não foram resolvidas pelo catálogo.

## 1. Preparar o PostgreSQL

**VPS existente.** Crie um banco dedicado à loja ou use o banco da loja já existente. Execute `database/schema.sql` e depois `database/02-atendimento.sql` nesse banco. Conceda à credencial n8n acesso de leitura à tabela `products` e `categories`, acesso de leitura, inserção e atualização a `conversations`, acesso de leitura e inserção a `loja_handoffs` e uso da sequência de `conversations.id`.

**Instalação nova em Docker Compose.** Copie `.env.example` para `.env`. Preencha `POSTGRES_PASSWORD`, `N8N_ENCRYPTION_KEY` e `EVOLUTION_API_KEY` com valores aleatórios distintos. Use uma senha PostgreSQL hexadecimal (por exemplo, gerada por `openssl rand -hex 32`), pois ela também entra na URI da Evolution. Em Linux, prepare o volume local com `install -d -m 0700 n8n_data && sudo chown 1000:1000 n8n_data`. Execute `docker compose up -d`. O Postgres aplica o schema e a migração no primeiro início com o diretório de dados vazio. Use o editor em `http://localhost:5678`, ou configure a URL HTTPS do seu proxy em `N8N_WEBHOOK_URL`.

Para aplicar os scripts a um banco que já existe no Compose:

```bash
docker compose exec -T postgres_db sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/schema.sql
docker compose exec -T postgres_db sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < database/02-atendimento.sql
```

Carregue `database/seed.sql` somente em um banco de testes. Em produção, cadastre os produtos reais. `stock_quantity = NULL` indica estoque a confirmar, zero indica sem estoque e `active = false` tira o produto da busca. Para envio de fotos, preencha `image_url` com a URL HTTPS acessível à Evolution.

## 2. Importar e conectar as credenciais

Importe o JSON do fluxo principal. No nó **Configuração**, ajuste a URL da Evolution, o nome da instância da loja e o nome comercial. No Compose deste projeto, a URL interna para o n8n é `http://evolution:8080`. Na VPS existente, use o endereço que o seu contêiner n8n consegue alcançar. Use a instância dedicada à loja para preservar os webhooks de outros bots.

| Credencial no n8n | Tipo | Valor |
| --- | --- | --- |
| PostgreSQL Loja | Postgres | Banco do catálogo, usuário, senha e host. No Compose, o host é `postgres_db` e a porta é `5432`. |
| Webhook Loja | Header Auth | Nome `X-Loja-Webhook` e um segredo próprio para o webhook |
| Evolution Loja | Header Auth | Nome `apikey` e chave da Evolution |
| OpenAI Loja | Header Auth | Nome `Authorization` e valor `Bearer SUA_CHAVE` |

Selecione a credencial correspondente em cada nó. Em uma instância que já usa a rota `bot`, escolha uma rota exclusiva no nó **Webhook Principal**, como `loja-descartaveis`.

## 3. Ligar a Evolution ao n8n

Conecte o WhatsApp da loja à instância Baileys da Evolution. Publique o workflow e configure o webhook **dessa instância** para o evento `MESSAGES_UPSERT`. Use a URL de produção do nó, por padrão `https://SEU_N8N/webhook/bot`. No Compose, a Evolution pode acessar `http://n8n:5678/webhook/bot` pela rede interna.

Configure **Webhook por eventos** e **Webhook Base64** como desativados. A mídia é obtida pelo identificador da mensagem, na API da Evolution. Defina o cabeçalho `X-Loja-Webhook` com o mesmo segredo da credencial **Webhook Loja**. Em versões com API v2 compatível, a configuração pode ser enviada por `POST /webhook/set/{instance}` com autenticação `apikey` e este corpo:

```json
{
  "webhook": {
    "enabled": true,
    "url": "https://SEU_N8N/webhook/bot",
    "byEvents": false,
    "base64": false,
    "events": ["MESSAGES_UPSERT"],
    "headers": { "X-Loja-Webhook": "SEGREDO_DO_WEBHOOK" }
  }
}
```

Se já houver um webhook nessa instância, revise o destino e os eventos antes de alterá-lo. O webhook da loja precisa receber o formato padrão da Evolution para `messages.upsert`.

## 4. Testar com um número de homologação

| Teste | Resultado esperado |
| --- | --- |
| Enviar “Vocês têm copos de 200 ml?” | Produto de 200 ml, preço e situação do estoque do catálogo |
| Enviar “Manda foto do copo 200 ml” | Foto da primeira opção com legenda, se cadastrada |
| Enviar áudio pedindo um item | Transcrição, busca e resposta em voz. Se a síntese falhar, envia texto |
| Enviar uma foto de um produto | Sugestões parecidas do catálogo, conforme a identificação da foto |
| Reenviar o mesmo evento com o mesmo ID | Uma única resposta do bot |
| Enviar mensagem pelo próprio número da loja ou em grupo | O bot ignora a mensagem |
| Enviar “Quero falar com um atendente”, seguido de outra pergunta | A primeira mensagem abre um protocolo e a seguinte fica registrada para a equipe, sem resposta automática |

O webhook confirma o recebimento imediatamente. A confirmação do envio ao WhatsApp é verificada separadamente, pelo ID retornado pela Evolution. Em caso de falha de envio, a execução do n8n fica com erro e a mensagem original continua no histórico. Confira a entrega antes de tentar um reenvio manual. Execuções bem-sucedidas são descartadas pelo workflow; restrinja o acesso às execuções com erro, pois elas podem conter dados dos clientes.

## Fila de atendimento humano

A equipe pode consultar os protocolos abertos pelo banco e continuar o atendimento no WhatsApp da loja. O protocolo exibe o número ao cliente. Para consultar:

```sql
SELECT id, customer_whatsapp_id, opened_at
FROM loja_handoffs
WHERE closed_at IS NULL
ORDER BY opened_at;
```

Depois de encerrar o atendimento humano, preencha `closed_at` com `now()` no protocolo correspondente. As novas mensagens daquele cliente voltam a ser atendidas pelo bot.
