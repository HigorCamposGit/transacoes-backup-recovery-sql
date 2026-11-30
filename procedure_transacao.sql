-- ============================================================================
-- PARTE 2: TRANSAÇÃO COM PROCEDURE (ROLLBACK TOTAL E PARCIAL COM SAVEPOINT)
-- ============================================================================

USE ecommerce;

-- ----------------------------------------------------------------------------
-- 1. PROCEDURE COM VERIFICAÇÃO DE ERRO E ROLLBACK TOTAL
-- Se ocorrer qualquer erro de SQL (SQLEXCEPTION) ou estoque insuficiente,
-- desfaz toda a transação via ROLLBACK.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_processa_pedido_com_rollback_total;

DELIMITER //

CREATE PROCEDURE sp_processa_pedido_com_rollback_total (
    IN p_id_pedido INT,
    IN p_id_produto INT,
    IN p_quantidade INT
)
BEGIN
    DECLARE v_preco DECIMAL(10,2);
    DECLARE v_estoque_atual INT;
    DECLARE v_erro_sql BOOL DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_erro_sql = TRUE;

    START TRANSACTION;

    -- Consulta preço e estoque bloqueando a linha para evitar concorrência
    SELECT preco, estoque
      INTO v_preco, v_estoque_atual
      FROM produto_estoque
     WHERE id_produto = p_id_produto
       FOR UPDATE;

    -- Verifica se o produto existe e se há estoque suficiente
    IF v_erro_sql OR v_preco IS NULL OR v_estoque_atual < p_quantidade OR p_quantidade <= 0 THEN
        ROLLBACK;
        SELECT 'ERRO: Transacao revertida via ROLLBACK total (produto inexistente ou estoque insuficiente).' AS resultado;
    ELSE
        UPDATE produto_estoque
           SET estoque = estoque - p_quantidade
         WHERE id_produto = p_id_produto;

        INSERT INTO pedido_transacao (id_pedido, id_produto, quantidade, valor_total, status_pedido)
        VALUES (p_id_pedido, p_id_produto, p_quantidade, (v_preco * p_quantidade), 'confirmado');

        IF v_erro_sql THEN
            ROLLBACK;
            SELECT 'ERRO SQL: Transacao revertida via ROLLBACK total.' AS resultado;
        ELSE
            COMMIT;
            SELECT 'SUCESSO: Pedido confirmado e estoque atualizado via COMMIT.' AS resultado;
        END IF;
    END IF;
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- 2. PROCEDURE COM SAVEPOINT (ROLLBACK PARCIAL)
-- Confirma o pedido principal e tenta aplicar um item bônus; se o bônus falhar,
-- desfaz apenas até o SAVEPOINT e mantém o pedido principal com COMMIT.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_processa_lote_com_savepoint;

DELIMITER //

CREATE PROCEDURE sp_processa_lote_com_savepoint (
    IN p_id_pedido_principal INT,
    IN p_id_produto_principal INT,
    IN p_qtd_principal INT,
    IN p_id_pedido_extra INT,
    IN p_id_produto_extra INT,
    IN p_qtd_extra INT
)
BEGIN
    DECLARE v_preco_principal DECIMAL(10,2);
    DECLARE v_estoque_principal INT;
    DECLARE v_preco_extra DECIMAL(10,2);
    DECLARE v_estoque_extra INT;

    START TRANSACTION;

    -- Etapa 1: Pedido principal
    SELECT preco, estoque
      INTO v_preco_principal, v_estoque_principal
      FROM produto_estoque
     WHERE id_produto = p_id_produto_principal
       FOR UPDATE;

    IF v_preco_principal IS NULL OR v_estoque_principal < p_qtd_principal THEN
        ROLLBACK;
        SELECT 'ERRO: Pedido principal invalido. ROLLBACK total executado.' AS resultado;
    ELSE
        UPDATE produto_estoque
           SET estoque = estoque - p_qtd_principal
         WHERE id_produto = p_id_produto_principal;

        INSERT INTO pedido_transacao (id_pedido, id_produto, quantidade, valor_total, status_pedido)
        VALUES (p_id_pedido_principal, p_id_produto_principal, p_qtd_principal, (v_preco_principal * p_qtd_principal), 'confirmado');

        -- Cria ponto de salvamento antes da etapa 2
        SAVEPOINT sp_antes_pedido_extra;

        -- Etapa 2: Pedido extra (pode falhar sem cancelar o pedido principal)
        SELECT preco, estoque
          INTO v_preco_extra, v_estoque_extra
          FROM produto_estoque
         WHERE id_produto = p_id_produto_extra
           FOR UPDATE;

        IF v_preco_extra IS NULL OR v_estoque_extra < p_qtd_extra THEN
            ROLLBACK TO SAVEPOINT sp_antes_pedido_extra;
            COMMIT;
            SELECT 'PARCIAL: Pedido principal salvo; pedido extra revertido via ROLLBACK TO SAVEPOINT.' AS resultado;
        ELSE
            UPDATE produto_estoque
               SET estoque = estoque - p_qtd_extra
             WHERE id_produto = p_id_produto_extra;

            INSERT INTO pedido_transacao (id_pedido, id_produto, quantidade, valor_total, status_pedido)
            VALUES (p_id_pedido_extra, p_id_produto_extra, p_qtd_extra, (v_preco_extra * p_qtd_extra), 'confirmado');

            COMMIT;
            SELECT 'TOTAL: Pedido principal e pedido extra confirmados com sucesso.' AS resultado;
        END IF;
    END IF;
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- 3. TESTES DAS PROCEDURES
-- ----------------------------------------------------------------------------
-- Teste A: Sucesso com COMMIT
CALL sp_processa_pedido_com_rollback_total(2001, 3, 2);

-- Teste B: Falha por estoque insuficiente -> ROLLBACK total
CALL sp_processa_pedido_com_rollback_total(2002, 3, 999);

-- Teste C: Pedido principal válido + extra sem estoque -> ROLLBACK parcial (SAVEPOINT)
CALL sp_processa_lote_com_savepoint(2003, 1, 1, 2004, 1, 500);

-- Conferência final
SELECT * FROM produto_estoque ORDER BY id_produto;
SELECT * FROM pedido_transacao ORDER BY id_pedido;