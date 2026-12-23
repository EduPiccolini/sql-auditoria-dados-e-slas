# Auditoria de Consistência de Dados e Análise de SLAs (SQL)

Projeto de portfólio focado em investigação de integridade de dados e extração de
indicadores de suporte técnico (tempo médio de resolução, gargalos por fila e
aderência a SLA) a partir de uma base simulada, estruturado para **PostgreSQL 16**
com validação automatizada via GitHub Actions.

> Nota: todos os clientes, chamados, métricas e cenários deste repositório são
> fictícios, criados para demonstrar organização de consultas, raciocínio
> diagnóstico e saneamento controlado.

## O que este projeto demonstra
- **Auditoria de dados:** detecção de protocolos duplicados, registros órfãos,
  nulos críticos e inversões temporais.
- **Indicadores de atendimento:** tempo médio de resolução, gargalos por fila e
  % de aderência ao SLA, isolando registros inválidos antes do cálculo.
- **Boas práticas de leitura e execução:** CTEs nomeadas, filtros explícitos,
  funções nativas do PostgreSQL (`EXTRACT`, `STRING_AGG`, `::numeric`) e fluxo
  de conferência antes de qualquer correção.
- **Saneamento seguro (módulo complementar):** scripts transacionais em
  `sanitation/` com pré-checagem, respaldo, simulação em `ROLLBACK` e
  pós-checagem.

## Estrutura do Repositório
- `schema/01_create_tables.sql` — DDL das tabelas `clientes`, `filas_suporte` e
  `chamados`.
- `seed/02_insert_simulated_data.sql` — massa de dados fictícia com anomalias
  propositais.
- `queries/01_auditoria_consistencia.sql` — consultas de diagnóstico de
  integridade.
- `queries/02_indicadores_sla_e_filas.sql` — métricas por fila e aderência ao
  SLA.
- `sanitation/README.md` — guia do módulo complementar de saneamento seguro.
- `sanitation/01_pre_check_e_backup.sql` — conferência prévia, contagem de
  impacto e snapshot temporário.
- `sanitation/02_saneamento_controlado.sql` — correção/quarentena em
  transação (`BEGIN` / `ROLLBACK` / `COMMIT`).
- `sanitation/03_pos_check_e_auditoria.sql` — revalidação pós-alteração e
  espelho de SLA.
- `docs/roteiro_saneamento_seguro.md` — passo a passo operacional, critérios de
  decisão e checklist de encerramento.

## Cenários Simulados e Exemplo de Saída
O `seed` inclui falhas intencionais para treinar triagem antes da leitura de
indicadores:
- **Protocolo duplicado** (ex.: `EXT-9001`).
- **Registro órfão** (`cliente_id` sem correspondência em `clientes`).
- **Inversão temporal** (`data_resolucao` anterior a `data_abertura`).
- **Nulo crítico** (`RESOLVIDO`/`FECHADO` sem carimbo de resolução).

Na medição de SLA (`queries/02_indicadores_sla_e_filas.sql`), registros
inconsistentes (como os chamados `105` e `106` no cenário base) ficam isolados
para não distorcer a leitura — por exemplo, `18.00 h` / `0.0%` na fila
`SQL - Dados/Fiscal` e `3.00 h` / `100.0%` na fila `N1 - Triagem`.

## Como Executar (PostgreSQL 16)
1. Crie as tabelas com `schema/01_create_tables.sql`.
2. Popule o cenário de testes com `seed/02_insert_simulated_data.sql`.
3. Execute `queries/01_auditoria_consistencia.sql` e
   `queries/02_indicadores_sla_e_filas.sql`.
4. Para correções controladas em ambiente de teste/homologação, siga o fluxo em
   [`sanitation/README.md`](sanitation/README.md) e
   [`docs/roteiro_saneamento_seguro.md`](docs/roteiro_saneamento_seguro.md).

## Projetos Relacionados
- [Playbook de Triagem, SLAs e Operação Assistida](https://github.com/EduPiccolini/playbook-suporte-triagem-operacao-assistida) — padronização de severidade (P1–P4), escalonamento e operação assistida.
- [Analisador de Logs e Validador de Planilhas (Python 3)](https://github.com/EduPiccolini/python-analisador-logs-validacao-csv) — automação com biblioteca padrão para CSVs e logs.
