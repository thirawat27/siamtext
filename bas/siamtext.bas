'===============================================================================
' siamtext ('$IMPORT:'siamtext')
'===============================================================================
' Thai text and data as plain functions:
'
'   '$IMPORT:'siamtext'
'   PRINT BahtText(1250.5)                 หนึ่งพันสองร้อยห้าสิบบาทห้าสิบสตางค์
'   PRINT ThaiDate("2026-12-14")           14 ธันวาคม 2569
'   IF ThaiIdValid("1-1111-11111-11-9") THEN PRINT "ok"
'   PRINT PromptPayPayload("081-234-5678", 100)
'
' Baht in words, Buddhist-era dates, Thai ID and tax numbers, PromptPay QR
' payloads, Thai digits, phone numbers, the width of Thai text on screen and
' a key for sorting Thai words. Text is UTF-8, as QBNex source files are.
'
' Names that start with st are the module's own and may change.
'===============================================================================

'-------------------------------------------------------------------------------
' Numbers in words
'-------------------------------------------------------------------------------

' An amount of money in Thai words, as on a cheque or a receipt:
' BahtText(121.25) is หนึ่งร้อยยี่สิบเอ็ดบาทยี่สิบห้าสตางค์, BahtText(100) is
' หนึ่งร้อยบาทถ้วน. Rounded to the satang; up to 15 digits of baht, "" for more
' (and for infinity).
FUNCTION BahtText$ (amount AS DOUBLE)
    DIM baht AS DOUBLE, satang AS LONG, b AS STRING, s AS STRING, r AS STRING
    IF NOT stMoney(amount, baht, satang) THEN BahtText$ = "": EXIT FUNCTION
    b = stDigits$(baht)
    s = stDigits$(satang)
    IF b = "0" AND s = "0" THEN BahtText$ = "ศูนย์บาทถ้วน": EXIT FUNCTION
    IF amount < 0 THEN r = "ลบ"
    IF b <> "0" THEN r = r + stWords$(b) + "บาท"
    IF s = "0" THEN
        r = r + "ถ้วน"
    ELSE
        r = r + stWords$(s) + "สตางค์"
    END IF
    BahtText$ = r
END FUNCTION

' An amount of money in figures: ThaiMoney(1234.5) is 1,234.50. Rounded to the
' satang as in BahtText; up to 15 digits of baht, "" for more (and for infinity).
FUNCTION ThaiMoney$ (amount AS DOUBLE)
    DIM baht AS DOUBLE, satang AS LONG, b AS STRING, r AS STRING
    IF NOT stMoney(amount, baht, satang) THEN ThaiMoney$ = "": EXIT FUNCTION
    b = stDigits$(baht)
    DO WHILE LEN(b) > 3
        r = "," + RIGHT$(b, 3) + r
        b = LEFT$(b, LEN(b) - 3)
    LOOP
    r = b + r + "." + RIGHT$("0" + stDigits$(satang), 2)
    IF amount < 0 AND (baht > 0 OR satang > 0) THEN r = "-" + r
    ThaiMoney$ = r
END FUNCTION

' A whole number in Thai words: ThaiNumberText(2021) is สองพันยี่สิบเอ็ด.
' The decimals are dropped; "" for infinity and for more than 9007199254740992,
' where a DOUBLE no longer holds every digit.
FUNCTION ThaiNumberText$ (number AS DOUBLE)
    DIM d AS STRING
    IF NOT (ABS(number) <= 9007199254740992#) THEN ThaiNumberText$ = "": EXIT FUNCTION
    d = stDigits$(INT(ABS(number)))
    IF d = "0" THEN ThaiNumberText$ = "ศูนย์": EXIT FUNCTION
    IF number <= -1 THEN ThaiNumberText$ = "ลบ" + stWords$(d) ELSE ThaiNumberText$ = stWords$(d)
END FUNCTION

' The digits 0-9 of text as Thai digits ๐-๙.
FUNCTION ThaiDigits$ (text AS STRING)
    DIM r AS STRING, i AS LONG, a AS LONG
    FOR i = 1 TO LEN(text)
        a = ASC(text, i)
        IF a >= 48 AND a <= 57 THEN r = r + CHR$(&HE0) + CHR$(&HB9) + CHR$(&H90 + a - 48) ELSE r = r + CHR$(a)
    NEXT
    ThaiDigits$ = r
END FUNCTION

' The Thai digits ๐-๙ of text as 0-9.
FUNCTION ArabicDigits$ (text AS STRING)
    DIM r AS STRING, i AS LONG, a AS LONG
    i = 1
    DO WHILE i <= LEN(text)
        a = ASC(text, i)
        IF a = &HE0 AND i + 2 <= LEN(text) THEN
            IF ASC(text, i + 1) = &HB9 AND ASC(text, i + 2) >= &H90 AND ASC(text, i + 2) <= &H99 THEN
                r = r + CHR$(48 + ASC(text, i + 2) - &H90): i = i + 3: _CONTINUE
            END IF
        END IF
        r = r + CHR$(a): i = i + 1
    LOOP
    ArabicDigits$ = r
END FUNCTION

'-------------------------------------------------------------------------------
' Dates
'-------------------------------------------------------------------------------

' A date written the Thai way, with the Buddhist-era year. date is
' YYYY-MM-DD (Christian era), such as "2026-12-14". style:
'   "long"     14 ธันวาคม 2569 (the default)
'   "full"     วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569
'   "short"    14 ธ.ค. 69
'   "numeric"  14/12/2569
' A date that is not valid gives "".
FUNCTION ThaiDate$ (isoDate AS STRING, OPTIONAL style AS STRING = "long")
    DIM y AS LONG, m AS LONG, d AS LONG, be AS STRING
    IF NOT stParseDate(isoDate, y, m, d) THEN ThaiDate$ = "": EXIT FUNCTION
    be = LTRIM$(STR$(y + 543))
    SELECT CASE LCASE$(style)
        CASE "full"
            ThaiDate$ = "วัน" + ThaiWeekdayName$(stWeekday(y, m, d)) + "ที่ " + LTRIM$(STR$(d)) + " " + ThaiMonthName$(m) + " พ.ศ. " + be
        CASE "short"
            ThaiDate$ = LTRIM$(STR$(d)) + " " + ThaiMonthName$(m, -1) + " " + RIGHT$(be, 2)
        CASE "numeric"
            ThaiDate$ = RIGHT$("0" + LTRIM$(STR$(d)), 2) + "/" + RIGHT$("0" + LTRIM$(STR$(m)), 2) + "/" + be
        CASE ELSE
            ThaiDate$ = LTRIM$(STR$(d)) + " " + ThaiMonthName$(m) + " " + be
    END SELECT
END FUNCTION

' Today as ThaiDate gives it.
FUNCTION ThaiToday$ (OPTIONAL style AS STRING = "long")
    ThaiToday$ = ThaiDate$(TodayIso$, style)
END FUNCTION

' Today as YYYY-MM-DD.
FUNCTION TodayIso$
    DIM t AS STRING
    t = DATE$ ' mm-dd-yyyy
    TodayIso$ = RIGHT$(t, 4) + "-" + LEFT$(t, 2) + "-" + MID$(t, 4, 2)
END FUNCTION

' The Thai name of month 1 to 12: มกราคม, or ม.ค. when short is -1.
FUNCTION ThaiMonthName$ (month AS LONG, OPTIONAL short AS LONG = 0)
    DIM names AS STRING
    IF month < 1 OR month > 12 THEN ThaiMonthName$ = "": EXIT FUNCTION
    IF short THEN
        names = "ม.ค.|ก.พ.|มี.ค.|เม.ย.|พ.ค.|มิ.ย.|ก.ค.|ส.ค.|ก.ย.|ต.ค.|พ.ย.|ธ.ค."
    ELSE
        names = "มกราคม|กุมภาพันธ์|มีนาคม|เมษายน|พฤษภาคม|มิถุนายน|กรกฎาคม|สิงหาคม|กันยายน|ตุลาคม|พฤศจิกายน|ธันวาคม"
    END IF
    ThaiMonthName$ = stPart$(names, month)
END FUNCTION

' The Thai name of a day of the week, 0 Sunday to 6 Saturday: อาทิตย์ ...
FUNCTION ThaiWeekdayName$ (weekday AS LONG)
    IF weekday < 0 OR weekday > 6 THEN ThaiWeekdayName$ = "": EXIT FUNCTION
    ThaiWeekdayName$ = stPart$("อาทิตย์|จันทร์|อังคาร|พุธ|พฤหัสบดี|ศุกร์|เสาร์", weekday + 1)
END FUNCTION

' The day of the week of a YYYY-MM-DD date, 0 Sunday to 6 Saturday; -1 when
' the date is not valid.
FUNCTION WeekdayOf% (isoDate AS STRING)
    DIM y AS LONG, m AS LONG, d AS LONG
    IF stParseDate(isoDate, y, m, d) THEN WeekdayOf% = stWeekday(y, m, d) ELSE WeekdayOf% = -1
END FUNCTION

' 2026 is 2569 in the Buddhist era.
FUNCTION BuddhistYear& (year AS LONG)
    BuddhistYear& = year + 543
END FUNCTION

' 2569 (Buddhist era) is 2026.
FUNCTION ChristianYear& (year AS LONG)
    ChristianYear& = year - 543
END FUNCTION

'-------------------------------------------------------------------------------
' Thai ID and tax numbers
'-------------------------------------------------------------------------------

' -1 when id is a valid 13-digit Thai ID or tax number (its last digit is the
' check digit). Dashes and spaces are allowed: "1-1111-11111-11-9".
FUNCTION ThaiIdValid% (id AS STRING)
    DIM d AS STRING, i AS LONG, sum AS LONG
    ThaiIdValid% = 0
    d = stOnlyDigits$(id)
    IF LEN(d) <> 13 OR LEN(stOnlyDigits$(id)) + stCount(id, "-") + stCount(id, " ") <> LEN(id) THEN EXIT FUNCTION
    FOR i = 1 TO 12
        sum = sum + VAL(MID$(d, i, 1)) * (14 - i)
    NEXT
    IF (11 - sum MOD 11) MOD 10 = VAL(RIGHT$(d, 1)) THEN ThaiIdValid% = -1
END FUNCTION

' A 13-digit ID as it is printed on the card: 1-1111-11111-11-9. Anything
' else comes back as it was.
FUNCTION ThaiIdFormat$ (id AS STRING)
    DIM d AS STRING
    d = stOnlyDigits$(id)
    IF LEN(d) <> 13 OR LEN(d) + stCount(id, "-") + stCount(id, " ") <> LEN(id) THEN ThaiIdFormat$ = id: EXIT FUNCTION
    ThaiIdFormat$ = LEFT$(d, 1) + "-" + MID$(d, 2, 4) + "-" + MID$(d, 6, 5) + "-" + MID$(d, 11, 2) + "-" + RIGHT$(d, 1)
END FUNCTION

'-------------------------------------------------------------------------------
' PromptPay
'-------------------------------------------------------------------------------

' The text of a PromptPay QR code (EMVCo, as Thai banks read it) that pays
' target: a mobile number (10 digits), a Thai ID or tax number (13 digits)
' or an e-wallet ID (15 digits). With an amount above 0 the app fills it in.
' "" when target is none of these, so that no money goes to a wrong number, and
' when the amount is under a satang or has more than 15 digits.
' Make the QR code from the text with any QR maker.
'   PromptPayPayload("081-234-5678", 100)
FUNCTION PromptPayPayload$ (target AS STRING, OPTIONAL amount AS DOUBLE = 0)
    DIM t AS STRING, d AS STRING, tag AS STRING, p AS STRING, baht AS DOUBLE, satang AS LONG
    PromptPayPayload$ = ""
    t = ArabicDigits$(target)
    d = stOnlyDigits$(t)
    IF ThaiPhoneValid(t) AND LEN(stPhoneDigits$(t)) = 10 THEN
        tag = "01": d = "0066" + MID$(stPhoneDigits$(t), 2)
    ELSEIF ThaiIdValid(t) THEN
        tag = "02"
    ELSEIF LEN(d) = 15 AND LEN(d) + stCount(t, "-") + stCount(t, " ") = LEN(t) THEN
        tag = "03"
    ELSE
        EXIT FUNCTION
    END IF
    IF NOT stMoney(amount, baht, satang) THEN EXIT FUNCTION
    IF amount > 0 AND baht = 0 AND satang = 0 THEN EXIT FUNCTION
    IF baht >= 10000000000# THEN EXIT FUNCTION ' the field of the amount has 13 characters
    p = stTlv$("00", "01")
    IF amount > 0 THEN p = p + stTlv$("01", "12") ELSE p = p + stTlv$("01", "11")
    p = p + stTlv$("29", stTlv$("00", "A000000677010111") + stTlv$(tag, d))
    p = p + stTlv$("58", "TH") + stTlv$("53", "764")
    IF amount > 0 THEN
        p = p + stTlv$("54", stDigits$(baht) + "." + RIGHT$("0" + stDigits$(satang), 2))
    END IF
    p = p + "6304"
    PromptPayPayload$ = p + RIGHT$("000" + HEX$(Crc16Ccitt&(p)), 4)
END FUNCTION

' The CRC-16/CCITT-FALSE of text (start FFFF, polynomial 1021), as QR
' payments use it.
FUNCTION Crc16Ccitt& (text AS STRING)
    DIM c AS LONG, i AS LONG, k AS LONG
    c = &HFFFF&
    FOR i = 1 TO LEN(text)
        c = c XOR (ASC(text, i) * 256)
        FOR k = 1 TO 8
            IF c AND &H8000& THEN c = ((c * 2) XOR &H1021&) AND &HFFFF& ELSE c = (c * 2) AND &HFFFF&
        NEXT
    NEXT
    Crc16Ccitt& = c
END FUNCTION

'-------------------------------------------------------------------------------
' Phone numbers
'-------------------------------------------------------------------------------

' -1 when phone is a Thai number: 10 digits for mobiles (06, 08, 09), 9 for
' fixed lines; +66 in front is allowed. Dashes, spaces and brackets too.
FUNCTION ThaiPhoneValid% (phone AS STRING)
    DIM d AS STRING
    d = stPhoneDigits$(phone)
    ThaiPhoneValid% = 0
    IF LEFT$(d, 1) <> "0" THEN EXIT FUNCTION
    SELECT CASE MID$(d, 2, 1)
        CASE "6", "8", "9": IF LEN(d) = 10 THEN ThaiPhoneValid% = -1
        CASE "0", "1": ' no area code 0 or 1
        CASE ELSE: IF LEN(d) = 9 THEN ThaiPhoneValid% = -1
    END SELECT
END FUNCTION

' A Thai phone number written the usual way: 081-234-5678, 02-123-4567,
' 053-123-456. One that is not valid comes back as it was.
FUNCTION ThaiPhoneFormat$ (phone AS STRING)
    DIM d AS STRING
    IF NOT ThaiPhoneValid(phone) THEN ThaiPhoneFormat$ = phone: EXIT FUNCTION
    d = stPhoneDigits$(phone)
    IF LEN(d) = 10 THEN
        ThaiPhoneFormat$ = LEFT$(d, 3) + "-" + MID$(d, 4, 3) + "-" + RIGHT$(d, 4)
    ELSEIF MID$(d, 2, 1) = "2" THEN
        ThaiPhoneFormat$ = LEFT$(d, 2) + "-" + MID$(d, 3, 3) + "-" + RIGHT$(d, 4)
    ELSE
        ThaiPhoneFormat$ = LEFT$(d, 3) + "-" + MID$(d, 4, 3) + "-" + RIGHT$(d, 3)
    END IF
END FUNCTION

'-------------------------------------------------------------------------------
' Thai text on screen
'-------------------------------------------------------------------------------

' The number of columns text takes on screen: vowels above and below the
' line and tone marks take none. ThaiWidth("น้ำ") is 2, LEN gives 9.
FUNCTION ThaiWidth& (text AS STRING)
    DIM i AS LONG, n AS LONG, a AS LONG
    i = 1
    DO WHILE i <= LEN(text)
        a = ASC(text, i)
        IF a < &H80 THEN
            n = n + 1: i = i + 1
        ELSEIF a >= &HF0 THEN
            n = n + 1: i = i + 4
        ELSEIF a >= &HE0 THEN
            IF NOT stIsMark(text, i) THEN n = n + 1
            i = i + 3
        ELSEIF a >= &HC0 THEN
            n = n + 1: i = i + 2
        ELSE
            i = i + 1 ' a byte that does not start a character
        END IF
    LOOP
    ThaiWidth& = n
END FUNCTION

' text with spaces after it up to width columns (ThaiWidth): for tables of
' Thai text in fixed-width fonts. Longer text is not cut.
FUNCTION ThaiPadRight$ (text AS STRING, columns AS LONG)
    DIM w AS LONG
    w = ThaiWidth(text)
    IF w < columns THEN ThaiPadRight$ = text + SPACE$(columns - w) ELSE ThaiPadRight$ = text
END FUNCTION

' text with spaces before it up to width columns, for numbers.
FUNCTION ThaiPadLeft$ (text AS STRING, columns AS LONG)
    DIM w AS LONG
    w = ThaiWidth(text)
    IF w < columns THEN ThaiPadLeft$ = SPACE$(columns - w) + text ELSE ThaiPadLeft$ = text
END FUNCTION

'-------------------------------------------------------------------------------
' Sorting
'-------------------------------------------------------------------------------

' A key that sorts Thai words in dictionary order when keys are compared
' with < and >: the vowels written before a consonant (เ แ โ ใ ไ) go after it,
' and tone marks count only when the rest is equal.
FUNCTION ThaiSortKey$ (text AS STRING)
    DIM stem AS STRING, tones AS STRING, i AS LONG, c AS STRING, nx AS STRING
    i = 1
    DO WHILE i <= LEN(text)
        c = stChar$(text, i)
        IF stIsLeading(c) AND i + LEN(c) <= LEN(text) THEN
            nx = stChar$(text, i + LEN(c))
            IF stIsConsonant(nx) THEN
                stem = stem + nx + c: tones = tones + "00": i = i + LEN(c) + LEN(nx): _CONTINUE
            END IF
        END IF
        IF stIsTone(c) THEN
            tones = tones + c
        ELSE
            stem = stem + c
            tones = tones + "0"
        END IF
        i = i + LEN(c)
    LOOP
    ThaiSortKey$ = stem + CHR$(1) + tones
END FUNCTION

' -1 when a comes before b in Thai dictionary order, 1 after, 0 the same.
FUNCTION ThaiCompare% (a AS STRING, b AS STRING)
    DIM ka AS STRING, kb AS STRING
    ka = ThaiSortKey$(a): kb = ThaiSortKey$(b)
    IF ka < kb THEN
        ThaiCompare% = -1
    ELSEIF ka > kb THEN
        ThaiCompare% = 1
    ELSE
        ThaiCompare% = 0
    END IF
END FUNCTION

' Sorts items(first TO last) in Thai dictionary order.
SUB ThaiSort (items() AS STRING, OPTIONAL first AS LONG = -2147483647, OPTIONAL last AS LONG = -2147483647)
    DIM i AS LONG, a AS LONG, b AS LONG, k AS LONG, n AS LONG, half AS LONG, middle AS LONG, last1 AS LONG
    DIM lo AS LONG, hi AS LONG, takeA AS LONG
    lo = first: hi = last
    IF lo = -2147483647 THEN lo = LBOUND(items)
    IF hi = -2147483647 THEN hi = UBOUND(items)
    IF hi <= lo THEN EXIT SUB
    n = hi - lo + 1
    REDIM keys(0 TO n - 1) AS STRING, old(0 TO n - 1) AS STRING
    REDIM order(0 TO n - 1) AS LONG, merged(0 TO n - 1) AS LONG
    FOR i = 0 TO n - 1
        old(i) = items(lo + i): keys(i) = ThaiSortKey$(old(i)): order(i) = i
    NEXT
    ' merge sort of the places: stable, and long lists stay fast
    half = 1
    DO WHILE half < n
        FOR i = 0 TO n - 1 STEP half * 2
            middle = i + half: IF middle > n THEN middle = n
            last1 = i + half * 2: IF last1 > n THEN last1 = n
            a = i: b = middle
            FOR k = i TO last1 - 1
                IF a >= middle THEN
                    takeA = 0
                ELSEIF b >= last1 THEN
                    takeA = -1
                ELSE
                    takeA = (keys(order(a)) <= keys(order(b)))
                END IF
                IF takeA THEN merged(k) = order(a): a = a + 1 ELSE merged(k) = order(b): b = b + 1
            NEXT
        NEXT
        FOR i = 0 TO n - 1: order(i) = merged(i): NEXT
        half = half * 2
    LOOP
    FOR i = 0 TO n - 1: items(lo + i) = old(order(i)): NEXT
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Splits an amount into baht and satang (the sign is left out), rounded half up;
' 0 for more than 15 digits of baht, infinity or NaN. The baht are taken off
' first: amount * 100 has more digits than a DOUBLE holds. A typed 1.005 is a
' little less than that in binary, so a tiny part of the amount is added.
FUNCTION stMoney% (amount AS DOUBLE, baht AS DOUBLE, satang AS LONG)
    DIM a AS DOUBLE, tiny AS DOUBLE
    stMoney% = 0
    a = ABS(amount)
    IF NOT (a < 1D15) THEN EXIT FUNCTION
    tiny = a * 1D-13: IF tiny > 0.001 THEN tiny = 0.001
    baht = INT(a)
    satang = INT((a - baht) * 100 + 0.5 + tiny)
    IF satang = 100 THEN baht = baht + 1: satang = 0
    stMoney% = -1
END FUNCTION

' A whole number >= 0 as its digits, without STR$'s exponent for large ones.
FUNCTION stDigits$ (n AS DOUBLE)
    DIM r AS STRING, x AS DOUBLE, q AS DOUBLE
    x = INT(n)
    IF x < 1 THEN stDigits$ = "0": EXIT FUNCTION
    DO WHILE x >= 1
        q = INT(x / 10)
        r = CHR$(48 + (x - q * 10)) + r
        x = q
    LOOP
    stDigits$ = r
END FUNCTION

' Digits (no leading zeros) in words; millions repeat ล้าน.
FUNCTION stWords$ (d AS STRING)
    DIM hi AS STRING, lo AS STRING, r AS STRING
    IF LEN(d) > 6 THEN
        hi = LEFT$(d, LEN(d) - 6): lo = RIGHT$(d, 6)
        r = stWords$(hi) + "ล้าน"
        IF VAL(lo) > 0 THEN r = r + stSix$(lo, -1)
        stWords$ = r
    ELSE
        stWords$ = stSix$(d, 0)
    END IF
END FUNCTION

' Up to six digits in words. A 1 in the units is เอ็ด when anything comes
' before it: 11 สิบเอ็ด, 101 หนึ่งร้อยเอ็ด, 1000001 หนึ่งล้านเอ็ด.
FUNCTION stSix$ (d AS STRING, more AS LONG)
    DIM r AS STRING, i AS LONG, place AS LONG, n AS LONG, before AS LONG
    before = more
    FOR i = 1 TO LEN(d)
        n = VAL(MID$(d, i, 1)): place = LEN(d) - i
        IF n > 0 THEN
            SELECT CASE place
                CASE 0
                    IF n = 1 AND before THEN r = r + "เอ็ด" ELSE r = r + stPart$("หนึ่ง|สอง|สาม|สี่|ห้า|หก|เจ็ด|แปด|เก้า", n)
                CASE 1
                    IF n = 2 THEN
                        r = r + "ยี่"
                    ELSEIF n > 2 THEN
                        r = r + stPart$("หนึ่ง|สอง|สาม|สี่|ห้า|หก|เจ็ด|แปด|เก้า", n)
                    END IF
                    r = r + "สิบ"
                CASE ELSE
                    r = r + stPart$("หนึ่ง|สอง|สาม|สี่|ห้า|หก|เจ็ด|แปด|เก้า", n) + stPart$("ร้อย|พัน|หมื่น|แสน", place - 1)
            END SELECT
            before = -1
        END IF
    NEXT
    stSix$ = r
END FUNCTION

' Part n (from 1) of a list separated by |.
FUNCTION stPart$ (list AS STRING, n AS LONG)
    DIM p AS LONG, q AS LONG, k AS LONG
    p = 1
    FOR k = 1 TO n - 1
        p = INSTR(p, list, "|") + 1
        IF p = 1 THEN stPart$ = "": EXIT FUNCTION
    NEXT
    q = INSTR(p, list, "|"): IF q = 0 THEN q = LEN(list) + 1
    stPart$ = MID$(list, p, q - p)
END FUNCTION

FUNCTION stTlv$ (id AS STRING, value AS STRING)
    stTlv$ = id + RIGHT$("0" + LTRIM$(STR$(LEN(value))), 2) + value
END FUNCTION

FUNCTION stOnlyDigits$ (text AS STRING)
    DIM r AS STRING, i AS LONG, c AS STRING
    FOR i = 1 TO LEN(text)
        c = MID$(text, i, 1)
        IF c >= "0" AND c <= "9" THEN r = r + c
    NEXT
    stOnlyDigits$ = r
END FUNCTION

FUNCTION stCount& (text AS STRING, c AS STRING)
    DIM i AS LONG, n AS LONG
    FOR i = 1 TO LEN(text)
        IF MID$(text, i, 1) = c THEN n = n + 1
    NEXT
    stCount& = n
END FUNCTION

' The digits of a phone number, with +66 / 66 in front made 0; "" when it
' has letters.
FUNCTION stPhoneDigits$ (phone AS STRING)
    DIM t AS STRING, i AS LONG, c AS STRING, d AS STRING
    t = LTRIM$(RTRIM$(ArabicDigits$(phone)))
    FOR i = 1 TO LEN(t)
        c = MID$(t, i, 1)
        IF c >= "0" AND c <= "9" THEN
            d = d + c
        ELSEIF INSTR(" -()+.", c) = 0 THEN
            stPhoneDigits$ = "": EXIT FUNCTION
        ELSEIF c = "+" AND i > 1 THEN
            stPhoneDigits$ = "": EXIT FUNCTION
        END IF
    NEXT
    IF LEFT$(t, 1) = "+" OR (LEFT$(d, 2) = "66" AND (LEN(d) = 11 OR LEN(d) = 10)) THEN
        IF LEFT$(d, 2) <> "66" THEN stPhoneDigits$ = "": EXIT FUNCTION
        d = "0" + MID$(d, 3)
    END IF
    stPhoneDigits$ = d
END FUNCTION

' Reads YYYY-MM-DD, also with a time after it ("2026-12-14 09:00"); -1 when it
' is a real date.
FUNCTION stParseDate% (iso AS STRING, y AS LONG, m AS LONG, d AS LONG)
    DIM t AS STRING, dim1 AS LONG
    stParseDate% = 0
    t = LTRIM$(RTRIM$(iso))
    IF LEN(t) < 10 THEN EXIT FUNCTION
    IF MID$(t, 5, 1) <> "-" OR MID$(t, 8, 1) <> "-" THEN EXIT FUNCTION
    IF LEN(t) > 10 AND MID$(t, 11, 1) <> " " AND MID$(t, 11, 1) <> "T" THEN EXIT FUNCTION
    IF LEN(stOnlyDigits$(LEFT$(t, 4) + MID$(t, 6, 2) + MID$(t, 9, 2))) <> 8 THEN EXIT FUNCTION
    y = VAL(LEFT$(t, 4)): m = VAL(MID$(t, 6, 2)): d = VAL(MID$(t, 9, 2))
    IF m < 1 OR m > 12 OR d < 1 THEN EXIT FUNCTION
    dim1 = VAL(stPart$("31|28|31|30|31|30|31|31|30|31|30|31", m))
    IF m = 2 AND ((y MOD 4 = 0 AND y MOD 100 <> 0) OR y MOD 400 = 0) THEN dim1 = 29
    IF d > dim1 THEN EXIT FUNCTION
    stParseDate% = -1
END FUNCTION

' 0 Sunday to 6 Saturday (Sakamoto).
FUNCTION stWeekday% (y AS LONG, m AS LONG, d AS LONG)
    DIM yy AS LONG, t AS LONG
    yy = y: IF m < 3 THEN yy = yy - 1
    t = VAL(stPart$("0|3|2|5|0|3|5|1|4|6|2|4", m))
    stWeekday% = (yy + yy \ 4 - yy \ 100 + yy \ 400 + t + d) MOD 7
END FUNCTION

' The UTF-8 character that starts at byte i.
FUNCTION stChar$ (text AS STRING, i AS LONG)
    DIM a AS LONG, n AS LONG
    a = ASC(text, i)
    IF a < &H80 THEN
        n = 1
    ELSEIF a >= &HF0 THEN
        n = 4
    ELSEIF a >= &HE0 THEN
        n = 3
    ELSEIF a >= &HC0 THEN
        n = 2
    ELSE
        n = 1
    END IF
    stChar$ = MID$(text, i, n)
END FUNCTION

' -1 when the 3-byte character at i is a Thai mark above or below the line
' (U+0E31, U+0E34 to U+0E3A, U+0E47 to U+0E4E).
FUNCTION stIsMark% (text AS STRING, i AS LONG)
    DIM b1 AS LONG, b2 AS LONG, b3 AS LONG
    stIsMark% = 0
    IF i + 2 > LEN(text) THEN EXIT FUNCTION
    b1 = ASC(text, i): b2 = ASC(text, i + 1): b3 = ASC(text, i + 2)
    IF b1 <> &HE0 THEN EXIT FUNCTION
    IF b2 = &HB8 AND (b3 = &HB1 OR (b3 >= &HB4 AND b3 <= &HBA)) THEN stIsMark% = -1
    IF b2 = &HB9 AND b3 >= &H87 AND b3 <= &H8E THEN stIsMark% = -1
END FUNCTION

' เ แ โ ใ ไ (U+0E40 to U+0E44)
FUNCTION stIsLeading% (c AS STRING)
    stIsLeading% = 0
    IF LEN(c) = 3 THEN
        IF ASC(c, 1) = &HE0 AND ASC(c, 2) = &HB9 AND ASC(c, 3) >= &H80 AND ASC(c, 3) <= &H84 THEN stIsLeading% = -1
    END IF
END FUNCTION

' ก to ฮ (U+0E01 to U+0E2E)
FUNCTION stIsConsonant% (c AS STRING)
    stIsConsonant% = 0
    IF LEN(c) = 3 THEN
        IF ASC(c, 1) = &HE0 AND ASC(c, 2) = &HB8 AND ASC(c, 3) >= &H81 AND ASC(c, 3) <= &HAE THEN stIsConsonant% = -1
    END IF
END FUNCTION

' ่ ้ ๊ ๋ (U+0E48 to U+0E4B)
FUNCTION stIsTone% (c AS STRING)
    stIsTone% = 0
    IF LEN(c) = 3 THEN
        IF ASC(c, 1) = &HE0 AND ASC(c, 2) = &HB9 AND ASC(c, 3) >= &H88 AND ASC(c, 3) <= &H8B THEN stIsTone% = -1
    END IF
END FUNCTION
