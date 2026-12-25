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
' The rest is in modules of its own, so that a program compiles only what it uses:
'   siamtext_text     letters with their marks, cleaning, keyboards, CP874
'   siamtext_words    words, line breaks, wrapping
'   siamtext_numbers  words back to numbers, English words, VAT, counting
'   siamtext_dates    dates read back, days from today, holidays, the time in words
'   siamtext_pay      PromptPay bills, reading payment codes
'   siamtext_data     provinces, postcodes, banks, account numbers
'   siamtext_sound    romanization, syllables, soundex
'
' The work of some of the functions is done in siamtext_kit, which has them under names
' for packages (stDate ...). Names that start with st are not for programs.
'===============================================================================

'$IMPORT:'siamtext_kit'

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
    IF INSTR(text, CHR$(&HE0) + CHR$(&HB9)) = 0 THEN ArabicDigits$ = text: EXIT FUNCTION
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
'   "day"      14 ธันวาคม
' A date that is not valid gives "".
FUNCTION ThaiDate$ (isoDate AS STRING, OPTIONAL style AS STRING = "long")
    ThaiDate$ = stDate$(isoDate, style)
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
    ThaiMonthName$ = stMonthName$(month, short)
END FUNCTION

' The Thai name of a day of the week, 0 Sunday to 6 Saturday: อาทิตย์ ...,
' or อา. จ. อ. พ. พฤ. ศ. ส. when short is -1.
FUNCTION ThaiWeekdayName$ (weekday AS LONG, OPTIONAL short AS LONG = 0)
    ThaiWeekdayName$ = stWeekdayName$(weekday, short)
END FUNCTION

' The day of the week of a YYYY-MM-DD date, 0 Sunday to 6 Saturday; -1 when
' the date is not valid.
FUNCTION WeekdayOf% (isoDate AS STRING)
    DIM y AS LONG, m AS LONG, d AS LONG
    IF stParseDate(isoDate, y, m, d) THEN WeekdayOf% = stWeekday(y, m, d) ELSE WeekdayOf% = -1
END FUNCTION

' 2026 is 2569 in the Buddhist era.
FUNCTION BuddhistYear& (year AS LONG)
    BuddhistYear& = stBuddhistYear&(year)
END FUNCTION

' 2569 (Buddhist era) is 2026.
FUNCTION ChristianYear& (year AS LONG)
    ChristianYear& = stChristianYear&(year)
END FUNCTION

'-------------------------------------------------------------------------------
' Thai ID and tax numbers
'-------------------------------------------------------------------------------

' -1 when id is a valid 13-digit Thai ID or tax number (its last digit is the
' check digit). Dashes and spaces are allowed: "1-1111-11111-11-9".
FUNCTION ThaiIdValid% (id AS STRING)
    DIM d AS STRING, i AS LONG, sum AS LONG
    ThaiIdValid% = 0
    d = stDashed$(id)
    IF LEN(d) <> 13 THEN EXIT FUNCTION
    FOR i = 1 TO 12
        sum = sum + (ASC(d, i) - 48) * (14 - i)
    NEXT
    IF (11 - sum MOD 11) MOD 10 = ASC(d, 13) - 48 THEN ThaiIdValid% = -1
END FUNCTION

' A 13-digit ID as it is printed on the card: 1-1111-11111-11-9. Anything
' else comes back as it was.
FUNCTION ThaiIdFormat$ (id AS STRING)
    DIM d AS STRING
    d = stDashed$(id)
    IF LEN(d) <> 13 THEN ThaiIdFormat$ = id: EXIT FUNCTION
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
    DIM t AS STRING, d AS STRING
    PromptPayPayload$ = ""
    t = ArabicDigits$(target)
    d = stPhoneDigits$(t)
    IF LEN(d) = 10 THEN
        d = stTlv$("01", "0066" + MID$(d, 2))
    ELSE
        d = stDashed$(t)
        IF LEN(d) = 15 THEN
            d = stTlv$("03", d)
        ELSEIF ThaiIdValid(d) THEN
            d = stTlv$("02", d)
        ELSE
            EXIT FUNCTION
        END IF
    END IF
    PromptPayPayload$ = stPayment$(stTlv$("29", stTlv$("00", "A000000677010111") + d), amount, "")
END FUNCTION

' The CRC-16/CCITT-FALSE of text (start FFFF, polynomial 1021), as QR
' payments use it.
FUNCTION Crc16Ccitt& (text AS STRING)
    DIM c AS LONG, i AS LONG, x AS LONG
    c = &HFFFF&
    FOR i = 1 TO LEN(text)
        ' the eight steps of a byte at once
        x = (c \ 256) XOR ASC(text, i): x = x XOR (x \ 16)
        c = ((c * 256) XOR (x * 4096) XOR (x * 32) XOR x) AND &HFFFF&
    NEXT
    Crc16Ccitt& = c
END FUNCTION

'-------------------------------------------------------------------------------
' Phone numbers
'-------------------------------------------------------------------------------

' -1 when phone is a Thai number: 10 digits for mobiles (06, 08, 09), 9 for
' fixed lines; +66 in front is allowed. Dashes, spaces and brackets too.
FUNCTION ThaiPhoneValid% (phone AS STRING)
    ThaiPhoneValid% = (stPhoneDigits$(phone) <> "")
END FUNCTION

' A Thai phone number written the usual way: 081-234-5678, 02-123-4567,
' 053-123-456. One that is not valid comes back as it was.
FUNCTION ThaiPhoneFormat$ (phone AS STRING)
    DIM d AS STRING
    d = stPhoneDigits$(phone)
    IF d = "" THEN
        ThaiPhoneFormat$ = phone
    ELSEIF MID$(d, 2, 1) = "2" THEN
        ThaiPhoneFormat$ = LEFT$(d, 2) + "-" + MID$(d, 3, 3) + "-" + RIGHT$(d, 4)
    ELSE
        ThaiPhoneFormat$ = LEFT$(d, 3) + "-" + MID$(d, 4, 3) + "-" + MID$(d, 7)
    END IF
END FUNCTION

'-------------------------------------------------------------------------------
' Thai text on screen
'-------------------------------------------------------------------------------

' The number of columns text takes on screen: vowels above and below the
' line and tone marks take none. ThaiWidth("น้ำ") is 2, LEN gives 9.
FUNCTION ThaiWidth& (text AS STRING)
    ThaiWidth& = stWidth&(text)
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
    ThaiSortKey$ = stSortKey$(text)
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
    DIM whole AS _INTEGER64
    whole = INT(n)
    stDigits$ = LTRIM$(STR$(whole))
END FUNCTION

' Digits (no leading zeros) in words; millions repeat ล้าน.
FUNCTION stWords$ (d AS STRING)
    DIM lo AS STRING, r AS STRING
    IF LEN(d) <= 6 THEN stWords$ = stSix$(d, 0): EXIT FUNCTION
    lo = RIGHT$(d, 6)
    r = stWords$(LEFT$(d, LEN(d) - 6)) + "ล้าน"
    IF lo <> "000000" THEN r = r + stSix$(lo, -1)
    stWords$ = r
END FUNCTION

' Up to six digits in words. A 1 in the units is เอ็ด when anything comes
' before it: 11 สิบเอ็ด, 101 หนึ่งร้อยเอ็ด, 1000001 หนึ่งล้านเอ็ด.
FUNCTION stSix$ (d AS STRING, more AS LONG)
    DIM r AS STRING, i AS LONG, place AS LONG, n AS LONG, before AS LONG
    before = more
    FOR i = 1 TO LEN(d)
        n = ASC(d, i) - 48: place = LEN(d) - i
        IF n > 0 THEN
            IF n = 1 AND place = 0 AND before <> 0 THEN
                r = r + "เอ็ด"
            ELSEIF n = 2 AND place = 1 THEN
                r = r + "ยี่"
            ELSEIF n > 1 OR place <> 1 THEN
                r = r + stPart$("หนึ่ง|สอง|สาม|สี่|ห้า|หก|เจ็ด|แปด|เก้า", n)
            END IF
            IF place > 0 THEN r = r + stPart$("สิบ|ร้อย|พัน|หมื่น|แสน", place)
            before = -1
        END IF
    NEXT
    stSix$ = r
END FUNCTION

' A field of a payment code: its number, the length in two digits, the value.
FUNCTION stTlv$ (id AS STRING, value AS STRING)
    stTlv$ = id + RIGHT$("0" + LTRIM$(STR$(LEN(value))), 2) + value
END FUNCTION

' The text of a payment code: account is the field that says who is paid, extra stands
' after the amount. "" when the amount is not right.
FUNCTION stPayment$ (account AS STRING, amount AS DOUBLE, extra AS STRING)
    DIM p AS STRING, baht AS DOUBLE, satang AS LONG
    stPayment$ = ""
    IF NOT stMoney(amount, baht, satang) THEN EXIT FUNCTION
    IF amount > 0 AND baht = 0 AND satang = 0 THEN EXIT FUNCTION
    IF baht >= 10000000000# THEN EXIT FUNCTION ' the field of the amount has 13 characters
    p = stTlv$("00", "01")
    IF amount > 0 THEN p = p + stTlv$("01", "12") ELSE p = p + stTlv$("01", "11")
    p = p + account + stTlv$("58", "TH") + stTlv$("53", "764")
    IF amount > 0 THEN p = p + stTlv$("54", stDigits$(baht) + "." + RIGHT$("0" + stDigits$(satang), 2))
    p = p + extra + "6304"
    stPayment$ = p + RIGHT$("000" + HEX$(Crc16Ccitt&(p)), 4)
END FUNCTION

' The digits of text.
FUNCTION stOnlyDigits$ (text AS STRING)
    DIM r AS STRING, i AS LONG, a AS LONG
    FOR i = 1 TO LEN(text)
        a = ASC(text, i)
        IF a >= 48 AND a <= 57 THEN r = r + CHR$(a)
    NEXT
    stOnlyDigits$ = r
END FUNCTION

' The digits of a number that is written with dashes and spaces, "" when text has
' anything else in it.
FUNCTION stDashed$ (text AS STRING)
    DIM r AS STRING, i AS LONG, a AS LONG
    FOR i = 1 TO LEN(text)
        a = ASC(text, i)
        IF a >= 48 AND a <= 57 THEN
            r = r + CHR$(a)
        ELSEIF a <> 45 AND a <> 32 THEN
            stDashed$ = "": EXIT FUNCTION
        END IF
    NEXT
    stDashed$ = r
END FUNCTION

' The 9 or 10 digits of a Thai phone number, with +66 or 66 in front made 0; "" when it
' is not one.
FUNCTION stPhoneDigits$ (phone AS STRING)
    DIM t AS STRING, i AS LONG, a AS LONG, d AS STRING, size AS LONG
    stPhoneDigits$ = ""
    t = LTRIM$(RTRIM$(ArabicDigits$(phone)))
    FOR i = 1 TO LEN(t)
        a = ASC(t, i)
        IF a >= 48 AND a <= 57 THEN
            d = d + CHR$(a)
        ELSEIF INSTR(" -().", CHR$(a)) = 0 AND NOT (a = 43 AND i = 1) THEN
            EXIT FUNCTION
        END IF
    NEXT
    IF LEFT$(t, 1) = "+" OR (LEFT$(d, 2) = "66" AND (LEN(d) = 11 OR LEN(d) = 10)) THEN
        IF LEFT$(d, 2) <> "66" THEN EXIT FUNCTION
        d = "0" + MID$(d, 3)
    END IF
    size = 9 ' fixed lines
    SELECT CASE LEFT$(d, 2)
        CASE "06", "08", "09": size = 10
        CASE "00", "01": EXIT FUNCTION ' no area code 0 or 1
    END SELECT
    IF LEN(d) = size AND LEFT$(d, 1) = "0" THEN stPhoneDigits$ = d
END FUNCTION
