-- Aggiornamento manuale del 31/07/2026.
-- Il file è idempotente: può essere rieseguito senza duplicare dati.

INSERT INTO balances (user_id, username, balance) VALUES
    (68001743, 'Spall_one', 10217.4),
    (1384243346, 'aw3tr4n4', 7983.95),
    (1094510891, 'LorenzoPiodi', 7304.25),
    (5178397412, 'Palledidiamante', 6834.25),
    (1415311504, 'Tosa89', 3933.05),
    (1731769871, 'DuxMeaLux1', 2909.85),
    (337185860, 'Profeta_Nick_1', 818.6),
    (1141167031, 'iEnz95', -126.2),
    (1614910657, 'nandofri', -265.56),
    (545408682, 'Darione81', -614.25),
    (48769893, 'antiulisse', -952.75),
    (5028744971, 'Asdomare1', -963.2),
    (1685735480, 'Bighead1983', -1169.7),
    (8444135023, 'NickAngel', -1206.45),
    (425368353, 'MajesticGoldenPenis69', -1329.95),
    (2013733099, 'Titanfist', -3266.5),
    (569520278, 'Iceman198222', -3270.3),
    (170495047, 'gigixy91', -3312.45),
    (554433221, 'rustincohle03', -3633.35),
    (1667436384, 'stefanostt', -4762.25),
    (861107469, 'Henifax', -5723.9),
    (136029918, 'Padrennatura', -10535.85)
ON CONFLICT(user_id) DO UPDATE SET
    username = excluded.username,
    balance = excluded.balance;

DELETE FROM balances
WHERE user_id NOT IN (
    68001743, 1384243346, 1094510891, 5178397412, 1415311504,
    1731769871, 337185860, 1141167031, 1614910657, 545408682,
    48769893, 5028744971, 1685735480, 8444135023, 425368353,
    2013733099, 569520278, 170495047, 554433221, 1667436384,
    861107469, 136029918
);

DELETE FROM weekly_pot WHERE week_start < '2026-07-27';

INSERT INTO weekly_pot (week_start, amount) VALUES ('2026-07-27', 740.0)
ON CONFLICT(week_start) DO UPDATE SET
    amount = excluded.amount;
