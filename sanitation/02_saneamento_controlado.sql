-- Exemplo ilustrativo para PostgreSQL 16 (base simulada)
-- Objetivo: tratar nulo crítico do chamado 106 apenas após conferência explícita.

BEGIN;

-- 1) Conferência prévia do alvo
SELECT chamado_id, status_chamado, data_abertura, data_primeira_resp, data_resolucao
FROM chamados
WHERE chamado_id = 106;

-- 2) Correção pontual (exemplo: registrar ou quarentenar conforme regra acordada)
-- UPDATE chamados
-- SET status_chamado = 'EM_ANALISE'
-- WHERE chamado_id = 106
--   AND status_chamado = 'RESOLVIDO'
--   AND data_resolucao IS NULL;

-- 3) Conferência pós-alteração antes de efetivar
SELECT chamado_id, status_chamado, data_resolucao
FROM chamados
WHERE chamado_id = 106;

-- Em testes, prefira ROLLBACK; só use COMMIT após validação do responsável.
ROLLBACK;
