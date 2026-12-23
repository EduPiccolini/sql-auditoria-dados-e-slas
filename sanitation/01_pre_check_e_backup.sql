-- ============================================================================
-- Módulo: Saneamento Seguro em SQL (PostgreSQL 16)
-- Arquivo: sanitation/01_pre_check_e_backup.sql
-- Objetivo: Conferência prévia, contagem de impacto e respaldo antes de
--           qualquer correção em bases simuladas/homologação.
-- ============================================================================

-- 1. Resumo de anomalias conhecidas (espelho de conferência antes do saneamento)
-- 1.1 Protocolos duplicados (ex.: EXT-9001)
SELECT
    protocolo_externo,
    COUNT(*) AS qtd_registros,
    STRING_AGG(chamado_id::text, ', ' ORDER BY chamado_id) AS chamado_ids
FROM chamados
WHERE protocolo_externo IS NOT NULL
GROUP BY protocolo_externo
HAVING COUNT(*) > 1
ORDER BY protocolo_externo;

-- 1.2 Registros órfãos (cliente_id inexistente na tabela clientes)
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

-- 1.3 Inversão temporal (data_resolucao anterior à data_abertura)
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

-- 1.4 Nulo crítico (status RESOLVIDO ou FECHADO sem data_resolucao)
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

-- 2. Respaldo / snapshot em tabela temporária (para conferência na sessão)
-- Em ambientes reais ou testes isolados, prefira criar tabela de backup
-- nomeada com ticket/data antes de qualquer UPDATE ou DELETE.
CREATE TEMP TABLE IF NOT EXISTS tmp_backup_chamados_pre_saneamento AS
SELECT *
FROM chamados;

SELECT COUNT(*) AS total_registros_backup
FROM tmp_backup_chamados_pre_saneamento;
