INSERT INTO clientes VALUES
    (1, 'Varejo Horizonte', 'Varejo', TRUE),
    (2, 'Logistica Sul',    'Logistica', TRUE),
    (3, 'Clinica Vida',     'Saude', FALSE);

INSERT INTO filas_suporte VALUES
    (10, 'N1 - Triagem',      4),
    (20, 'N2 - Aplicacao',    8),
    (30, 'SQL - Dados/Fiscal', 12);

INSERT INTO chamados VALUES
    -- Caso normal dentro do SLA
    (101, 'EXT-9001', 1, 10, 'P2', 'FECHADO',   '2026-12-10 09:00:00', '2026-12-10 09:20:00', '2026-12-10 12:00:00'),
    -- Estouro de SLA em fila fiscal/SQL
    (102, 'EXT-9002', 2, 30, 'P1', 'RESOLVIDO', '2026-12-10 08:00:00', '2026-12-10 08:40:00', '2026-12-11 02:00:00'),
    -- Duplicidade de protocolo_externo
    (103, 'EXT-9001', 1, 10, 'P2', 'ABERTO',    '2026-12-10 09:05:00', NULL,                  NULL),
    -- Cliente inexistente (registro órfão)
    (104, 'EXT-9004', 99, 20, 'P3', 'EM_ANALISE','2026-12-11 10:00:00', '2026-12-11 11:00:00', NULL),
    -- Inconsistência temporal: resolução anterior à abertura
    (105, 'EXT-9005', 3, 20, 'P4', 'FECHADO',   '2026-12-12 14:00:00', '2026-12-12 14:15:00', '2026-12-12 13:00:00'),
    -- Resolvido sem data_resolucao (nulo crítico)
    (106, 'EXT-9006', 2, 30, 'P2', 'RESOLVIDO', '2026-12-12 09:00:00', '2026-12-12 09:50:00', NULL);
