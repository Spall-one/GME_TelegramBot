-- Aggiornamento manuale del 23/08/2026.
-- Lo script viene eseguito una sola volta dal runner degli aggiornamenti DB.

INSERT INTO balances (user_id, username, balance) VALUES
    (68001743, 'Spall_one', 11878.45),
    (5178397412, 'Palledidiamante', 8244.55),
    (1384243346, 'aw3tr4n4', 7813.95),
    (1094510891, 'LorenzoPiodi', 7102.7),
    (1415311504, 'Tosa89', 4532.9),
    (1731769871, 'DuxMeaLux1', 2598.55),
    (337185860, 'Profeta_Nick_1', 459.05),
    (545408682, 'Darione81', 240.6),
    (1141167031, 'iEnz95', -296.2),
    (1614910657, 'nandofri', -435.56),
    (48769893, 'antiulisse', -1122.75),
    (5028744971, 'Asdomare1', -1133.2),
    (1685735480, 'Bighead1983', -1339.7),
    (8444135023, 'NickAngel', -1376.45),
    (425368353, 'MajesticGoldenPenis69', -1499.95),
    (2013733099, 'Titanfist', -3436.5),
    (569520278, 'Iceman198222', -3440.3),
    (170495047, 'gigixy91', -3482.45),
    (554433221, 'rustincohle03', -3803.35),
    (1667436384, 'stefanostt', -4932.25),
    (861107469, 'Henifax', -6257.55),
    (136029918, 'Padrennatura', -10705.85)
ON CONFLICT(user_id) DO UPDATE SET
    username = excluded.username,
    balance = excluded.balance;

-- Mantiene la classifica sincronizzata esattamente con i 22 utenti forniti.
DELETE FROM balances
WHERE user_id NOT IN (
    68001743, 5178397412, 1384243346, 1094510891, 1415311504,
    1731769871, 337185860, 545408682, 1141167031, 1614910657,
    48769893, 5028744971, 1685735480, 8444135023, 425368353,
    2013733099, 569520278, 170495047, 554433221, 1667436384,
    861107469, 136029918
);

-- 240 giorni dal 23/08/2026: ban valido fino al 20/04/2027 incluso.
INSERT INTO bans (user_id, ban_until) VALUES (48769893, '2027-04-20')
ON CONFLICT(user_id) DO UPDATE SET ban_until = excluded.ban_until;
