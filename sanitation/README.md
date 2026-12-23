# Saneamento Seguro em SQL (Módulo Complementar)

Módulo complementar do repositório `sql-auditoria-dados-e-slas` focado em correção
controlada de inconsistências após a etapa de auditoria, priorizando conferência
prévia, rastreabilidade, reversibilidade e validação pós-alteração.

> Nota: este módulo opera sobre a base simulada e fictícia do repositório
> (tabelas `clientes`, `filas_suporte` e `chamados`), sem uso de dados reais ou
> sensíveis.

## Regra de Ouro
Nunca aplique `UPDATE` ou `DELETE` direto em produção/homologação sem:
1. Identificar o escopo exato (`chamado_id` / `cliente_id` / `protocolo_externo`).
2. Registrar aprovação ou ticket de mudança.
3. Validar em transação (`BEGIN` + conferência + `ROLLBACK` em teste; `COMMIT` apenas após aceite).

## Arquivos do Módulo
- `01_pre_check_e_backup.sql` — consultas de conferência prévia, contagem de impacto e respaldo/snapshot antes da alteração.
- `02_saneamento_controlado.sql` — scripts transacionais de correção/quarentena com conferência do antes e depois.
- `03_pos_check_e_auditoria.sql` — reexecução das consultas de auditoria e métricas de SLA para confirmar ausência de regressões.

## Documentação de Apoio
- [`../docs/roteiro_saneamento_seguro.md`](../docs/roteiro_saneamento_seguro.md) — passo a passo operacional, critérios de decisão por cenário e checklist de encerramento.

## Como Executar (PostgreSQL 16)
1. Garanta que o schema e o seed base já foram aplicados (`schema/01_create_tables.sql` e `seed/02_insert_simulated_data.sql`).
2. Rode `sanitation/01_pre_check_e_backup.sql` e revise os registros afetados.
3. Execute `sanitation/02_saneamento_controlado.sql` em modo de teste (com `ROLLBACK`), conferindo os retornos.
4. Após validação do responsável, ajuste para `COMMIT` (quando aplicável) e rode `sanitation/03_pos_check_e_auditoria.sql`.

## Critérios por Tipo de Anomalia
- **Protocolo duplicado (ex.: `EXT-9001`):** confirmar qual registro é legítimo antes de unificar, cancelar ou mover histórico.
- **Registro órfão (ex.: `cliente_id` inexistente):** validar cadastro/carga de origem antes de reatribuir ou isolar em quarentena.
- **Inversão temporal / nulo crítico:** checar origem do evento/integração; evitar preencher datas inventadas sem regra de negócio documentada.
