-- =============================================================================
-- Kempaga - Limpeza total de dados (mantém apenas Admins e dados essenciais)
-- =============================================================================
--
-- O QUE ESTE SCRIPT FAZ:
--   1. Apaga TODAS as transações, transferências, carteiras (e_money), saques,
--      pedidos de pagamento, disputas, tokens de sessão, logs, OTPs e outros
--      dados operacionais ligados a usuários.
--   2. Apaga TODOS os usuários exceto os administradores (users.type = 0).
--
-- O QUE PERMANECE INTOCADO (dados essenciais para o sistema funcionar):
--   - business_settings, addon_settings, currencies, transaction_limits(*)
--   - banners, blogs, blog_categories, faqs, faq_categories, help_topics
--   - dispute_reasons, purposes, withdrawal_methods, social_media,
--     linked_websites, bonuses, notifications, soft_credentials
--   - migrations, oauth_clients, oauth_personal_access_clients
--   - usuários com users.type = 0 (Admin)
--
--   (*) transaction_limits é apagada por completo, pois guarda contadores de
--       uso por usuário (não é configuração do sistema).
--
-- IMPORTANTE:
--   - Isto é DESTRUTIVO e IRREVERSÍVEL. Faça backup completo do banco antes
--     de executar (ex: mysqldump kempagadb > backup_antes_limpeza.sql).
--   - Após a limpeza, os administradores precisarão logar novamente, pois os
--     tokens de acesso (oauth_access_tokens / personal_access_tokens) são
--     apagados junto com o resto.
--   - Execute com: mysql -u SEU_USUARIO -p kempagadb < database/cleanup_reset_data.sql
--
-- =============================================================================

-- Nota: usamos DELETE FROM (não TRUNCATE) para que tudo rode dentro da
-- transação e possa ser revertido com ROLLBACK em caso de erro no meio do
-- processo. TRUNCATE em MySQL faz commit implícito e quebraria isso.

SET FOREIGN_KEY_CHECKS = 0;
START TRANSACTION;

-- Transações e movimentações financeiras
DELETE FROM `transactions`;
DELETE FROM `transfers`;
DELETE FROM `request_money`;
DELETE FROM `payment_records`;
DELETE FROM `payment_requests`;
DELETE FROM `withdraw_requests`;
DELETE FROM `disputes`;
DELETE FROM `funds`;
DELETE FROM `e_money`;
DELETE FROM `transaction_limits`;

-- Perfis de lojista (contas ligadas a usuários não-admin)
DELETE FROM `merchants`;

-- Dados pessoais/operacionais de usuários
DELETE FROM `favourite_numbers`;
DELETE FROM `user_log_histories`;
DELETE FROM `phone_verifications`;
DELETE FROM `password_resets`;

-- Sessões e tokens de autenticação (todos os usuários, incluindo admins,
-- precisarão logar novamente após a limpeza)
DELETE FROM `oauth_access_tokens`;
DELETE FROM `oauth_auth_codes`;
DELETE FROM `oauth_refresh_tokens`;
DELETE FROM `personal_access_tokens`;

-- Dados enviados por visitantes/usuários (formulário de contato, newsletter)
DELETE FROM `contact_messages`;
DELETE FROM `news_letters`;

-- Usuários: mantém apenas Admins (users.type = 0)
DELETE FROM `users` WHERE `type` <> 0;

COMMIT;
SET FOREIGN_KEY_CHECKS = 1;

-- Opcional: reseta os contadores de auto-incremento das tabelas zeradas.
-- Rode isto separadamente, depois de confirmar que a limpeza acima deu certo
-- (ALTER TABLE faz commit implícito, por isso fica fora da transação):
--
-- ALTER TABLE `transactions` AUTO_INCREMENT = 1;
-- ALTER TABLE `transfers` AUTO_INCREMENT = 1;
-- ALTER TABLE `request_money` AUTO_INCREMENT = 1;
-- ALTER TABLE `withdraw_requests` AUTO_INCREMENT = 1;
-- ALTER TABLE `disputes` AUTO_INCREMENT = 1;
-- ALTER TABLE `funds` AUTO_INCREMENT = 1;
-- ALTER TABLE `e_money` AUTO_INCREMENT = 1;
-- ALTER TABLE `transaction_limits` AUTO_INCREMENT = 1;
-- ALTER TABLE `merchants` AUTO_INCREMENT = 1;
-- ALTER TABLE `favourite_numbers` AUTO_INCREMENT = 1;
-- ALTER TABLE `user_log_histories` AUTO_INCREMENT = 1;
-- ALTER TABLE `phone_verifications` AUTO_INCREMENT = 1;
-- ALTER TABLE `contact_messages` AUTO_INCREMENT = 1;
-- ALTER TABLE `news_letters` AUTO_INCREMENT = 1;

-- Conferência rápida pós-limpeza:
-- SELECT id, f_name, l_name, email, type FROM users;
