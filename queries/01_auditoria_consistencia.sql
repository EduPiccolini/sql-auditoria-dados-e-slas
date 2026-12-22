-- 1) Protocolos duplicados
SELECT
    protocolo_externo,
    COUNT(*) AS qtd_registros,
    STRING_AGG(CAST(chamado_id AS VARCHAR), ', ' ORDER BY chamado_id) AS chamados_ids
FROM chamados
WHERE protocolo_externo IS NOT NULL
GROUP BY protocolo_externo
HAVING COUNT(*) > 1;

-- 2) Chamados órfãos (cliente inexistente)
SELECT
    c.chamado_id,
    c.protocolo_externo,
    c.cliente_id,
    c.status_chamado
FROM chamados c
LEFT JOIN clientes cl ON cl.cliente_id = c.cliente_id
WHERE cl.cliente_id IS NULL;

-- 3) Inconsistências de datas e nulos críticos por status
SELECT
    chamado_id,
    protocolo_externo,
    status_chamado,
    data_abertura,
    data_resolucao,
    CASE
        WHEN data_resolucao IS NOT NULL AND data_resolucao < data_abertura
            THEN 'RESOLUCAO_ANTES_ABERTURA'
        WHEN status_chamado IN ('RESOLVIDO', 'FECHADO') AND data_resolucao IS NULL
            THEN 'FINALIZADO_SEM_DATA_RESOLUCAO'
        WHEN data_primeira_resp IS NOT NULL AND data_primeira_resp < data_abertura
            THEN 'PRIMEIRA_RESP_ANTES_ABERTURA'
        ELSE 'OK'
    END AS diagnostico_anomalia
FROM chamados
WHERE (data_resolucao IS NOT NULL AND data_resolucao < data_abertura)
   OR (status_chamado IN ('RESOLVIDO', 'FECHADO') AND data_resolucao IS NULL)
   OR (data_primeira_resp IS NOT NULL AND data_primeira_resp < data_abertura);
