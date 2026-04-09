-- =====================================================
-- Logs de Banco - API Farmácia (MySQL 8+)
-- Adicionando tabela de logs e procedures para registro/consulta.
-- =====================================================

CREATE TABLE IF NOT EXISTS LOGS_BANCO (
  id_log BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nivel ENUM('INFO', 'WARN', 'ERROR', 'DEBUG') NOT NULL DEFAULT 'INFO',
  origem VARCHAR(100) NOT NULL,
  acao VARCHAR(100) NULL,
  mensagem TEXT NOT NULL,
  detalhes JSON NULL,
  id_usuario INT NULL,
  ip_address VARCHAR(45) NULL,
  metodo_http VARCHAR(10) NULL,
  endpoint VARCHAR(255) NULL,
  status_code INT NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  PRIMARY KEY (id_log),
  INDEX idx_logs_banco_criado_em (criado_em),
  INDEX idx_logs_banco_nivel (nivel),
  INDEX idx_logs_banco_origem (origem),
  INDEX idx_logs_banco_id_usuario (id_usuario),

  CONSTRAINT fk_logs_banco_usuario
    FOREIGN KEY (id_usuario)
    REFERENCES USUARIOS (id_usuario)
    ON UPDATE CASCADE
    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_registrar_log_banco $$
CREATE PROCEDURE sp_registrar_log_banco(
  IN p_nivel VARCHAR(10),
  IN p_origem VARCHAR(100),
  IN p_acao VARCHAR(100),
  IN p_mensagem TEXT,
  IN p_detalhes JSON,
  IN p_id_usuario INT,
  IN p_ip_address VARCHAR(45),
  IN p_metodo_http VARCHAR(10),
  IN p_endpoint VARCHAR(255),
  IN p_status_code INT
)
BEGIN
  DECLARE v_nivel VARCHAR(10);

  SET v_nivel = UPPER(IFNULL(p_nivel, 'INFO'));

  IF v_nivel NOT IN ('INFO', 'WARN', 'ERROR', 'DEBUG') THEN
    SET v_nivel = 'INFO';
  END IF;

  INSERT INTO LOGS_BANCO (
    nivel,
    origem,
    acao,
    mensagem,
    detalhes,
    id_usuario,
    ip_address,
    metodo_http,
    endpoint,
    status_code
  ) VALUES (
    v_nivel,
    IFNULL(NULLIF(TRIM(p_origem), ''), 'SISTEMA'),
    NULLIF(TRIM(p_acao), ''),
    p_mensagem,
    p_detalhes,
    p_id_usuario,
    NULLIF(TRIM(p_ip_address), ''),
    NULLIF(TRIM(p_metodo_http), ''),
    NULLIF(TRIM(p_endpoint), ''),
    p_status_code
  );
END $$

DROP PROCEDURE IF EXISTS sp_registrar_log_erro $$
CREATE PROCEDURE sp_registrar_log_erro(
  IN p_origem VARCHAR(100),
  IN p_acao VARCHAR(100),
  IN p_mensagem TEXT,
  IN p_detalhes JSON,
  IN p_id_usuario INT,
  IN p_ip_address VARCHAR(45),
  IN p_metodo_http VARCHAR(10),
  IN p_endpoint VARCHAR(255),
  IN p_status_code INT
)
BEGIN
  CALL sp_registrar_log_banco(
    'ERROR',
    p_origem,
    p_acao,
    p_mensagem,
    p_detalhes,
    p_id_usuario,
    p_ip_address,
    p_metodo_http,
    p_endpoint,
    p_status_code
  );
END $$

DROP PROCEDURE IF EXISTS sp_buscar_logs_banco $$
CREATE PROCEDURE sp_buscar_logs_banco(
  IN p_nivel VARCHAR(10),
  IN p_origem VARCHAR(100),
  IN p_id_usuario INT,
  IN p_data_inicio DATETIME,
  IN p_data_fim DATETIME,
  IN p_limite INT,
  IN p_offset INT
)
BEGIN
  SELECT
    id_log,
    nivel,
    origem,
    acao,
    mensagem,
    detalhes,
    id_usuario,
    ip_address,
    metodo_http,
    endpoint,
    status_code,
    criado_em
  FROM LOGS_BANCO
  WHERE
    (p_nivel IS NULL OR nivel = UPPER(p_nivel))
    AND (p_origem IS NULL OR origem = p_origem)
    AND (p_id_usuario IS NULL OR id_usuario = p_id_usuario)
    AND (p_data_inicio IS NULL OR criado_em >= p_data_inicio)
    AND (p_data_fim IS NULL OR criado_em <= p_data_fim)
  ORDER BY criado_em DESC
  LIMIT IFNULL(NULLIF(p_limite, 0), 100)
  OFFSET IFNULL(p_offset, 0);
END $$

DROP PROCEDURE IF EXISTS sp_limpar_logs_antigos $$
CREATE PROCEDURE sp_limpar_logs_antigos(IN p_dias INT)
BEGIN
  DECLARE v_dias INT DEFAULT 90;

  IF p_dias IS NOT NULL AND p_dias > 0 THEN
    SET v_dias = p_dias;
  END IF;

  DELETE FROM LOGS_BANCO
  WHERE criado_em < (NOW() - INTERVAL v_dias DAY);
END $$

DELIMITER ;

-- ======================
-- Exemplos de uso
-- ======================
-- CALL sp_registrar_log_banco(
--   'INFO',
--   'AutenticacaoService',
--   'login',
--   'Login realizado com sucesso',
--   JSON_OBJECT('email', 'admin@farmacia.com'),
--   1,
--   '127.0.0.1',
--   'POST',
--   '/api/auth/login',
--   200
-- );
--
-- CALL sp_registrar_log_erro(
--   'PacienteService',
--   'criarPaciente',
--   'Erro ao inserir paciente',
--   JSON_OBJECT('motivo', 'email duplicado'),
--   1,
--   '127.0.0.1',
--   'POST',
--   '/api/pacientes',
--   400
-- );
--
-- CALL sp_buscar_logs_banco('ERROR', NULL, NULL, NULL, NULL, 50, 0);
-- CALL sp_limpar_logs_antigos(120);

-- =====================================================
-- Documentação rápida das procedures
-- =====================================================
-- 1) sp_registrar_log_banco
--    Finalidade:
--      Registrar qualquer evento de aplicação na tabela LOGS_BANCO.
--    Quando usar:
--      - Fluxos normais (INFO)
--      - Situações de atenção (WARN)
--      - Erros e exceções (ERROR)
--      - Depuração controlada (DEBUG)
--    O que faz internamente:
--      - Normaliza o nível para maiúsculo
--      - Se o nível for inválido, usa INFO
--      - Define origem como 'SISTEMA' quando vazia
--      - Insere o registro com metadados (usuário, IP, endpoint, status HTTP, etc.)
--
-- 2) sp_registrar_log_erro
--    Finalidade:
--      Atalho para registrar erros padronizados.
--    Quando usar:
--      Sempre que houver falha de regra de negócio, validação, integração ou exceção.
--    O que faz internamente:
--      - Chama sp_registrar_log_banco com nível fixo 'ERROR'
--      - Reaproveita os mesmos metadados e detalhes em JSON
--
-- 3) sp_buscar_logs_banco
--    Finalidade:
--      Consultar logs com filtros opcionais e paginação.
--    Quando usar:
--      - Auditoria operacional
--      - Investigação de incidentes
--      - Monitoramento por período/origem/usuário
--    Filtros disponíveis:
--      - p_nivel, p_origem, p_id_usuario
--      - p_data_inicio, p_data_fim
--      - p_limite (default 100), p_offset (default 0)
--    Observação:
--      Se um filtro for NULL, ele é ignorado.
--
-- 4) sp_limpar_logs_antigos
--    Finalidade:
--      Remover logs antigos para controle de retenção e crescimento da tabela.
--    Quando usar:
--      - Rotina agendada (ex.: evento diário/semanal)
--      - Manutenção periódica de banco
--    Regras:
--      - Remove registros com criado_em anterior a NOW() - INTERVAL p_dias DAY
--      - Se p_dias for NULL ou <= 0, usa 90 dias como padrão

