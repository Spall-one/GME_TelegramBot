-- Aggiornamento manuale del 29/07/2026.
-- Il file è idempotente: può essere rieseguito senza duplicare dati.

INSERT INTO balances (user_id, username, balance) VALUES
    (68001743, 'Spall_one', 10005.2),
    (1384243346, 'aw3tr4n4', 8003.95),
    (1094510891, 'LorenzoPiodi', 7324.25),
    (5178397412, 'Palledidiamante', 6854.25),
    (1415311504, 'Tosa89', 4039.45),
    (1731769871, 'DuxMeaLux1', 2929.85),
    (337185860, 'Profeta_Nick_1', 838.6),
    (1141167031, 'iEnz95', -106.2),
    (1614910657, 'nandofri', -245.56),
    (545408682, 'Darione81', -594.25),
    (48769893, 'antiulisse', -932.75),
    (5028744971, 'Asdomare1', -943.2),
    (1685735480, 'Bighead1983', -1149.7),
    (8444135023, 'NickAngel', -1186.45),
    (425368353, 'MajesticGoldenPenis69', -1309.95),
    (2013733099, 'Titanfist', -3246.5),
    (569520278, 'Iceman198222', -3250.3),
    (170495047, 'gigixy91', -3292.45),
    (554433221, 'rustincohle03', -3613.35),
    (1667436384, 'stefanostt', -4742.25),
    (861107469, 'Henifax', -5618.1),
    (136029918, 'Padrennatura', -10515.85)
ON CONFLICT(user_id) DO UPDATE SET
    username = excluded.username,
    balance = excluded.balance;

-- Sincronizza la classifica completa con l'elenco fornito.
DELETE FROM balances
WHERE user_id NOT IN (
    68001743, 1384243346, 1094510891, 5178397412, 1415311504,
    1731769871, 337185860, 1141167031, 1614910657, 545408682,
    48769893, 5028744971, 1685735480, 8444135023, 425368353,
    2013733099, 569520278, 170495047, 554433221, 1667436384,
    861107469, 136029918
);

-- Al 29/07/2026 deve restare non assegnato solo il tesoretto della
-- settimana iniziata il 27/07/2026.
DELETE FROM weekly_pot WHERE week_start < '2026-07-27';

INSERT INTO weekly_pot (week_start, amount) VALUES ('2026-07-27', 380.0)
ON CONFLICT(week_start) DO UPDATE SET
    amount = excluded.amount;

INSERT OR REPLACE INTO bans (user_id, ban_until)
VALUES (48769893, '2027-05-25');
