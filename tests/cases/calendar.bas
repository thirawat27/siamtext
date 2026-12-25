' Reading dates, days from today, the time in words, holidays.
'$IMPORT:'siamtext_dates'
$CONSOLE:ONLY
DIM t AS STRING, d AS STRING
DO
    READ t: IF t = "end" THEN EXIT DO
    PRINT ThaiDateParse(t, "2026-12-25"); "|";
LOOP
PRINT
DATA "14 ธันวาคม 2569","วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569","14 ธ.ค. 69","14/12/2569","๑๔-๑๒-๖๙","2026-12-14","2569-12-14","14 ธันวาคม ค.ศ. 2026"
DATA "วันนี้","พรุ่งนี้","มะรืนนี้","เมื่อวาน","เมื่อวานซืน","อีก 7 วัน","360 วันที่แล้ว","29 ก.พ. 2567"
DATA "29 ก.พ. 2568","วันอังคารที่ 14 ธันวาคม 2569","14 ธันวาคม","31/4/2569","1/1/1/1","0/0/0","x","","end"
' every way ThaiDate writes a date is read back
FOR i = 1 TO 4
    d = "2024-02-29"
    IF ThaiDateParse(ThaiDate(d, MID$("long   full   short  numeric", i * 7 - 6, 7))) <> d THEN PRINT "style"; i
NEXT
FOR i = 1 TO 12
    READ t: PRINT ThaiRelativeDate(t, "2026-12-25"); "|";
NEXT
PRINT
DATA "2026-12-25","2026-12-26","2026-12-27","2026-12-28","2026-12-24","2026-12-23","2027-01-24","2027-01-25","2026-11-25","2027-12-25","2023-12-26","bad"
DO
    READ t: IF t = "end" THEN EXIT DO
    PRINT ThaiTimeText(t); "|"; ThaiTimeText(t, "spoken"); "|"; ThaiTimeText(t, "numeric")
LOOP
DATA "00:00","01:15","6:00","08:30","09:00","12:00","13:00","14:30","18.05","19:00","23:59:59","24:00","12:60","1:2","","end"
DO
    READ t: IF t = "end" THEN EXIT DO
    PRINT ThaiHoliday(t); "|";
LOOP
PRINT
PRINT ThaiDate("2026-12-31", "day"); "|"; ThaiWeekdayName(4, -1); "|"; ThaiWeekdayName(0, -1); "|"; ThaiWeekdayName(7, -1); "|"
PRINT ThaiDateTime("2026-12-31T09:30"); "|"; ThaiDateTime("2026-12-31 23:05:10", "short"); "|"; ThaiDateTime("2026-12-31T09:30+07:00"); "|"; ThaiDateTime("2026-12-31"); "|"; ThaiDateTime("2026-02-30 09:30"); "|"; ThaiDateTime("2026-12-31 25:00"); "|"
DATA "2026-01-01","2030-04-14","2026-03-03","2027-05-20","2024-07-20","2024-07-21","2026-12-25","2022-01-01","2028-02-10","x","end"
SYSTEM
