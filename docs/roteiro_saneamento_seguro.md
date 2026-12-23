# Roteiro de Saneamento Seguro em SQL

Guia operacional para conduzir correções de dados de forma controlada,
auditável e reversível após a identificação de inconsistências em bases
simuladas ou ambientes de homologação.

> Nota: este roteiro é voltado a cenários fictícios e de portfólio (tabelas
> `clientes`, `filas_suporte` e `chamados`), sem uso de dados reais ou
> sensíveis.

## 1. Princípios de Execução
- **Diagnóstico antes da ação:** nunca altere registros apenas por intuição; valide
  a causa raiz e o escopo exato antes de escrever `UPDATE` ou `DELETE`.
- **Menor impacto possível:** restrinja alterações por identificadores explícitos
  (`chamado_id`, `cliente_id`, `protocolo_externo`) e condições verificadas.
- **Reversibilidade:** tenha respaldo prévio e plano de rollback definido antes
  de confirmar qualquer mudança.
- **Separação de responsabilidades:** correção pontual de dado não substitui
  ajuste de regra de negócio, integração ou validação de entrada.

## 2. Passo a Passo Operacional
1. **Abertura e registro:** documente o incidente/ticket, o motivo da correção,
   a quantidade esperada de registros afetados e o responsável pela aprovação.
2. **Pré-checagem e respaldo (`sanitation/01_pre_check_e_backup.sql`):**
   - Liste duplicidades, registros órfãos, inversões temporais e nulos críticos.
   - Gere o snapshot/backup temporário da sessão para conferência.
3. **Simulação em transação (`sanitation/02_saneamento_controlado.sql`):**
   - Execute dentro de `BEGIN` com consultas de conferência do antes e do depois.
   - Mantenha `ROLLBACK` durante testes e validação técnica.
4. **Efetivação controlada:**
   - Somente após aceite formal, altere o encerramento da transação para `COMMIT`
     (ou aplique o lote aprovado em janela combinada).
5. **Pós-checagem e auditoria (`sanitation/03_pos_check_e_auditoria.sql`):**
   - Reexecute as verificações de integridade e os indicadores por fila/SLA.
   - Confirme que não houve regressão de contagem nem distorção de métricas.

## 3. Critérios de Decisão por Cenário
- **Protocolo duplicado:** confirmar qual lançamento representa o evento válido e
  qual é duplicata/reprocessamento antes de unificar, cancelar ou mover histórico.
- **Registro órfão:** verificar origem da carga ou cadastro ausente; evitar apagar
  histórico sem registro de auditoria ou tabela de quarentena.
- **Inversão temporal:** investigar fuso horário, origem do evento ou falha de
  integração antes de sobrescrever datas.
- **Nulo crítico em chamado encerrado:** validar com operação/suporte se o status
  foi marcado indevidamente ou se falta carimbo de resolução; não inventar datas.

## 4. Checklist de Encerramento
- [ ] Escopo e aprovação registrados.
- [ ] Backup/snapshot conferido antes da alteração.
- [ ] Teste com `ROLLBACK` executado sem erros.
- [ ] `COMMIT` aplicado (quando cabível) e `03_pos_check_e_auditoria.sql` validado.
- [ ] Resumo anexado ao chamado ou registro de mudança.
