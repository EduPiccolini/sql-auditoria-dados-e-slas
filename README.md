# Auditoria de Consistência de Dados e Análise de SLAs (SQL)

Projeto de portfólio focado em investigação de integridade de dados e extração de
indicadores de suporte técnico (tempo de resolução, gargalos por fila e aderência a SLA)
a partir de uma base simulada.

> Nota: todos os clientes, chamados e métricas deste repositório são fictícios,
> criados para demonstrar organização de consultas e raciocínio diagnóstico.

## O que este projeto demonstra
- **Auditoria de dados:** detecção de duplicidades, registros órfãos, nulos críticos e divergências de status/datas.
- **Métricas de atendimento:** tempo médio de resolução, gargalos por fila e % de aderência ao SLA.
- **Boas práticas de leitura:** CTEs nomeadas, filtros explícitos para isolar anomalias antes dos cálculos e consultas de conferência prévia.

## Estrutura do repositório
- `schema/01_create_tables.sql` — criação das tabelas (`clientes`, `filas_suporte` e `chamados`).
- `seed/02_insert_simulated_data.sql` — carga de dados fictícios com inconsistências propositais.
- `queries/01_auditoria_consistencia.sql` — consultas de diagnóstico de integridade.
- `queries/02_indicadores_sla_e_filas.sql` — consolidação de tempo médio e aderência ao SLA por fila.

## Cenários simulados e exemplo de saída

### 1. Auditoria de consistência (`01_auditoria_consistencia.sql`)
A base simulada inclui 4 anomalias comuns na rotina de suporte e operação:
- **Duplicidade de protocolo:** `EXT-9001` associado a mais de um chamado (`101` e `103`).
- **Registro órfão:** chamado `104` vinculado ao `cliente_id = 99` (inexistente na tabela `clientes`).
- **Inversão temporal:** chamado `105` com `data_resolucao` anterior à `data_abertura`.
- **Nulo crítico:** chamado `106` com status `RESOLVIDO`, mas sem `data_resolucao`.

### 2. Indicadores por fila (`02_indicadores_sla_e_filas.sql`)
Os registros inválidos são isolados na CTE `base_valida` (`data_resolucao IS NOT NULL` e `data_resolucao >= data_abertura`) para não distorcer as métricas. Exemplo de saída esperada sobre o `seed` atual:

| nome_fila | total_resolvidos_validos | media_horas_resolucao | aderencia_sla_pct | chamados_fora_sla |
| :--- | :---: | :---: | :---: | :---: |
| SQL - Dados/Fiscal | 1 | 18.00 | 0.0 | 1 |
| N1 - Triagem | 1 | 3.00 | 100.0 | 0 |

## Como executar
1. Crie as tabelas com `schema/01_create_tables.sql`.
2. Popule o cenário de testes com `seed/02_insert_simulated_data.sql`.
3. Execute as consultas em `queries/01_auditoria_consistencia.sql` e `queries/02_indicadores_sla_e_filas.sql`.

## Dialeto
Escrito em SQL compatível com **PostgreSQL** (`EXTRACT(EPOCH FROM ...)`, `STRING_AGG` e cast `::numeric`).

## Próximos passos / Conexão com o portfólio
- Adicionar consulta de saneamento seguro com `BEGIN` + `SELECT` de conferência prévia.
- Complementar com o projeto [Playbook de Triagem, SLAs e Operação Assistida](https://github.com/EduPiccolini/playbook-suporte-triagem-operacao-assistida) e futuras automações em Python.
