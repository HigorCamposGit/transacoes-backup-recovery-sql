-- ============================================================================
-- PARTE 1: TRANSAÇÕES DIRETAS NO MYSQL (AUTOCOMMIT, START TRANSACTION,
-- ROLLBACK E COMMIT) - CENÁRIO E-COMMERCE
-- ============================================================================

CREATE DATABASE IF NOT EXISTS ecommerce
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE ecommerce;

-- Estrutura base para testar transações de consultas e modificações
CREATE TABLE IF NOT EXISTS produto_estoque (
    id_produto INT PRIMARY KEY,
    nome_produto VARCHAR(120) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pedido_transacao (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    status_pedido ENUM('pendente', 'confirmado', 'cancelado') NOT NULL DEFAULT 'pendente',
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pedido_transacao_produto
        FOREIGN KEY (id_produto) REFERENCES produto_estoque(id_produto)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Carga inicial de produtos (garantindo que rode em modo autocommit antes dos testes)
SET autocommit = 1;

INSERT IGNORE INTO produto_estoque (id_produto, nome_produto, preco, estoque) VALUES
(1, 'Notebook Gamer 16GB', 4590.00, 10),
(2, 'Monitor Ultrawide 29', 1490.00, 15),
(3, 'Teclado Mecanico Wireless', 320.00, 30);

-- Consulta inicial
SELECT * FROM produto_estoque ORDER BY id_produto;

-- ----------------------------------------------------------------------------
-- 1. DESABILITAR AUTOCOMMIT E TESTAR ROLLBACK
-- Com autocommit = 0, nenhuma alteração entra definitivamente até o COMMIT.
-- ----------------------------------------------------------------------------
SET autocommit = 0;

START TRANSACTION;

UPDATE produto_estoque
   SET preco = 9999.99,
       estoque = 0
 WHERE id_produto = 1;

-- Conferindo dentro da transação (ainda não confirmada)
SELECT id_produto, nome_produto, preco, estoque
  FROM produto_estoque
 WHERE id_produto = 1;

-- Desfazendo a alteração errada
ROLLBACK;

-- Conferindo que o registro voltou ao estado original
SELECT id_produto, nome_produto, preco, estoque
  FROM produto_estoque
 WHERE id_produto = 1;

-- ----------------------------------------------------------------------------
-- 2. TRANSAÇÃO VÁLIDA COM MODIFICAÇÃO E COMMIT
-- Atualiza estoque, registra pedido e confirma tudo junto com COMMIT.
-- ----------------------------------------------------------------------------
START TRANSACTION;

UPDATE produto_estoque
   SET estoque = estoque - 2
 WHERE id_produto = 2
   AND estoque >= 2;

INSERT INTO pedido_transacao (id_pedido, id_produto, quantidade, valor_total, status_pedido)
VALUES (1001, 2, 2, 2980.00, 'confirmado');

-- Consulta dentro da transação antes do COMMIT
SELECT * FROM produto_estoque WHERE id_produto = 2;
SELECT * FROM pedido_transacao WHERE id_pedido = 1001;

-- Confirma definitivamente as alterações na base
COMMIT;

-- Conferência final após o COMMIT
SELECT * FROM produto_estoque ORDER BY id_produto;
SELECT * FROM pedido_transacao ORDER BY id_pedido;

-- Restaura autocommit padrão da sessão (opcional)
SET autocommit = 1;