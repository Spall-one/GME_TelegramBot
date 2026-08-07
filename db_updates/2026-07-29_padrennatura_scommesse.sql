-- Integrazione aggiornamento manuale del 29/07/2026.
-- Il file è idempotente: può essere rieseguito senza duplicare le scommesse.

INSERT INTO predictions (user_id, username, prediction, date) VALUES
    (68001743, 'Spall_one', -0.28, '2026-07-29'),
    (861107469, 'Henifax', 0.0, '2026-07-29'),
    (1415311504, 'Tosa89', 1.0, '2026-07-29')
ON CONFLICT(user_id, date) DO UPDATE SET
    username = excluded.username,
    prediction = excluded.prediction;

INSERT INTO balances (user_id, username, balance) VALUES
    (136029918, 'Padrennatura', -10515.85)
ON CONFLICT(user_id) DO UPDATE SET
    username = excluded.username,
    balance = excluded.balance;
