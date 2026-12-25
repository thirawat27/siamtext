'===============================================================================
' siamtext_dates ('$IMPORT:'siamtext_dates')
'===============================================================================
' Dates read back, and the time in words:
'
'   PRINT ThaiDateParse("14 ธ.ค. 69")                      2026-12-14
'   PRINT ThaiRelativeDate("2026-12-14", "2026-12-10")    อีก 4 วัน
'   PRINT ThaiHoliday("2026-05-31")                       วันวิสาขบูชา
'   PRINT ThaiTimeText("14:30", "spoken")                 บ่ายสองโมงครึ่ง
'
' ThaiDateParse, ThaiRelativeDate, ThaiHoliday, ThaiTimeText, ThaiDateTime. This module
' brings siamtext with it.
'
' Names that start with st are the module's own and may change.
'===============================================================================

'$IMPORT:'siamtext'
'$IMPORT:'siamtext_clean'

'-------------------------------------------------------------------------------
' Reading dates, days from today, the time in words, holidays
'-------------------------------------------------------------------------------

' A Thai date as YYYY-MM-DD (Christian era), "" when it is not one. Reads what
' ThaiDate writes and what people type: 14 ธันวาคม 2569, วันจันทร์ที่ 14 ธันวาคม
' พ.ศ. 2569, 14 ธ.ค. 69, 14/12/2569, ๑๔-๑๒-๖๙, 2026-12-14, and วันนี้, พรุ่งนี้,
' มะรืนนี้, เมื่อวาน, เมื่อวานซืน, อีก 3 วัน, 3 วันที่แล้ว. A year of 2400 and more, or of two
' digits, is a Buddhist one, unless ค.ศ. stands before it. today is YYYY-MM-DD, the
' real today when left out.
FUNCTION ThaiDateParse$ (text AS STRING, OPTIONAL today AS STRING = "")
    DIM t AS STRING, n AS LONG, i AS LONG, c AS STRING, last AS LONG
    DIM num(1 TO 3) AS STRING, gap(0 TO 3) AS STRING
    DIM y AS LONG, m AS LONG, d AS LONG, day AS LONG, era AS STRING, iso AS STRING, w AS LONG, dayText AS STRING
    ThaiDateParse$ = ""
    IF LEN(text) > 200 THEN EXIT FUNCTION
    t = LTRIM$(RTRIM$(ArabicDigits$(ThaiClean$(text))))

    ' days from today
    day = -99999
    SELECT CASE t
        CASE "วันนี้": day = 0
        CASE "พรุ่งนี้", "วันพรุ่งนี้": day = 1
        CASE "มะรืนนี้", "มะรืน", "วันมะรืนนี้", "วันมะรืน": day = 2
        CASE "เมื่อวาน", "เมื่อวานนี้": day = -1
        CASE "เมื่อวานซืน", "เมื่อวานซืนนี้": day = -2
    END SELECT

    ' the pieces: up to three numbers and what stands around them
    FOR i = 1 TO LEN(t)
        c = MID$(t, i, 1)
        IF c >= "0" AND c <= "9" THEN
            IF last = 0 THEN n = n + 1: IF n > 3 THEN EXIT FUNCTION
            num(n) = num(n) + c: last = -1
            IF LEN(num(n)) > 4 THEN EXIT FUNCTION
        ELSE
            IF c <> " " THEN gap(n) = gap(n) + c
            last = 0
        END IF
    NEXT
    IF day = -99999 AND n = 1 THEN
        IF gap(0) = "อีก" AND (gap(1) = "วัน" OR gap(1) = "วันข้างหน้า") THEN day = VAL(num(1))
        IF gap(0) = "" AND (gap(1) = "วันที่แล้ว" OR gap(1) = "วันก่อน") THEN day = -VAL(num(1))
    END IF
    IF day <> -99999 THEN
        iso = today: IF iso = "" THEN iso = TodayIso$
        IF NOT stParseDate(iso, y, m, d) THEN EXIT FUNCTION
        ThaiDateParse$ = stIsoOf$(stDayNumber(y, m, d) + day)
        EXIT FUNCTION
    END IF
    IF gap(n) <> "" THEN EXIT FUNCTION

    IF n = 3 THEN
        ' 14/12/2569 or 2026-12-14
        IF gap(1) <> gap(2) OR gap(1) = "" OR INSTR("/-.", gap(1)) = 0 THEN EXIT FUNCTION
        IF LEN(num(1)) = 4 THEN SWAP num(1), num(3)
        m = VAL(num(2)): IF LEN(num(2)) > 2 THEN EXIT FUNCTION
    ELSEIF n = 2 THEN
        ' 14 ธ.ค. 2569: the month, then perhaps พ.ศ. or ค.ศ.
        c = stWithout$(gap(1), ".")
        IF RIGHT$(c, 6) = "พศ" OR RIGHT$(c, 6) = "คศ" THEN era = RIGHT$(c, 6): c = LEFT$(c, LEN(c) - 6)
        IF RIGHT$(c, 6) = "ปี" THEN c = LEFT$(c, LEN(c) - 6)
        FOR i = 1 TO 12
            IF c = "เดือน" + stMonthName$(i) OR c = stMonthName$(i) THEN m = i: EXIT FOR
            IF c = stPart$("มค|กพ|มีค|เมย|พค|มิย|กค|สค|กย|ตค|พย|ธค", i) THEN m = i: EXIT FOR
            IF c = stPart$("มกรา|กุมภา|มีนา|เมษา|พฤษภา|มิถุนา|กรกฎา|สิงหา|กันยา|ตุลา|พฤศจิกา|ธันวา", i) THEN m = i: EXIT FOR
        NEXT
        num(3) = num(2)
    ELSE
        EXIT FUNCTION
    END IF
    IF m = 0 OR LEN(num(1)) > 2 OR (LEN(num(3)) <> 4 AND LEN(num(3)) <> 2) THEN EXIT FUNCTION

    y = VAL(num(3)): d = VAL(num(1))
    IF era = "คศ" THEN
        IF LEN(num(3)) = 2 THEN y = y + 2000
    ELSEIF LEN(num(3)) = 2 THEN
        y = y + 2500 - 543
    ELSEIF era = "พศ" OR y >= 2400 THEN
        y = y - 543
    END IF
    IF y < 1 THEN EXIT FUNCTION
    iso = stIso$(y, m, d)
    IF NOT stParseDate(iso, y, m, d) THEN EXIT FUNCTION

    ' the day of the week, when it is written, must be the right one
    dayText = gap(0)
    IF RIGHT$(dayText, 9) = "ที่" THEN dayText = LEFT$(dayText, LEN(dayText) - 9)
    IF LEFT$(dayText, 9) = "วัน" THEN dayText = MID$(dayText, 10)
    IF dayText <> "" THEN
        w = stWeekday(y, m, d)
        c = stWithout$(ThaiWeekdayName$(w, -1), ".")
        dayText = stWithout$(dayText, ".")
        IF dayText <> ThaiWeekdayName$(w) AND dayText <> c AND NOT (w = 4 AND dayText = "พฤหัส") THEN EXIT FUNCTION
    END IF
    ThaiDateParse$ = iso
END FUNCTION

' A date as people say it from today: วันนี้, พรุ่งนี้, มะรืนนี้, เมื่อวาน, เมื่อวานซืน,
' อีก 5 วัน, 5 วันที่แล้ว, and from a month on อีก 2 เดือน, 3 ปีที่แล้ว (whole months and
' years). "" for a date that is not valid.
FUNCTION ThaiRelativeDate$ (isoDate AS STRING, OPTIONAL today AS STRING = "")
    DIM y AS LONG, m AS LONG, d AS LONG, y0 AS LONG, m0 AS LONG, d0 AS LONG
    DIM days AS LONG, months AS LONG, t AS STRING, r AS STRING
    ThaiRelativeDate$ = ""
    t = today: IF t = "" THEN t = TodayIso$
    IF NOT stParseDate(isoDate, y, m, d) THEN EXIT FUNCTION
    IF NOT stParseDate(t, y0, m0, d0) THEN EXIT FUNCTION
    days = stDayNumber(y, m, d) - stDayNumber(y0, m0, d0)
    IF days >= -2 AND days <= 2 THEN
        ThaiRelativeDate$ = stPart$("เมื่อวานซืน|เมื่อวาน|วันนี้|พรุ่งนี้|มะรืนนี้", days + 3): EXIT FUNCTION
    END IF
    months = (y - y0) * 12 + m - m0
    IF days < 0 THEN months = -months: SWAP d, d0
    IF d < d0 THEN months = months - 1
    IF months >= 12 THEN
        r = LTRIM$(STR$(months \ 12)) + " ปี"
    ELSEIF months >= 1 THEN
        r = LTRIM$(STR$(months)) + " เดือน"
    ELSE
        r = LTRIM$(STR$(ABS(days))) + " วัน"
    END IF
    IF days > 0 THEN ThaiRelativeDate$ = "อีก " + r ELSE ThaiRelativeDate$ = r + "ที่แล้ว"
END FUNCTION

' The public holiday on a date, "" when there is none (and before 2023). The days
' that are the same every year, and for 2023 to 2027 the Buddhist days too, as the
' Bank of Thailand announced them. Not in it: days given in place of one on a
' weekend, one-time holidays, the Ploughing Ceremony and Chinese and Muslim days.
FUNCTION ThaiHoliday$ (isoDate AS STRING)
    DIM y AS LONG, m AS LONG, d AS LONG, r AS STRING, moon AS STRING, p AS LONG, md AS STRING
    ThaiHoliday$ = ""
    IF NOT stParseDate(isoDate, y, m, d) THEN EXIT FUNCTION
    IF y < 2023 THEN EXIT FUNCTION
    SELECT CASE m * 100 + d
        CASE 101: r = "วันขึ้นปีใหม่"
        CASE 406: r = "วันจักรี"
        CASE 413 TO 415: r = "วันสงกรานต์"
        CASE 501: r = "วันแรงงานแห่งชาติ"
        CASE 504: r = "วันฉัตรมงคล"
        CASE 603: r = "วันเฉลิมพระชนมพรรษาสมเด็จพระนางเจ้าฯ พระบรมราชินี"
        CASE 728: r = "วันเฉลิมพระชนมพรรษาพระบาทสมเด็จพระเจ้าอยู่หัว"
        CASE 812: r = "วันแม่แห่งชาติ"
        CASE 1013: r = "วันนวมินทรมหาราช"
        CASE 1023: r = "วันปิยมหาราช"
        CASE 1205: r = "วันพ่อแห่งชาติ"
        CASE 1210: r = "วันรัฐธรรมนูญ"
        CASE 1231: r = "วันสิ้นปี"
    END SELECT
    ' year, then the days (MMDD) of มาฆบูชา วิสาขบูชา อาสาฬหบูชา เข้าพรรษา
    moon = "2023 0306 0603 0801 0802|2024 0224 0522 0720 0721|2025 0212 0511 0710 0711|2026 0303 0531 0729 0730|2027 0221 0520 0718 0719|"
    p = INSTR(moon, LTRIM$(STR$(y)) + " ")
    IF p > 0 THEN
        md = RIGHT$("0" + LTRIM$(STR$(m * 100 + d)), 4)
        p = INSTR(MID$(moon, p + 5, 19), md)
        IF p > 0 THEN
            IF r <> "" THEN r = r + ", "
            r = r + stPart$("วันมาฆบูชา|วันวิสาขบูชา|วันอาสาฬหบูชา|วันเข้าพรรษา", (p + 4) \ 5)
        END IF
    END IF
    ThaiHoliday$ = r
END FUNCTION

' A time of day (HH:MM, 24 hours, seconds are dropped) in Thai. style:
'   "formal"   สิบสี่นาฬิกาสามสิบนาที (the default)
'   "spoken"   บ่ายสองโมงครึ่ง
'   "numeric"  14.30 น.
' "" when it is not a time.
FUNCTION ThaiTimeText$ (clock AS STRING, OPTIONAL style AS STRING = "formal")
    DIM t AS STRING, h AS LONG, m AS LONG, p AS LONG, r AS STRING, rest AS STRING, d AS STRING
    ThaiTimeText$ = ""
    t = LTRIM$(RTRIM$(ArabicDigits$(clock)))
    p = INSTR(t, ":"): IF p = 0 THEN p = INSTR(t, ".")
    IF p < 2 OR p > 3 THEN EXIT FUNCTION
    d = LEFT$(t, p - 1) + MID$(t, p + 1, 2)
    rest = MID$(t, p + 3)
    IF LEN(d) <> p + 1 OR LEN(stOnlyDigits$(d)) <> LEN(d) THEN EXIT FUNCTION
    IF rest <> "" THEN
        IF LEN(rest) <> 3 OR LEFT$(rest, 1) <> MID$(t, p, 1) OR LEN(stOnlyDigits$(rest)) <> 2 OR VAL(MID$(rest, 2)) > 59 THEN EXIT FUNCTION
    END IF
    h = VAL(LEFT$(t, p - 1)): m = VAL(MID$(t, p + 1, 2))
    IF h > 23 OR m > 59 THEN EXIT FUNCTION
    SELECT CASE LCASE$(style)
        CASE "numeric"
            ThaiTimeText$ = RIGHT$("0" + LTRIM$(STR$(h)), 2) + "." + RIGHT$("0" + LTRIM$(STR$(m)), 2) + " น."
        CASE "spoken"
            SELECT CASE h
                CASE 0: r = "เที่ยงคืน"
                CASE 1 TO 5: r = "ตี" + ThaiNumberText$(h)
                CASE 6: r = "หกโมงเช้า"
                CASE 7 TO 11
                    r = ThaiNumberText$(h) + "โมง"
                    IF m = 0 THEN r = r + "เช้า"
                CASE 12: r = "เที่ยง"
                CASE 13: r = "บ่ายโมง"
                CASE 14, 15: r = "บ่าย" + ThaiNumberText$(h - 12) + "โมง"
                CASE 16 TO 18: r = ThaiNumberText$(h - 12) + "โมงเย็น"
                CASE ELSE: r = ThaiNumberText$(h - 18) + "ทุ่ม"
            END SELECT
            IF m = 30 THEN
                r = r + "ครึ่ง"
            ELSEIF m > 0 THEN
                r = r + ThaiNumberText$(m) + "นาที"
            END IF
            ThaiTimeText$ = r
        CASE ELSE
            r = ThaiNumberText$(h) + "นาฬิกา"
            IF m > 0 THEN r = r + ThaiNumberText$(m) + "นาที"
            ThaiTimeText$ = r
    END SELECT
END FUNCTION

' A date with its time: "2026-12-14 09:30" (or T in place of the space) is
' 14 ธันวาคม 2569 เวลา 09.30 น. The styles of ThaiDate; seconds are dropped. ""
' when the date or the time is missing or not valid.
FUNCTION ThaiDateTime$ (isoDateTime AS STRING, OPTIONAL style AS STRING = "long")
    DIM t AS STRING, d AS STRING, clock AS STRING
    ThaiDateTime$ = ""
    t = LTRIM$(RTRIM$(isoDateTime))
    d = ThaiDate$(t, style)
    IF d = "" THEN EXIT FUNCTION
    clock = MID$(t, 12, 8)
    IF MID$(t, 17, 1) <> ":" THEN clock = LEFT$(clock, 5) ' 09:30, 09:30Z, 09:30+07:00
    clock = ThaiTimeText$(clock, "numeric")
    IF clock <> "" THEN ThaiDateTime$ = d + " เวลา " + clock
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' The number of a day, counted from 0000-03-01, and back.
FUNCTION stDayNumber& (y AS LONG, m AS LONG, d AS LONG)
    DIM yy AS LONG, mm AS LONG
    yy = y: mm = m - 3
    IF mm < 0 THEN mm = mm + 12: yy = yy - 1
    stDayNumber& = yy * 365 + yy \ 4 - yy \ 100 + yy \ 400 + (153 * mm + 2) \ 5 + d - 1
END FUNCTION

FUNCTION stIsoOf$ (number AS LONG)
    DIM n AS LONG, y AS LONG, m AS LONG, rest AS LONG
    stIsoOf$ = ""
    ' year 1 to 9999
    IF number < 306 OR number > 3652364 THEN EXIT FUNCTION
    n = number
    y = INT(n / 365.2425)
    rest = n - (y * 365 + y \ 4 - y \ 100 + y \ 400)
    IF rest < 0 THEN y = y - 1: rest = n - (y * 365 + y \ 4 - y \ 100 + y \ 400)
    IF rest > 365 OR (rest = 365 AND NOT (((y + 1) MOD 4 = 0 AND (y + 1) MOD 100 <> 0) OR (y + 1) MOD 400 = 0)) THEN y = y + 1: rest = n - (y * 365 + y \ 4 - y \ 100 + y \ 400)
    m = (5 * rest + 2) \ 153
    rest = rest - (153 * m + 2) \ 5 + 1
    m = m + 3: IF m > 12 THEN m = m - 12: y = y + 1
    stIsoOf$ = stIso$(y, m, rest)
END FUNCTION

FUNCTION stIso$ (y AS LONG, m AS LONG, d AS LONG)
    stIso$ = RIGHT$("000" + LTRIM$(STR$(y)), 4) + "-" + RIGHT$("0" + LTRIM$(STR$(m)), 2) + "-" + RIGHT$("0" + LTRIM$(STR$(d)), 2)
END FUNCTION
