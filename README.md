# Criando Transações, Executando Backup e Recovery de Banco de Dados

## Arquitetura e Modelagem do Schema (`ecommerce`)

O projeto opera sobre o banco relacional `ecommerce` (`utf8mb4` / `InnoDB`), estruturado para suportar operações transacionais com suporte nativo a bloqueio em nível de linha (*row-level locking*) e controle de concorrência multiversão (**MVCC**):

* **`produto_estoque`**: Catálogo de itens com controle de saldo disponível (`estoque`), preço unitário e restrições de integridade para impedir saldo negativo.
* **`pedido_transacao`**: Registro transacional de vendas vinculadas aos produtos, armazenando status de processamento e carimbo temporal (`TIMESTAMP`).
* **`log_auditoria_evento`**: Tabela de telemetria e auditoria alimentada de forma assíncrona pelo agendador interno do MySQL para monitoramento de inventário e detecção de itens em nível crítico (`estoque <= 5`).

---

## Componentes Implementados

### 1. Controle Transacional Explícito (`transacoes_sql.sql`)
* Desativação do comportamento padrão de efetivação automática (`SET autocommit = 0`) para delimitação explícita de fronteiras transacionais (`START TRANSACTION`).
* Validação prática das propriedades **ACID** (*Atomicidade, Consistência, Isolamento e Durabilidade*) através de cenários controlados de `COMMIT` (persistência definitiva) e `ROLLBACK` (descarte integral de alterações pendentes).
* Uso de pontos de salvamento intermediários (`SAVEPOINT` e `ROLLBACK TO SAVEPOINT`) para reversão parcial sem invalidar a transação externa.

### 2. Encapsulamento e Tratamento de Exceções (`procedure_transacao.sql`)
Implementação de duas *Stored Procedures* com gerenciamento de erro em tempo de execução:

* **`sp_processa_pedido_com_rollback_total`**:
  * Declara manipulador de exceção SQL (`DECLARE EXIT HANDLER FOR SQLEXCEPTION`) que intercepta falhas de integridade, estouro de tipo ou violação de chave e executa `ROLLBACK` integral automaticamente.
  * Valida pré-condições de negócio (existência do produto e disponibilidade de saldo em estoque) antes de efetivar a baixa de inventário e a gravação do pedido via `COMMIT`.
* **`sp_processa_lote_com_savepoint`**:
  * Processa múltiplas operações sequenciais dentro de um único bloco transacional utilizando `SAVEPOINT` antes de cada item do lote.
  * Garante isolamento de falha por item: caso uma operação falhe, apenas o trecho posterior ao respectivo `SAVEPOINT` é revertido (`ROLLBACK TO SAVEPOINT`), preservando os itens válidos anteriores até o `COMMIT` final.

### 3. Automação e Auditoria Agendada (`eventos_ecommerce.sql`)
* Ativação do daemon interno do servidor (`SET GLOBAL event_scheduler = ON`).
* Criação do evento recorrente **`evt_auditoria_diaria_estoque`** (`ON SCHEDULE EVERY 1 DAY`, com diretiva `ON COMPLETION PRESERVE`), responsável por consolidar métricas agregadas (`COUNT`, `SUM` de inventário total e contagem de SKUs em nível crítico) e persistir o histórico na tabela `log_auditoria_evento`.

---

## Estratégia de Backup e Disaster Recovery (`backup_ecommerce_completo.sql`)

O backup lógico completo foi gerado via utilitário nativo `mysqldump`, garantindo a exportação integral tanto da estrutura (`DDL`) e dos dados (`DML`) quanto dos objetos programáveis do *Data Dictionary* do MySQL 8.0:

```bash
# Exportação completa com DDL, DML, Stored Procedures, Events e Triggers
mysqldump -u root -p \
  --routines \
  --events \
  --triggers \
  --databases ecommerce > backup_ecommerce_completo.sql
Validação de Recovery (Teste Destrutivo)
A integridade do artefato de backup foi validada através de simulação de perda total do ambiente (DROP DATABASE) seguida de restauração integral e verificação dos metadados do catálogo:

Bash
# 1. Simulação de falha catastrófica
mysql -u root -p -e "DROP DATABASE IF EXISTS ecommerce;"

# 2. Restauração completa a partir do dump lógico
mysql -u root -p < backup_ecommerce_completo.sql

# 3. Auditoria pós-recovery (tabelas, rotinas armazenadas e eventos ativos)
mysql -u root -p -e "USE ecommerce; SHOW TABLES; SHOW PROCEDURE STATUS WHERE Db = 'ecommerce'; SHOW EVENTS;"
Estrutura do Repositório
Arquivo	Descrição Técnica
transacoes_sql.sql	DDL do schema ecommerce, carga inicial e validação de COMMIT, ROLLBACK e SAVEPOINT.
procedure_transacao.sql	Definição e testes das procedures transacionais com EXIT HANDLER e SAVEPOINT.
eventos_ecommerce.sql	Configuração do event_scheduler, tabela de log e evento recorrente evt_auditoria_diaria_estoque.
backup_ecommerce_completo.sql	Dump lógico completo contendo tabelas, dados, routines, events e triggers.
README.md	Documentação técnica da arquitetura, fluxos transacionais e protocolo de backup/recovery.
```

---

## 🤝 Conecte-se Comigo

<p align="center">
  <img src="https://github.com/HigorCamposGit.png" width="100px" style="border-radius: 50%;" alt="Foto de Higor de Campos" /><br />
  <b>Projeto atualizado por:</b> <a href="https://github.com/HigorCamposGit">Higor de Campos</a>
</p>

---

