-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: ecommerce
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `ecommerce`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `ecommerce` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `ecommerce`;

--
-- Table structure for table `log_auditoria_evento`
--

DROP TABLE IF EXISTS `log_auditoria_evento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_auditoria_evento` (
  `id_log` int NOT NULL AUTO_INCREMENT,
  `data_execucao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `total_produtos` int NOT NULL,
  `estoque_total` int NOT NULL,
  `produtos_baixo_estoque` int NOT NULL,
  `observacao` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_log`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `log_auditoria_evento`
--

LOCK TABLES `log_auditoria_evento` WRITE;
/*!40000 ALTER TABLE `log_auditoria_evento` DISABLE KEYS */;
INSERT INTO `log_auditoria_evento` VALUES (1,'2026-11-30 11:14:29',3,50,0,'Carga inicial de auditoria de estoque');
/*!40000 ALTER TABLE `log_auditoria_evento` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedido_transacao`
--

DROP TABLE IF EXISTS `pedido_transacao`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pedido_transacao` (
  `id_pedido` int NOT NULL AUTO_INCREMENT,
  `id_produto` int NOT NULL,
  `quantidade` int NOT NULL,
  `valor_total` decimal(10,2) NOT NULL,
  `status_pedido` enum('pendente','confirmado','cancelado') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendente',
  `criado_em` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_pedido`),
  KEY `fk_pedido_transacao_produto` (`id_produto`),
  CONSTRAINT `fk_pedido_transacao_produto` FOREIGN KEY (`id_produto`) REFERENCES `produto_estoque` (`id_produto`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2004 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedido_transacao`
--

LOCK TABLES `pedido_transacao` WRITE;
/*!40000 ALTER TABLE `pedido_transacao` DISABLE KEYS */;
INSERT INTO `pedido_transacao` VALUES (1001,2,2,2980.00,'confirmado','2026-11-30 11:04:52'),(2001,3,2,640.00,'confirmado','2026-11-30 11:05:54'),(2003,1,1,4590.00,'confirmado','2026-11-30 11:05:54');
/*!40000 ALTER TABLE `pedido_transacao` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `produto_estoque`
--

DROP TABLE IF EXISTS `produto_estoque`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `produto_estoque` (
  `id_produto` int NOT NULL,
  `nome_produto` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `preco` decimal(10,2) NOT NULL,
  `estoque` int NOT NULL,
  PRIMARY KEY (`id_produto`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `produto_estoque`
--

LOCK TABLES `produto_estoque` WRITE;
/*!40000 ALTER TABLE `produto_estoque` DISABLE KEYS */;
INSERT INTO `produto_estoque` VALUES (1,'Notebook Gamer 16GB',4590.00,9),(2,'Monitor Ultrawide 29',1490.00,13),(3,'Teclado Mecanico Wireless',320.00,28);
/*!40000 ALTER TABLE `produto_estoque` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'ecommerce'
--
/*!50106 SET @save_time_zone= @@TIME_ZONE */ ;
/*!50106 DROP EVENT IF EXISTS `evt_auditoria_diaria_estoque` */;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = cp850 */ ;;
/*!50003 SET character_set_results = cp850 */ ;;
/*!50003 SET collation_connection  = cp850_general_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = 'SYSTEM' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=`root`@`localhost`*/ /*!50106 EVENT `evt_auditoria_diaria_estoque` ON SCHEDULE EVERY 1 DAY STARTS '2026-12-01 02:00:00' ON COMPLETION PRESERVE ENABLE DO BEGIN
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
END */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
DELIMITER ;
/*!50106 SET TIME_ZONE= @save_time_zone */ ;

--
-- Dumping routines for database 'ecommerce'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_processa_lote_com_savepoint` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_processa_lote_com_savepoint`(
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

        
        SAVEPOINT sp_antes_pedido_extra;

        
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_processa_pedido_com_rollback_total` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_processa_pedido_com_rollback_total`(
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

    
    SELECT preco, estoque
      INTO v_preco, v_estoque_atual
      FROM produto_estoque
     WHERE id_produto = p_id_produto
       FOR UPDATE;

    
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-30 11:14:50
