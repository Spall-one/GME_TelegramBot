-- Ripristino al 30/12/2026, partendo dalla classifica Telegram del 29 sera.
-- GME 30/12: chiusura 20.91 USD vs 21.11 USD del 29 -> -0.95%.
-- 3 partecipanti: +108.45, 0, -108.45. 19 inattivi: -10 EUR a testa.
-- Il 31/12 resta da contabilizzare con /vincitore yesterday.
BEGIN IMMEDIATE;

-- Saldi assoluti dopo il 30: non sommare di nuovo i movimenti.
INSERT INTO balances (user_id, username, balance) VALUES
    (68001743, 'Spall_one', 12322.45),
    (5178397412, 'Palledidiamante', 9517.00),
    (1384243346, 'aw3tr4n4', 6773.30),
    (1094510891, 'LorenzoPiodi', 6217.70),
    (1415311504, 'Tosa89', 5617.95),
    (545408682, 'Darione81', 4947.05),
    (1731769871, 'DuxMeaLux1', 2909.60),
    (337185860, 'Profeta_Nick_1', 2685.10),
    (1685735480, 'Bighead1983', 77.30),
    (1141167031, 'iEnz95', -1176.20),
    (1614910657, 'nandofri', -1315.56),
    (48769893, 'antiulisse', -2002.75),
    (5028744971, 'Asdomare1', -2174.70),
    (8444135023, 'NickAngel', -2256.45),
    (425368353, 'MajesticGoldenPenis69', -2379.95),
    (861107469, 'Henifax', -3764.70),
    (2013733099, 'Titanfist', -4316.50),
    (569520278, 'Iceman198222', -4320.30),
    (170495047, 'gigixy91', -4362.45),
    (554433221, 'rustincohle03', -4683.35),
    (1667436384, 'stefanostt', -7410.00),
    (136029918, 'Padrennatura', -11585.85)
ON CONFLICT(user_id) DO UPDATE SET
    username = excluded.username,
    balance = excluded.balance;

-- Ripristina le liste complete dei due giorni dalle schermate Telegram.
-- La migrazione precedente contiene gia' le sei previsioni del 29.
DELETE FROM predictions WHERE date IN ('2026-12-30', '2026-12-31');
INSERT INTO predictions (user_id, username, prediction, date) VALUES
    (861107469, 'Henifax', 0.00, '2026-12-30'),
    (545408682, 'Darione81', 1.69, '2026-12-30'),
    (337185860, 'Profeta_Nick_1', 0.80, '2026-12-30'),
    (545408682, 'Darione81', 0.69, '2026-12-31'),
    (1731769871, 'DuxMeaLux1', 0.56, '2026-12-31'),
    (861107469, 'Henifax', -0.20, '2026-12-31'),
    (337185860, 'Profeta_Nick_1', -1.00, '2026-12-31')
ON CONFLICT(user_id, date) DO UPDATE SET
    username = excluded.username,
    prediction = excluded.prediction;

-- 160 EUR gia' accumulati fino al 29 + 190 EUR del 30.
-- Il bot somma tutti i tesoretti non assegnati fino al lunedi' della settimana.
-- Consolida eventuali residui precedenti senza contarli due volte.
DELETE FROM weekly_pot WHERE week_start <= '2026-12-28';
INSERT INTO weekly_pot (week_start, amount) VALUES ('2026-12-28', 350.00);

-- Risultato storico del 29 (Telegram) e del 30 (calcolato dal codice del bot).
-- Il 31 viene lasciato aperto, anche in caso di un risultato residuo incoerente
-- con il ripristino dei saldi a fine 30.
INSERT INTO winners (date, result) VALUES
    ('2026-12-29', '<b>📈 Variazione GME (2026-12-29): -1.81%</b>
<i>Tesoretto attuale: 160.0€</i>

🏆 <b>1°</b>: @Profeta_Nick_1 → -1.00% (Diff: 0.81%) | Fisso: 150.0€, Variabile: 13.45€, Totale: 163.45€
🏆 <b>2°</b>: @Bighead1983 → -0.75% (Diff: 1.06%) | Fisso: 100.0€, Variabile: 8.75€, Totale: 108.75€
🏆 <b>3°</b>: @Henifax → 0.00% (Diff: 1.81%) | Fisso: 50.0€, Variabile: 1.6€, Totale: 51.6€
💀 <b>4°</b>: @Spall_one → 0.32% (Diff: 2.13%) | Fisso: -50.0€, Variabile: -1.6€, Totale: -51.6€
💀 <b>5°</b>: @Tosa89 → 1.00% (Diff: 2.81%) | Fisso: -100.0€, Variabile: -8.75€, Totale: -108.75€
💀 <b>6°</b>: @Darione81 → 1.69% (Diff: 3.50%) | Fisso: -150.0€, Variabile: -13.45€, Totale: -163.45€

<b>😴 Non hanno scommesso e perdono 10€:</b>
• @antiulisse
• @Padrennatura
• @gigixy91
• @MajesticGoldenPenis69
• @rustincohle03
• @Iceman198222
• @LorenzoPiodi
• @iEnz95
• @aw3tr4n4
• @nandofri
• @stefanostt
• @DuxMeaLux1
• @Titanfist
• @Asdomare1
• @Palledidiamante
• @NickAngel
'),
    ('2026-12-30', '<b>📈 Variazione GME (2026-12-30): -0.95%</b>
<i>Tesoretto attuale: 350.0€</i>

🏆 <b>1°</b>: @Henifax → 0.00% (Diff: 0.95%) | Fisso: 100.0€, Variabile: 8.45€, Totale: 108.45€
🏆 <b>2°</b>: @Profeta_Nick_1 → 0.80% (Diff: 1.75%) | Fisso: 0.0€, Variabile: 0.0€, Totale: 0.0€
🏆 <b>3°</b>: @Darione81 → 1.69% (Diff: 2.64%) | Fisso: -100.0€, Variabile: -8.45€, Totale: -108.45€

<b>😴 Non hanno scommesso e perdono 10€:</b>
• @antiulisse
• @Spall_one
• @Padrennatura
• @gigixy91
• @MajesticGoldenPenis69
• @rustincohle03
• @Iceman198222
• @LorenzoPiodi
• @iEnz95
• @aw3tr4n4
• @Tosa89
• @nandofri
• @stefanostt
• @Bighead1983
• @DuxMeaLux1
• @Titanfist
• @Asdomare1
• @Palledidiamante
• @NickAngel
')
ON CONFLICT(date) DO UPDATE SET result = excluded.result;
DELETE FROM winners WHERE date = '2026-12-31';

COMMIT;
