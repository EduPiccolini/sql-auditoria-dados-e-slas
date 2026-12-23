-- ============================================================================
-- Módulo: Saneamento Seguro em SQL (PostgreSQL 16)
-- Arquivo: sanitation/03_pos_check_e_auditoria.sql
-- Objetivo: Revalidar integridade dos dados e métricas de SLA após a execução
--           do saneamento controlado (02_saneamento_controlado.sql).
-- ============================================================================

-- 1. Re-checagem de anomalias conhecidas (deve refletir o que foi tratado)
-- 1.1 Protocolos duplicados
SELECT
    protocolo_externo,
    COUNT(*) AS qtd_registros,
    STRING_AGG(chamado_id::text, ', ' ORDER BY chamado_id) AS chamado_ids
FROM chamados
WHERE protocolo_externo IS NOT NULL
GROUP BY protocolo_externo
HAVING COUNT(*) > 1
ORDER BY protocolo_externo;

-- 1.2 Registros órfãos (cliente_id inexistente)
SELECT
    c.chamado_id,
    c.protocolo_externo,
    c.cliente_id,
    c.fila_id,
    c.status_chamado
FROM chamados c
LEFT JOIN clientes cl ON cl.cliente_id = c.cliente_id
WHERE cl.cliente_id IS NULL
ORDER BY c.chamado_id;

-- 1.3 Inversão temporal
SELECT
    chamado_id,
    protocolo_externo,
    status_chamado,
    data_abertura,
    data_resolucao
FROM chamados
WHERE data_resolucao IS NOT NULL
  AND data_resolucao < data_abertura
ORDER BY chamado_id;

-- 1.4 Nulos críticos em chamados resolvidos/fechados
SELECT
    chamado_id,
    protocolo_externo,
    status_chamado,
    data_abertura,
    data_resolucao
FROM chamados
WHERE status_chamado IN ('RESOLVIDO', 'FECHADO')
  AND data_resolucao IS NULL
ORDER BY chamado_id;

-- 2. Comparação de contagem contra o snapshot temporário (se existir na sessão)
-- Caso não tenha rodado 01_pre_check_e_backup.sql na mesma sessão, valide
-- manualmente o total esperado de registros na tabela chamados.
SELECT
    COUNT(*) AS total_chamados_atual
FROM chamados;

-- 3. Conferência de indicadores por fila (espelho de 02_indicadores_sla_e_filas.sql)
WITH base_valida AS (
    SELECT
        c.chamado_id,
        c.fila_id,
        f.nome_fila,
        f.sla_resolucao_horas,
        EXTRACT(EPOCH FROM (c.data_resolucao - c.data_abertura)) / 3600.0 AS horas_resolucao
    FROM chamados c
    JOIN filas_suporte f ON f.fila_id = c.fila_id
    WHERE c.data_resolucao IS NOT NULL
      AND c.data_resolucao >= c.data_abertura
)
SELECT
    nome_fila,
    COUNT(*) AS total_resolvidos_validos,
    ROUND(AVG(horas_resolucao)::numeric, 2) AS media_horas_resolucao,
    ROUND(
        100.0 * SUM(CASE WHEN horas_resolucao <= sla_resolucao_horas THEN 1 ELSE 0 END)::numeric
        / NULLIF(COUNT(*), 0),
        1
    ) AS aderencia_sla_pct,
    SUM(CASE WHEN horas_resolucao > sla_resolucao_horas THEN 1 ELSE 0 END) AS chamados_fora_sla
FROM base_valida
GROUP BY nome_fila, sla_resolucao_horas
ORDER BY nome_fila;
