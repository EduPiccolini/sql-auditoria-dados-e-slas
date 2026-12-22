# Auditoria de Consistência de Dados e Análise de SLAs (SQL)

Projeto de portfólio focado em investigação de integridade de dados e extração de
indicadores de suporte técnico (tempo de resolução, gargalos por fila e aderência a SLA)
a partir de uma base simulada.

> Nota: todos os clientes, chamados e métricas deste repositório são fictícios,
> criados para demonstrar organização de consultas e raciocínio diagnóstico.

## O que este projeto demonstra
- **Auditoria de dados:** detecção de duplicidades, registros órfãos, nulos críticos e divergências de status/datas.
- **Métricas de atendimento:** tempo médio/mediano de resolução, gargalos por fila e % de aderência ao SLA.
- **Boas práticas de leitura:** CTEs nomeadas, filtros explícitos e consultas de conferência antes de qualquer saneamento.

## Como executar
1. Crie as tabelas com `schema/01_create_tables.sql`.
2. Popule o cenário de testes com `seed/02_insert_simulated_data.sql`.
3. Execute as consultas em `queries/01_auditoria_consistencia.sql` e `queries/02_indicadores_sla_e_filas.sql`.

## Dialeto
Escrito em SQL compatível com **PostgreSQL** (funções de janela e intervalos). Para **SQL Server**,
troque `INTERVAL` / `EXTRACT` por `DATEADD` / `DATEDIFF` e `ILIKE` por `LIKE`.
