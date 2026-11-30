# Criando Transações, Executando Backup e Recovery de Banco de Dados

Projeto pratico do desafio da DIO para a **Formação SQL Database Specialist** sobre controle transacional, procedures, eventos agendados e backup/recovery logico no MySQL 8.0.

## Estrutura do Projeto

- transacoes_sql.sql: schema ecommerce, tabelas produto_estoque e pedido_transacao, carga inicial e testes de COMMIT, ROLLBACK e SAVEPOINT.
- procedure_transacao.sql: stored procedures sp_processa_pedido_com_rollback_total e sp_processa_lote_com_savepoint.
- eventos_ecommerce.sql: habilitacao do event_scheduler, tabela log_auditoria_evento e evento evt_auditoria_diaria_estoque.
- backup_ecommerce_completo.sql: dump gerado com mysqldump --routines --events --triggers --databases ecommerce.

## Backup e Recovery

Geracao do backup:
mysqldump -u root -p --routines --events --triggers --databases ecommerce > backup_ecommerce_completo.sql

Simulacao de perda e restauracao:
mysql -u root -p -e "DROP DATABASE IF EXISTS ecommerce;"
mysql -u root -p < backup_ecommerce_completo.sql

---

## 🤝 Conecte-se Comigo

<p align="center">
  <img src="https://github.com/HigorCamposGit.png" width="100px" style="border-radius: 50%;" alt="Foto de Higor de Campos" /><br />
  <b>Projeto atualizado por:</b> <a href="https://github.com/HigorCamposGit">Higor de Campos</a>
</p>

---

