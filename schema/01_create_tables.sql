CREATE TABLE clientes (
    cliente_id      INT PRIMARY KEY,
    nome_cliente    VARCHAR(120) NOT NULL,
    segmento        VARCHAR(40)  NOT NULL,
    ativo           BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE filas_suporte (
    fila_id             INT PRIMARY KEY,
    nome_fila           VARCHAR(80) NOT NULL,
    sla_resolucao_horas INT         NOT NULL
);

CREATE TABLE chamados (
    chamado_id          INT PRIMARY KEY,
    protocolo_externo   VARCHAR(40),
    cliente_id          INT, -- propositalmente sem FK rígida para simular órfãos em auditoria
    fila_id             INT REFERENCES filas_suporte(fila_id),
    prioridade          VARCHAR(10) NOT NULL, -- P1, P2, P3, P4
    status_chamado      VARCHAR(30) NOT NULL, -- ABERTO, EM_ANALISE, RESOLVIDO, FECHADO
    data_abertura       TIMESTAMP   NOT NULL,
    data_primeira_resp  TIMESTAMP,
    data_resolucao      TIMESTAMP
);
