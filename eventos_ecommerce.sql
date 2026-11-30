USE ecommerce;

SET GLOBAL event_scheduler = ON;

CREATE TABLE IF NOT EXISTS log_auditoria_evento (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    data_execucao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_produtos INT NOT NULL,
    estoque_total INT NOT NULL,
    produtos_baixo_estoque INT NOT NULL,
    observacao VARCHAR(255) NOT NULL
);

DROP EVENT IF EXISTS evt_auditoria_diaria_estoque;

DELIMITER $$
CREATE EVENT evt_auditoria_diaria_estoque
ON SCHEDULE EVERY 1 DAY
STARTS (TIMESTAMP(CURRENT_DATE) + INTERVAL 1 DAY + INTERVAL 2 HOUR)
ON COMPLETION PRESERVE
ENABLE
DO
BEGIN
    DECLARE v_total_produtos INT DEFAULT 0;
    DECLARE v_estoque_total INT DEFAULT 0;
    DECLARE v_baixo_estoque INT DEFAULT 0;

    SELECT
        COUNT(*),
        COALESCE(SUM(estoque), 0),
        COALESCE(SUM(CASE WHEN estoque <= 5 THEN 1 ELSE 0 END), 0)
    INTO
        v_total_produtos,
        v_estoque_total,
        v_baixo_estoque
    FROM produto_estoque;

    INSERT INTO log_auditoria_evento (
        total_produtos,
        estoque_total,
        produtos_baixo_estoque,
        observacao
    )
    VALUES (
        v_total_produtos,
        v_estoque_total,
        v_baixo_estoque,
        CONCAT('Auditoria automatica executada. Itens com estoque <= 5: ', v_baixo_estoque)
    );
END$$
DELIMITER ;

-- Executa uma auditoria inicial imediata para validar o log
INSERT INTO log_auditoria_evento (
    total_produtos,
    estoque_total,
    produtos_baixo_estoque,
    observacao
)
SELECT
    COUNT(*),
    COALESCE(SUM(estoque), 0),
    COALESCE(SUM(CASE WHEN estoque <= 5 THEN 1 ELSE 0 END), 0),
    'Carga inicial de auditoria de estoque'
FROM produto_estoque;

SELECT * FROM log_auditoria_evento;
SHOW EVENTS FROM ecommerce;
