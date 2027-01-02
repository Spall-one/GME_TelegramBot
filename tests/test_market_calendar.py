"""Offline regression tests: python -m unittest discover -s tests -v.

The bot initializes SQLite and external clients at import time. Load its real
handler functions via AST instead, using an in-memory DB and offline fakes.
No Render deployment, Telegram messages or Finnhub calls occur in these tests.
"""
import __future__
import ast
import asyncio
import logging
import sqlite3
import unittest
from datetime import date, datetime, time, timedelta, timezone
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock
from zoneinfo import ZoneInfo

from market_calendar import (
    ITALY_TZ, CHIUSURE_MERCATO, EARLY_CLOSES, is_calendar_supported,
    is_trading_day, previous_trading_day, resolve_target_day, bet_cutoff,
    result_available_at, week_start, weekly_payout_day,
)


class CalendarTests(unittest.TestCase):
    def test_all_2027_trading_days(self):
        holidays = {
            "2027-01-01", "2027-01-18", "2027-02-15", "2027-03-26",
            "2027-05-31", "2027-06-18", "2027-07-05", "2027-09-06",
            "2027-11-25", "2027-12-24",
        }
        self.assertEqual({d for d in CHIUSURE_MERCATO if d.startswith("2027")}, holidays)
        self.assertEqual({d for d in EARLY_CLOSES if d.startswith("2027")}, {"2027-11-26"})
        start = date(2027, 1, 1)
        total = 0
        for offset in range(365):
            day = start + timedelta(days=offset)
            expected = day.weekday() < 5 and day.isoformat() not in holidays
            self.assertEqual(is_trading_day(day), expected, str(day))
            if expected:
                total += 1
        self.assertEqual(total, 251)

    def test_year_boundary_and_observed_holidays(self):
        self.assertEqual(previous_trading_day(date(2027, 1, 2)), date(2026, 12, 31))
        self.assertEqual(previous_trading_day(date(2027, 1, 4)), date(2026, 12, 31))
        self.assertEqual(previous_trading_day(date(2027, 3, 29)), date(2027, 3, 25))
        self.assertTrue(is_trading_day(date(2027, 12, 31)))
        self.assertTrue(is_trading_day(date(2027, 7, 2)))
        self.assertFalse(is_trading_day(date(2027, 12, 24)))
        self.assertEqual(previous_trading_day(date(2028, 1, 3)), date(2027, 12, 31))
        self.assertFalse(is_calendar_supported(date(2030, 1, 2)))
        self.assertFalse(is_trading_day(date(2030, 1, 2)))

    def test_times_and_early_close(self):
        for day, opening, result in [
            ("2027-01-04", "15:30", "22:10"),
            ("2027-03-15", "14:30", "21:10"),
            ("2027-03-29", "15:30", "22:10"),
            ("2027-11-01", "14:30", "21:10"),
            ("2027-11-08", "15:30", "22:10"),
            ("2027-11-26", "15:30", "19:10"),
            ("2026-12-24", "15:30", "19:10"),
            ("2028-07-03", "15:30", "19:10"),
        ]:
            target = date.fromisoformat(day)
            with self.subTest(day=day):
                self.assertEqual(bet_cutoff(target).strftime("%H:%M"), opening)
                self.assertEqual(result_available_at(target).strftime("%H:%M"), result)

    def test_date_selection(self):
        today = date(2027, 1, 2)
        self.assertEqual(resolve_target_day([], today), today)
        self.assertEqual(resolve_target_day(["YESTERDAY"], today), date(2026, 12, 31))
        self.assertEqual(resolve_target_day(["2026-12-30"], today), date(2026, 12, 30))
        for args in (["x"], ["2027-01-03"], ["20270101"], ["2027-02-30"], ["yesterday", "x"]):
            with self.subTest(args=args), self.assertRaises(ValueError):
                resolve_target_day(args, today)

    def test_week_and_payout(self):
        self.assertEqual(week_start(date(2027, 1, 1)), "2026-12-28")
        self.assertEqual(week_start(date(2027, 1, 4)), "2027-01-04")
        for day in ("2026-12-31", "2027-01-01", "2027-03-26", "2027-06-18", "2027-12-24"):
            self.assertFalse(weekly_payout_day(date.fromisoformat(day)))
        self.assertTrue(weekly_payout_day(date(2027, 1, 8)))
        self.assertTrue(weekly_payout_day(date(2027, 11, 26)))


class FrozenDateTime(datetime):
    instant = datetime(2027, 1, 2, 7, 13, tzinfo=ITALY_TZ)

    @classmethod
    def now(cls, tz=None):
        return cls.instant.astimezone(tz) if tz else cls.instant.replace(tzinfo=None)


class Message:
    def __init__(self):
        self.replies = []
        self.from_user = SimpleNamespace(id=1, username="alpha")

    async def reply_text(self, text, **kwargs):
        self.replies.append(text)


class FakeBot:
    def __init__(self):
        self.messages = []

    async def send_message(self, **kwargs):
        self.messages.append(kwargs["text"])


class HandlerTests(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        FrozenDateTime.instant = datetime(2027, 1, 2, 7, 13, tzinfo=ITALY_TZ)
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        self.db.executescript("""
            CREATE TABLE balances (user_id INTEGER PRIMARY KEY, username TEXT, balance REAL);
            CREATE TABLE predictions (user_id INTEGER, username TEXT, prediction REAL, date TEXT,
                UNIQUE(user_id, date));
            CREATE TABLE winners (date TEXT PRIMARY KEY, result TEXT);
            CREATE TABLE weekly_pot (week_start TEXT PRIMARY KEY, amount REAL);
            CREATE TABLE bans (user_id INTEGER PRIMARY KEY, ban_until TEXT);
            INSERT INTO balances VALUES (1,'alpha',0), (2,'beta',0), (3,'inactive',0);
            INSERT INTO predictions VALUES
                (1,'alpha',0,'2026-12-31'), (2,'beta',1,'2026-12-31'),
                (1,'alpha',0,'2027-01-08'), (2,'beta',1,'2027-01-08');
            INSERT INTO weekly_pot VALUES ('2026-12-28',350);
        """)
        src = Path(__file__).resolve().parents[1] / "GME_TelegramBot.py"
        tree = ast.parse(src.read_text(encoding="utf-8"))
        names = {
            "bet", "scommesse", "vincitore", "tesoretto", "_send_reminders",
            "get_unassigned_pot", "clear_unassigned_pot",
            "get_gme_closing_percentage_for_date", "get_gme_closing_percentage_yesterday",
        }
        functions = [node for node in tree.body if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef))
                     and node.name in names]
        self.assertEqual({node.name for node in functions}, names)
        self.ns = dict(
            datetime=FrozenDateTime, timedelta=timedelta, time=time, timezone=timezone,
            ZoneInfo=ZoneInfo, ITALY_TZ=ITALY_TZ, is_trading_day=is_trading_day,
            is_calendar_supported=is_calendar_supported, previous_trading_day=previous_trading_day,
            resolve_target_day=resolve_target_day, bet_cutoff=bet_cutoff,
            result_available_at=result_available_at, market_week_start=week_start,
            weekly_payout_day=weekly_payout_day, conn=self.db, c=self.db.cursor(),
            asyncio=asyncio, logging=logging, ParseMode=SimpleNamespace(HTML="HTML"),
            GME_TICKER="GME", API_KEY="test", GROUP_TOPIC_CHAT_ID=10,
            REMINDER_OFFSETS=[(180,"3h"), (120,"2h"), (60,"1h"), (10,"10m")],
            requests=Mock(), _get_gme_historical_closing_percentage=Mock(return_value=-0.5),
        )
        exec(compile(ast.Module(body=functions, type_ignores=[]), str(src), "exec",
                     flags=__future__.annotations.compiler_flag), self.ns)
        self.quote_handler = self.ns["get_gme_closing_percentage_for_date"]
        self.price = Mock(return_value=-0.5)
        self.ns["get_gme_closing_percentage_for_date"] = self.price

    def now(self, day, hh=7, mm=13):
        FrozenDateTime.instant = datetime.combine(date.fromisoformat(day), time(hh, mm), ITALY_TZ)

    async def call(self, cmd, *args):
        msg = Message()
        await self.ns[cmd](SimpleNamespace(message=msg), SimpleNamespace(args=list(args)))
        return msg.replies[-1]

    async def test_holiday_and_weekend_reject_bets_and_results(self):
        self.assertIn("chiuso", await self.call("bet", "1"))
        self.assertIn("2027-01-02", await self.call("vincitore"))
        self.assertIn("2027-01-01", await self.call("vincitore", "2027-01-01"))
        self.price.assert_not_called()
        self.assertIn("350", await self.call("tesoretto"))
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM winners").fetchone()[0], 0)

    async def test_yesterday_recovers_last_session_and_retains_pot(self):
        self.assertIn("2026-12-31", await self.call("scommesse", "yesterday"))
        self.assertIn("1.00%", await self.call("scommesse", "2026-12-31"))
        result = await self.call("vincitore", "yesterday")
        self.assertIn("2026-12-31", result)
        self.assertIn("360.0€", result)
        self.assertNotIn("Tesoretto settimanale", result)
        self.price.assert_called_once_with(date(2026, 12, 31))
        self.assertEqual(self.db.execute("SELECT amount FROM weekly_pot").fetchall(), [(360.0,)])
        self.assertEqual(await self.call("vincitore", "2026-12-31"), result)
        self.price.assert_called_once()
        self.now("2027-01-08", 22, 10)
        result = await self.call("vincitore")
        self.assertIn("370.0€", result)
        self.assertIn("Tesoretto settimanale", result)
        self.assertEqual(self.db.execute("SELECT * FROM weekly_pot").fetchall(), [])

    async def test_perfect_guess_friday_releases_carryover(self):
        self.price.return_value = 0.0
        self.now("2027-01-08", 22, 10)
        result = await self.call("vincitore")
        self.assertIn("Perfect guess", result)
        self.assertIn("360.0€ (tesoretto)", result)
        self.assertEqual(self.db.execute("SELECT * FROM weekly_pot").fetchall(), [])

    async def test_no_out_of_order_settlement(self):
        self.db.execute("INSERT INTO winners VALUES ('2027-01-08','cached')")
        self.assertIn("ripristino amministrativo", await self.call("vincitore", "yesterday"))
        self.price.assert_not_called()

    async def test_today_cutoff_privacy_and_reminders(self):
        self.now("2027-03-15", 13, 30)
        self.db.execute("INSERT INTO predictions VALUES (1,'alpha',1.25,'2027-03-15')")
        self.assertNotIn("1.25%", await self.call("scommesse"))
        bot, state = FakeBot(), {}
        await self.ns["_send_reminders"](bot, state, FrozenDateTime.now(ITALY_TZ))
        await self.ns["_send_reminders"](bot, state, FrozenDateTime.now(ITALY_TZ))
        self.assertEqual(len(bot.messages), 1)
        self.assertIn("14:30", bot.messages[0])
        self.now("2027-03-15", 14, 30)
        self.assertIn("14:30", await self.call("bet", "1.25"))
        self.assertIn("1.25%", await self.call("scommesse"))
        self.assertIn("21:10", await self.call("vincitore", "2027-03-15"))
        self.now("2027-03-26", 13, 30)
        await self.ns["_send_reminders"](bot, state, FrozenDateTime.now(ITALY_TZ))
        self.assertEqual(len(bot.messages), 1)

    async def test_early_close_gate(self):
        self.now("2027-11-26", 19, 9)
        self.assertIn("19:10", await self.call("vincitore"))
        self.price.assert_not_called()
        self.now("2027-11-26", 19, 10)
        self.assertIn("Nessuna previsione", await self.call("vincitore"))

    def test_quote_reuse_only_if_date_matches(self):
        req = self.ns["requests"]
        ts = datetime(2026, 12, 31, 16, tzinfo=ZoneInfo("America/New_York")).timestamp()
        req.get.return_value.json.return_value = {"t": ts, "pc": 20, "c": 19.9}
        self.assertEqual(self.quote_handler(date(2026, 12, 31)), -0.5)
        self.ns["_get_gme_historical_closing_percentage"].assert_not_called()
        req.get.return_value.json.return_value = {"t": ts - 86400, "pc": 20, "c": 19}
        self.assertEqual(self.quote_handler(date(2026, 12, 31)), -0.5)
        self.ns["_get_gme_historical_closing_percentage"].assert_called_once_with(date(2026, 12, 31))
        req.reset_mock()
        self.assertIsNone(self.quote_handler(date(2027, 1, 1)))
        req.get.assert_not_called()


if __name__ == "__main__":
    unittest.main()
