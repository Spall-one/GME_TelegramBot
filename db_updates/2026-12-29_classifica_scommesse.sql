-- Classifica del 28 dicembre 2026 e scommesse del 29 dicembre.
-- Correzione Bighead1983: -75% -> -0.75%.
-- Nessuna modifica a tesoretto, winners o altre giornate.
BEGIN IMMEDIATE;
INSERT INTO balances (user_id, username, balance) VALUES
    (68001743, 'Spall_one', 12384.05),
    (5178397412, 'Palledidiamante', 9537.00),
    (1384243346, 'aw3tr4n4', 6793.30),
    (1094510891, 'LorenzoPiodi', 6237.70),
    (1415311504, 'Tosa89', 5736.70),
    (545408682, 'Darione81', 5218.95),
    (1731769871, 'DuxMeaLux1', 2929.60),
    (337185860, 'Profeta_Nick_1', 2521.65),
    (1685735480, 'Bighead1983', -21.45),
    (1141167031, 'iEnz95', -1156.20),
    (1614910657, 'nandofri', -1295.56),
    (48769893, 'antiulisse', -1982.75),
    (5028744971, 'Asdomare1', -2154.70),
    (8444135023, 'NickAngel', -2236.45),
    (425368353, 'MajesticGoldenPenis69', -2359.95),
    (861107469, 'Henifax', -3924.75),
    (2013733099, 'Titanfist', -4296.50),
    (569520278, 'Iceman198222', -4300.30),
    (170495047, 'gigixy91', -4342.45),
    (554433221, 'rustincohle03', -4663.35),
    (1667436384, 'stefanostt', -7390.00),
    (136029918, 'Padrennatura', -11565.85)
ON CONFLICT(user_id) DO UPDATE SET username = excluded.username, balance = excluded.balance;

INSERT INTO predictions (user_id, username, prediction, date) VALUES
    (861107469, 'Henifax', 0.00, '2026-12-29'),
    (545408682, 'Darione81', 1.69, '2026-12-29'),
    (1685735480, 'Bighead1983', -0.75, '2026-12-29'),
    (1415311504, 'Tosa89', 1.00, '2026-12-29'),
    (68001743, 'Spall_one', 0.32, '2026-12-29'),
    (337185860, 'Profeta_Nick_1', -1.00, '2026-12-29')
ON CONFLICT(user_id, date) DO UPDATE SET username = excluded.username, prediction = excluded.prediction;
COMMIT;
