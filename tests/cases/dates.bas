' Thai dates in the Buddhist era.
'$IMPORT:'siamtext'
$CONSOLE:ONLY
FOR i = 1 TO 4
    READ s$
    PRINT ThaiDate("2026-12-14", s$)
NEXT
DATA long,full,short,numeric
PRINT ThaiDate("2024-02-29"); "|"; ThaiDate("2023-02-29"); "|"; ThaiDate("2026-13-01"); "|"; ThaiDate("14/12/2026"); "|"; ThaiDate("1900-02-29")
PRINT ThaiDate("2000-01-01", "full")
PRINT WeekdayOf("2026-12-14"); WeekdayOf("2000-01-01"); WeekdayOf("nope")
FOR m = 0 TO 13: PRINT ThaiMonthName(m, -1); " ";: NEXT: PRINT
PRINT ThaiMonthName(2); " "; ThaiWeekdayName(4); " "; BuddhistYear(2026); ChristianYear(2569)
t$ = TodayIso: PRINT LEN(t$); MID$(t$, 5, 1); MID$(t$, 8, 1); LEN(ThaiToday) > 0
SYSTEM
