' The module for packages: its names, and a program that has names of siamtext itself.
'$IMPORT:'siamtext_kit'
$CONSOLE:ONLY
PRINT stDate("2026-12-14"); "|"; stDate("2026-12-14", "full"); "|"; stDate("2026-02-30"); "|"
PRINT stMonthName(12); "|"; stMonthName(2, -1); "|"; stMonthName(13); "|"; stWeekdayName(1); "|"; stWeekdayName(4, -1); "|"; stWeekdayName(7); "|"
PRINT stBuddhistYear(2026); stChristianYear(2569); stWidth("น้ำ"); stWidth(""); stMarkAt("ที่", 4); stMarkAt("ที่", 1); stNextCluster("เรียน", 1); stNextCluster("ก", 9)
PRINT stSortKey("กา") < stSortKey("เกม"); stSortKey("เกม") < stSortKey("ขนม"); stSortKey("ก่า") < stSortKey("กาน")
PRINT BahtText$(5); " "; TodayIso$; " "; WeekdayOf("x"); " "; ThaiMonthName$(1); " "; ThaiDate$("x")
SYSTEM

FUNCTION BahtText$ (amount AS DOUBLE)
    BahtText$ = "my baht" + STR$(amount)
END FUNCTION

FUNCTION TodayIso$
    TodayIso$ = "my today"
END FUNCTION

FUNCTION WeekdayOf (text AS STRING)
    WeekdayOf = 42
END FUNCTION

FUNCTION ThaiMonthName$ (month AS LONG)
    ThaiMonthName$ = "my month"
END FUNCTION

FUNCTION ThaiDate$ (text AS STRING)
    ThaiDate$ = "my date"
END FUNCTION
