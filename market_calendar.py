"""NYSE cash-equity calendar and game times (Europe/Rome).

Source: https://www.nyse.com/trade/hours-calendars
2026 historical dates retained; 2027–2029 as published on 2027-01-02.
For future years, fail closed until the published calendar is reviewed.
"""
from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo

ITALY_TZ = ZoneInfo("Europe/Rome")
NEW_YORK_TZ = ZoneInfo("America/New_York")
SUPPORTED_YEARS = frozenset({2026, 2027, 2028, 2029})

# Full-day closures only, on observed dates.
CHIUSURE_MERCATO = frozenset({
    # 2026
    "2026-01-01", "2026-01-19", "2026-02-16", "2026-04-03",
    "2026-05-25", "2026-06-19", "2026-07-03", "2026-09-07",
    "2026-11-26", "2026-12-25",
    # 2027
    "2027-01-01", "2027-01-18", "2027-02-15", "2027-03-26",
    "2027-05-31", "2027-06-18", "2027-07-05", "2027-09-06",
    "2027-11-25", "2027-12-24",
    # 2028: NYSE does not observe New Year's Day on Friday 2027-12-31.
    "2028-01-17", "2028-02-21", "2028-04-14", "2028-05-29",
    "2028-06-19", "2028-07-04", "2028-09-04", "2028-11-23",
    "2028-12-25",
    # 2029
    "2029-01-01", "2029-01-15", "2029-02-19", "2029-03-30",
    "2029-05-28", "2029-06-19", "2029-07-04", "2029-09-03",
    "2029-11-22", "2029-12-25",
})

EARLY_CLOSES = frozenset({
    "2026-11-27", "2026-12-24",
    "2027-11-26",
    "2028-07-03", "2028-11-24",
    "2029-07-03", "2029-11-23", "2029-12-24",
})


def is_calendar_supported(day: date) -> bool:
    return day.year in SUPPORTED_YEARS


def is_trading_day(day: date) -> bool:
    return (
        is_calendar_supported(day)
        and day.weekday() < 5
        and day.isoformat() not in CHIUSURE_MERCATO
    )


def previous_trading_day(day: date) -> date:
    """Previous session, excluding the input date (including across New Year)."""
    candidate = day - timedelta(days=1)
    while is_calendar_supported(candidate):
        if is_trading_day(candidate):
            return candidate
        candidate -= timedelta(days=1)
    raise ValueError("Calendario NYSE non disponibile per la seduta precedente.")


def resolve_target_day(args, today: date) -> date:
    """No argument = today; yesterday = previous session; ISO date = exact day."""
    if not args:
        target = today
    elif len(args) != 1:
        raise ValueError("Usa yesterday oppure una data YYYY-MM-DD.")
    elif args[0].lower() == "yesterday":
        target = previous_trading_day(today)
    else:
        try:
            target = date.fromisoformat(args[0])
            if target.isoformat() != args[0]:
                raise ValueError
        except ValueError:
            raise ValueError("Usa yesterday oppure una data YYYY-MM-DD.") from None
    if target > today:
        raise ValueError("Non puoi selezionare una data futura.")
    if not is_calendar_supported(target):
        raise ValueError("Calendario NYSE non disponibile per questa data.")
    return target


def bet_cutoff(day: date) -> datetime:
    """NYSE opens 09:30 ET; stop accepting bets exactly at that instant."""
    if not is_trading_day(day):
        raise ValueError("Mercato chiuso o calendario non disponibile.")
    return datetime.combine(day, time(9, 30), NEW_YORK_TZ).astimezone(ITALY_TZ)


def result_available_at(day: date) -> datetime:
    """Regular close (16:00 ET; 13:00 ET on early-close days) + 10 min."""
    if not is_trading_day(day):
        raise ValueError("Mercato chiuso o calendario non disponibile.")
    close = time(13, 0) if day.isoformat() in EARLY_CLOSES else time(16, 0)
    return (datetime.combine(day, close, NEW_YORK_TZ) + timedelta(minutes=10)).astimezone(ITALY_TZ)


def week_start(day: date) -> str:
    """Monday's full ISO date: no ISO-week-number collisions across years."""
    return (day - timedelta(days=day.weekday())).isoformat()


def weekly_payout_day(day: date) -> bool:
    """Keep the existing game rule: only an open Friday awards the pot."""
    return day.weekday() == 4 and is_trading_day(day)
