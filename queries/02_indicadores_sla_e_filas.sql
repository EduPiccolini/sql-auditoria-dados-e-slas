WITH base_valida AS (
    SELECT
        c.chamado_id,
        f.nome_fila,
        c.prioridade,
        f.sla_resolucao_horas,
        EXTRACT(EPOCH FROM (c.data_resolucao - c.data_abertura)) / 3600.0 AS horas_resolucao
    FROM chamados c
    JOIN filas_suporte f ON f.fila_id = c.fila_id
    WHERE c.status_chamado IN ('RESOLVIDO', 'FECHADO')
      AND c.data_resolucao IS NOT NULL
      AND c.data_resolucao >= c.data_abertura
)
SELECT
    nome_fila,
    COUNT(*) AS total_resolvidos_validos,
    ROUND(AVG(horas_resolucao)::numeric, 2) AS media_horas_resolucao,
    ROUND((
        100.0 * SUM(CASE WHEN horas_resolucao <= sla_resolucao_horas THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
    )::numeric, 1) AS aderencia_sla_pct,
    SUM(CASE WHEN horas_resolucao > sla_resolucao_horas THEN 1 ELSE 0 END) AS chamados_fora_sla
FROM base_valida
GROUP BY nome_fila
ORDER BY aderencia_sla_pct ASC, media_horas_resolucao DESC;
