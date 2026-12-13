-- Ripristino al termine del 2026-12-11. Saldi assoluti, non incrementali.
-- Chiusure storiche: 25.20, 25.70, 25.41, 25.33, 25.23, 20.80 USD.
-- 7-8 dicembre: risultati Telegram; 9-11 dicembre: ricostruzione dai log e prezzi storici.
BEGIN IMMEDIATE;
INSERT INTO balances (user_id, username, balance) VALUES
(68001743, 'Spall_one', 12467.65),
(5178397412, 'Palledidiamante', 9719.05),
(1384243346, 'aw3tr4n4', 6883.30),
(1094510891, 'LorenzoPiodi', 6327.70),
(1415311504, 'Tosa89', 5657.20),
(1731769871, 'DuxMeaLux1', 3019.60),
(545408682, 'Darione81', 3931.75),
(337185860, 'Profeta_Nick_1', 3000.95),
(1685735480, 'Bighead1983', -23.30),
(1141167031, 'iEnz95', -1066.20),
(1614910657, 'nandofri', -1205.56),
(48769893, 'antiulisse', -1892.75),
(5028744971, 'Asdomare1', -2064.70),
(8444135023, 'NickAngel', -2146.45),
(425368353, 'MajesticGoldenPenis69', -2269.95),
(861107469, 'Henifax', -3921.15),
(2013733099, 'Titanfist', -4206.50),
(569520278, 'Iceman198222', -4210.30),
(170495047, 'gigixy91', -4252.45),
(554433221, 'rustincohle03', -4573.35),
(1667436384, 'stefanostt', -7300.00),
(136029918, 'Padrennatura', -11475.85)
ON CONFLICT(user_id) DO UPDATE SET username=excluded.username, balance=excluded.balance;

INSERT INTO predictions (user_id, username, prediction, date) VALUES
(68001743, 'Spall_one', 0.32, '2026-12-07'),
(861107469, 'Henifax', 0.00, '2026-12-07'),
(68001743, 'Spall_one', 0.32, '2026-12-08'),
(1415311504, 'Tosa89', 1.00, '2026-12-08'),
(861107469, 'Henifax', 4.71, '2026-12-08'),
(1667436384, 'stefanostt', 11.00, '2026-12-08'),
(337185860, 'Profeta_Nick_1', -0.80, '2026-12-09'),
(1667436384, 'stefanostt', 0.99, '2026-12-09'),
(861107469, 'Henifax', -2.47, '2026-12-09'),
(545408682, 'Darione81', -5.00, '2026-12-09'),
(1667436384, 'stefanostt', 4.00, '2026-12-10'),
(545408682, 'Darione81', -14.00, '2026-12-11'),
(337185860, 'Profeta_Nick_1', -13.00, '2026-12-11'),
(861107469, 'Henifax', -11.70, '2026-12-11'),
(1415311504, 'Tosa89', -6.00, '2026-12-11'),
(68001743, 'Spall_one', -3.50, '2026-12-11')
ON CONFLICT(user_id,date) DO UPDATE SET username=excluded.username, prediction=excluded.prediction;

INSERT INTO winners (date,result) VALUES
('2026-12-07', '<b>📈 Variazione GME (2026-12-07): 1.98%</b>
<i>Tesoretto attuale: 200.00€</i>

🏆 <b>1°</b>: @Spall_one → 0.32% (Diff: 1.66%) | Fisso: 50.00€, Variabile: 1.60€, Totale: 51.60€
🏆 <b>2°</b>: @Henifax → 0.00% (Diff: 1.98%) | Fisso: -50.00€, Variabile: -1.60€, Totale: -51.60€

<b>😴 Non hanno scommesso e perdono 10€:</b>
• @Palledidiamante
• @aw3tr4n4
• @LorenzoPiodi
• @Tosa89
• @DuxMeaLux1
• @Darione81
• @Profeta_Nick_1
• @Bighead1983
• @iEnz95
• @nandofri
• @antiulisse
• @Asdomare1
• @NickAngel
• @MajesticGoldenPenis69
• @Titanfist
• @Iceman198222
• @gigixy91
• @rustincohle03
• @stefanostt
• @Padrennatura
'),
('2026-12-08', '<b>📈 Variazione GME (2026-12-08): -1.13%</b>
<i>Tesoretto attuale: 380.00€</i>

🏆 <b>1°</b>: @Spall_one → 0.32% (Diff: 1.45%) | Fisso: 150.00€, Variabile: 53.40€, Totale: 203.40€
🏆 <b>2°</b>: @Tosa89 → 1.00% (Diff: 2.13%) | Fisso: 50.00€, Variabile: 18.55€, Totale: 68.55€
🏆 <b>3°</b>: @Henifax → 4.71% (Diff: 5.84%) | Fisso: -50.00€, Variabile: -18.55€, Totale: -68.55€
💀 <b>4°</b>: @stefanostt → 11.00% (Diff: 12.13%) | Fisso: -150.00€, Variabile: -53.40€, Totale: -203.40€

<b>😴 Non hanno scommesso e perdono 10€:</b>
• @Palledidiamante
• @aw3tr4n4
• @LorenzoPiodi
• @DuxMeaLux1
• @Darione81
• @Profeta_Nick_1
• @Bighead1983
• @iEnz95
• @nandofri
• @antiulisse
• @Asdomare1
• @NickAngel
• @MajesticGoldenPenis69
• @Titanfist
• @Iceman198222
• @gigixy91
• @rustincohle03
• @Padrennatura
'),
('2026-12-09', '<b>📈 Variazione GME (2026-12-09): -0.31%</b>
<i>Tesoretto attuale: 560.00€</i>

🏆 <b>1°</b>: @Profeta_Nick_1 → -0.80% (Diff: 0.49%) | Fisso: 150.00€, Variabile: 21.00€, Totale: 171.00€
🏆 <b>2°</b>: @stefanostt → 0.99% (Diff: 1.30%) | Fisso: 50.00€, Variabile: 4.30€, Totale: 54.30€
🏆 <b>3°</b>: @Henifax → -2.47% (Diff: 2.16%) | Fisso: -50.00€, Variabile: -4.30€, Totale: -54.30€
💀 <b>4°</b>: @Darione81 → -5.00% (Diff: 4.69%) | Fisso: -150.00€, Variabile: -21.00€, Totale: -171.00€

<b>😴 Non hanno scommesso e perdono 10€:</b>
• @Spall_one
• @Palledidiamante
• @aw3tr4n4
• @LorenzoPiodi
• @Tosa89
• @DuxMeaLux1
• @Bighead1983
• @iEnz95
• @nandofri
• @antiulisse
• @Asdomare1
• @NickAngel
• @MajesticGoldenPenis69
• @Titanfist
• @Iceman198222
• @gigixy91
• @rustincohle03
• @Padrennatura
'),
('2026-12-10', '<b>📈 Variazione GME (2026-12-10): -0.39%</b>
<i>Tesoretto attuale: 770.00€</i>

🏆 <b>1°</b>: @stefanostt → 4.00% (Diff: 4.39%) | Fisso: 0.00€, Variabile: 0.00€, Totale: 0.00€

<b>😴 Non hanno scommesso e perdono 10€:</b>
• @Spall_one
• @Palledidiamante
• @aw3tr4n4
• @LorenzoPiodi
• @Tosa89
• @DuxMeaLux1
• @Darione81
• @Profeta_Nick_1
• @Bighead1983
• @iEnz95
• @nandofri
• @antiulisse
• @Asdomare1
• @NickAngel
• @MajesticGoldenPenis69
• @Henifax
• @Titanfist
• @Iceman198222
• @gigixy91
• @rustincohle03
• @Padrennatura
'),
('2026-12-11', '<b>📈 Variazione GME (2026-12-11): -17.56%</b>
<i>Tesoretto attuale: 940.00€</i>

🏆 <b>1°</b>: @Darione81 → -14.00% (Diff: 3.56%) | Fisso: 150.00€, Variabile: 52.50€, Totale: 202.50€
🏆 <b>2°</b>: @Profeta_Nick_1 → -13.00% (Diff: 4.56%) | Fisso: 100.00€, Variabile: 35.00€, Totale: 135.00€
🏆 <b>3°</b>: @Henifax → -11.70% (Diff: 5.86%) | Fisso: 0.00€, Variabile: 0.00€, Totale: 0.00€
💀 <b>4°</b>: @Tosa89 → -6.00% (Diff: 11.56%) | Fisso: -100.00€, Variabile: -35.00€, Totale: -135.00€
💀 <b>5°</b>: @Spall_one → -3.50% (Diff: 14.06%) | Fisso: -150.00€, Variabile: -52.50€, Totale: -202.50€

<b>😴 Non hanno scommesso e perdono 10€:</b>
• @Palledidiamante
• @aw3tr4n4
• @LorenzoPiodi
• @DuxMeaLux1
• @Bighead1983
• @iEnz95
• @nandofri
• @antiulisse
• @Asdomare1
• @NickAngel
• @MajesticGoldenPenis69
• @Titanfist
• @Iceman198222
• @gigixy91
• @rustincohle03
• @stefanostt
• @Padrennatura

💰 Tesoretto settimanale: @Darione81 riceve anche <b>940.00€</b> extra!
🤑 Guadagno complessivo del giorno: <b>1142.50€</b>
')
ON CONFLICT(date) DO NOTHING;

-- Tesoretto di 940 EUR gia assegnato a Darione81 il venerdi 11.
DELETE FROM weekly_pot WHERE week_start <= '2026-12-07';
COMMIT;
