# Automação Loja Descartáveis

Atendimento via WhatsApp com Evolution API, n8n, PostgreSQL e OpenAI. O fluxo consulta o catálogo da loja e responde com os preços e o estoque cadastrados. Áudios são transcritos e podem receber resposta em voz. Fotos do cliente servem para procurar itens parecidos, e as fotos cadastradas podem ser enviadas pelo WhatsApp. A equipe pode assumir uma conversa pela fila de atendimento humano.

## Começar

- [Instalação, credenciais e teste do workflow](n8n/README.md)
- [Workflow n8n para importar](n8n/workflows/workflow_n8n_webhook_principal_limpo.json)
- [Schema do catálogo](database/schema.sql) e [migração do atendimento](database/02-atendimento.sql)
- [Catálogo de demonstração](database/seed.sql)

O guia cobre tanto a instalação em Docker Compose quanto o uso de uma VPS com n8n e Evolution API existentes. O fluxo trabalha com consultas de catálogo e transferência para a equipe. O fechamento de pedidos e pagamentos é feito pelo atendimento humano.
