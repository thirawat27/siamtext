'===============================================================================
' siamtext_kit ('$IMPORT:'siamtext_kit')
'===============================================================================
' Nine functions of siamtext under names that no program uses: stDate is ThaiDate,
' stMonthName is ThaiMonthName, and so on. For packages: a program that imports a
' package gets the names of everything the package imports, so a package that
' imported siamtext would take BahtText or TodayIso away from programs that have a
' function of that name. Programs import siamtext.
'
'   stDate stMonthName stWeekdayName stBuddhistYear stChristianYear
'   stWidth stMarkAt stNextCluster stSortKey
'
' These nine are stable: names, arguments and results stay as they are. The rest is
' the module's own and may change. Written in QBNex BASIC only; it imports nothing.
'===============================================================================

' What stands at each byte of the text stDecode was given last.
REDIM SHARED stCode(1 TO 256) AS _BYTE
' What stLetter found: which marks (1 ั, 2 ี, 4 ื, 8 ็), the last mark, and the furthest
' place anything was looked at.
DIM SHARED stMarks AS LONG, stLast AS LONG, stSeen AS LONG

' A date written the Thai way, with the Buddhist-era year. date is
' YYYY-MM-DD (Christian era), such as "2026-12-14". style:
'   "long"     14 ธันวาคม 2569 (the default)
'   "full"     วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569
'   "short"    14 ธ.ค. 69
'   "numeric"  14/12/2569
'   "day"      14 ธันวาคม
' A date that is not valid gives "".
FUNCTION stDate$ (isoDate AS STRING, OPTIONAL style AS STRING = "long")
    DIM y AS LONG, m AS LONG, d AS LONG, be AS STRING
    IF NOT stParseDate(isoDate, y, m, d) THEN stDate$ = "": EXIT FUNCTION
    be = LTRIM$(STR$(y + 543))
    SELECT CASE LCASE$(style)
        CASE "full"
            stDate$ = "วัน" + stWeekdayName$(stWeekday(y, m, d)) + "ที่ " + LTRIM$(STR$(d)) + " " + stMonthName$(m) + " พ.ศ. " + be
        CASE "short"
            stDate$ = LTRIM$(STR$(d)) + " " + stMonthName$(m, -1) + " " + RIGHT$(be, 2)
        CASE "numeric"
            stDate$ = RIGHT$("0" + LTRIM$(STR$(d)), 2) + "/" + RIGHT$("0" + LTRIM$(STR$(m)), 2) + "/" + be
        CASE "day"
            stDate$ = LTRIM$(STR$(d)) + " " + stMonthName$(m)
        CASE ELSE
            stDate$ = LTRIM$(STR$(d)) + " " + stMonthName$(m) + " " + be
    END SELECT
END FUNCTION

' The Thai name of month 1 to 12: มกราคม, or ม.ค. when short is -1.
FUNCTION stMonthName$ (month AS LONG, OPTIONAL short AS LONG = 0)
    DIM names AS STRING
    IF month < 1 OR month > 12 THEN stMonthName$ = "": EXIT FUNCTION
    IF short THEN
        names = "ม.ค.|ก.พ.|มี.ค.|เม.ย.|พ.ค.|มิ.ย.|ก.ค.|ส.ค.|ก.ย.|ต.ค.|พ.ย.|ธ.ค."
    ELSE
        names = "มกราคม|กุมภาพันธ์|มีนาคม|เมษายน|พฤษภาคม|มิถุนายน|กรกฎาคม|สิงหาคม|กันยายน|ตุลาคม|พฤศจิกายน|ธันวาคม"
    END IF
    stMonthName$ = stPart$(names, month)
END FUNCTION

' The Thai name of a day of the week, 0 Sunday to 6 Saturday: อาทิตย์ ...,
' or อา. จ. อ. พ. พฤ. ศ. ส. when short is -1.
FUNCTION stWeekdayName$ (weekday AS LONG, OPTIONAL short AS LONG = 0)
    IF weekday < 0 OR weekday > 6 THEN stWeekdayName$ = "": EXIT FUNCTION
    IF short THEN stWeekdayName$ = stPart$("อา.|จ.|อ.|พ.|พฤ.|ศ.|ส.", weekday + 1): EXIT FUNCTION
    stWeekdayName$ = stPart$("อาทิตย์|จันทร์|อังคาร|พุธ|พฤหัสบดี|ศุกร์|เสาร์", weekday + 1)
END FUNCTION

' 2026 is 2569 in the Buddhist era.
FUNCTION stBuddhistYear& (year AS LONG)
    stBuddhistYear& = year + 543
END FUNCTION

' 2569 (Buddhist era) is 2026.
FUNCTION stChristianYear& (year AS LONG)
    stChristianYear& = year - 543
END FUNCTION

' The number of columns text takes on screen: vowels above and below the
' line and tone marks take none. stWidth("น้ำ") is 2, LEN gives 9.
FUNCTION stWidth& (text AS STRING)
    DIM i AS LONG, n AS LONG, a AS LONG, b AS LONG
    i = 1
    DO WHILE i <= LEN(text)
        a = ASC(text, i)
        IF a < &H80 THEN
            n = n + 1: i = i + 1
        ELSEIF a >= &HF0 THEN
            n = n + 1: i = i + 4
        ELSEIF a >= &HE0 THEN
            IF a = &HE0 AND i + 2 <= LEN(text) THEN
                ' stMarkAt, written out here: screens ask for widths in every frame
                a = ASC(text, i + 1): b = ASC(text, i + 2)
                IF a = &HB8 THEN
                    IF b = &HB1 OR (b >= &HB4 AND b <= &HBA) THEN n = n - 1
                ELSEIF a = &HB9 THEN
                    IF b >= &H87 AND b <= &H8E THEN n = n - 1
                END IF
            END IF
            n = n + 1: i = i + 3
        ELSEIF a >= &HC0 THEN
            n = n + 1: i = i + 2
        ELSE
            i = i + 1 ' a byte that does not start a character
        END IF
    LOOP
    stWidth& = n
END FUNCTION

' -1 when the character at byte at stands above or below the letter before it, so
' that it takes no room of its own.
FUNCTION stMarkAt% (text AS STRING, at AS LONG)
    SELECT CASE stThai(text, at)
        CASE 49, 52 TO 58, 71 TO 78: stMarkAt% = -1
        CASE ELSE: stMarkAt% = 0
    END SELECT
END FUNCTION

' The byte after the character cluster at byte at, the letters that belong together
' as in เรีย: the places where a word that is too long for a line may be cut.
FUNCTION stNextCluster& (text AS STRING, at AS LONG)
    DIM p AS LONG, size AS LONG
    IF at > LEN(text) THEN stNextCluster& = LEN(text) + 1: EXIT FUNCTION
    IF at < 1 THEN stNextCluster& = 1: EXIT FUNCTION
    size = 16
    DO ' a few letters are enough, but for very strange texts
        size = size * 4
        stDecode text, at, size
        stSeen = 0: p = at + stCluster&(1) - 1
    LOOP WHILE stSeen > size AND at + size <= LEN(text)
    IF p > LEN(text) THEN p = LEN(text) + 1
    stNextCluster& = p
END FUNCTION

' A key that sorts Thai words in dictionary order when keys are compared
' with < and >: the vowels written before a consonant (เ แ โ ใ ไ) go after it,
' and tone marks count only when the rest is equal.
FUNCTION stSortKey$ (text AS STRING)
    DIM stem AS STRING, tones AS STRING, size AS LONG, i AS LONG, from AS LONG, count AS LONG, a AS LONG
    size = LEN(text): i = 1: from = 1
    tones = STRING$(size, 48) ' a 0 for every character but the tone marks
    DO WHILE i <= size
        a = ASC(text, i)
        IF a < &H80 THEN
            i = i + 1
        ELSEIF a = &HE0 AND i + 2 <= size THEN
            IF ASC(text, i + 1) = &HB9 THEN
                a = ASC(text, i + 2)
                IF a >= &H88 AND a <= &H8B THEN
                    stem = stem + MID$(text, from, i - from)
                    MID$(tones, count + 1, 3) = MID$(text, i, 3)
                    count = count + 3: i = i + 3: from = i: _CONTINUE
                ELSEIF a >= &H80 AND a <= &H84 THEN
                    a = stThai(text, i + 3)
                    IF a >= 1 AND a <= 46 THEN
                        stem = stem + MID$(text, from, i - from) + MID$(text, i + 3, 3) + MID$(text, i, 3)
                        count = count + 2: i = i + 6: from = i: _CONTINUE
                    END IF
                END IF
            END IF
            i = i + 3
        ELSEIF a >= &HF0 THEN
            i = i + 4
        ELSEIF a >= &HE0 THEN
            i = i + 3
        ELSEIF a >= &HC0 THEN
            i = i + 2
        ELSE
            i = i + 1
        END IF
        count = count + 1
    LOOP
    stSortKey$ = stem + MID$(text, from) + CHR$(1) + LEFT$(tones, count)
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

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

' Reads YYYY-MM-DD, also with a time after it ("2026-12-14 09:00"); -1 when it
' is a real date.
FUNCTION stParseDate% (iso AS STRING, y AS LONG, m AS LONG, d AS LONG)
    DIM t AS STRING, i AS LONG, a AS LONG, n AS LONG, days AS LONG
    stParseDate% = 0
    t = LTRIM$(RTRIM$(iso))
    IF LEN(t) < 10 THEN EXIT FUNCTION
    FOR i = 1 TO 10
        a = ASC(t, i)
        IF i = 5 OR i = 8 THEN
            IF a <> 45 THEN EXIT FUNCTION
        ELSE
            IF a < 48 OR a > 57 THEN EXIT FUNCTION
            n = n * 10 + a - 48
        END IF
    NEXT
    IF LEN(t) > 10 THEN
        IF ASC(t, 11) <> 32 AND ASC(t, 11) <> 84 THEN EXIT FUNCTION
    END IF
    y = n \ 10000: m = n \ 100 MOD 100: d = n MOD 100
    IF m < 1 OR m > 12 OR d < 1 THEN EXIT FUNCTION
    days = ASC("303232332323", m) - 20 ' 28 and the digit
    IF m = 2 AND ((y MOD 4 = 0 AND y MOD 100 <> 0) OR y MOD 400 = 0) THEN days = 29
    IF d <= days THEN stParseDate% = -1
END FUNCTION

' 0 Sunday to 6 Saturday (Sakamoto).
FUNCTION stWeekday% (y AS LONG, m AS LONG, d AS LONG)
    DIM yy AS LONG
    yy = y: IF m < 3 THEN yy = yy - 1
    stWeekday% = (yy + yy \ 4 - yy \ 100 + yy \ 400 + ASC("032503514624", m) - 48 + d) MOD 7
END FUNCTION

' The Thai character at byte i as its place in the Unicode block, U+0E01 is 1; 0 for
' anything else. 1 to 46 are the consonants, 64 to 68 เ แ โ ใ ไ, 72 to 75 the tone
' marks; 49, 52 to 58 and 71 to 78 stand above or below the line.
FUNCTION stThai% (text AS STRING, i AS LONG)
    DIM b AS LONG, c AS LONG
    stThai% = 0
    IF i < 1 OR i + 2 > LEN(text) THEN EXIT FUNCTION
    IF ASC(text, i) <> &HE0 THEN EXIT FUNCTION
    b = ASC(text, i + 2)
    IF b < &H80 OR b >= &HC0 THEN EXIT FUNCTION
    IF ASC(text, i + 1) = &HB8 THEN c = b - &H80 ELSE IF ASC(text, i + 1) = &HB9 THEN c = b - &H40
    IF c <= 58 OR (c >= 63 AND c <= 91) THEN stThai% = c
END FUNCTION

' Looks at size bytes of text from byte at on, and writes what is there into stCode(1),
' (2) ...: the number of a Thai character (see stThai) at its first byte, -2, -3 or -4 for
' another character of so many bytes, 0 for a character of one byte and after the end, -1
' for a byte that does not start a character. Going through these numbers is much faster
' than going through the text.
SUB stDecode (text AS STRING, at AS LONG, size AS LONG)
    DIM p AS LONG, k AS LONG, n AS LONG, a AS LONG, b AS LONG, c AS LONG
    n = LEN(text) - at + 1: IF n > size THEN n = size
    IF n + 8 > UBOUND(stCode) THEN REDIM stCode(1 TO n + n \ 4 + 8) AS _BYTE
    p = at: k = 1
    DO WHILE k <= n
        a = ASC(text, p): c = 0
        IF a >= &HE0 THEN
            IF a >= &HF0 THEN c = -4 ELSE c = -3
            IF a = &HE0 AND p + 2 <= LEN(text) THEN
                a = ASC(text, p + 1): b = ASC(text, p + 2)
                IF a = &HB8 THEN
                    IF (b > &H80 AND b <= &HBA) OR b = &HBF THEN c = b - &H80
                ELSEIF a = &HB9 THEN
                    IF b >= &H80 AND b <= &H9B THEN c = b - &H40
                END IF
                IF c > 0 THEN
                    stCode(k) = c: stCode(k + 1) = -1: stCode(k + 2) = -1
                    k = k + 3: p = p + 3: _CONTINUE
                END IF
            END IF
        ELSEIF a >= &HC0 THEN
            c = -2
        ELSEIF a >= &H80 THEN
            c = -1
        END IF
        stCode(k) = c: k = k + 1: p = p + 1
    LOOP
    FOR k = n + 1 TO n + 8: stCode(k) = 0: NEXT
END SUB

' The place after the letter at place p of stCode and its marks.
FUNCTION stLetter& (p AS LONG)
    DIM i AS LONG, c AS LONG
    i = p + 1: c = stCode(p)
    IF c > 0 THEN i = p + 3 ELSE IF c < 0 THEN i = p - c
    stMarks = 0: stLast = 0
    DO
        c = stCode(i)
        SELECT CASE c
            CASE 1 TO 48, 50, 51: EXIT DO
            CASE -1: i = i - 2: c = 0 ' a byte that does not start a character
            CASE 49: stMarks = stMarks OR 1
            CASE 53: stMarks = stMarks OR 2
            CASE 55: stMarks = stMarks OR 4
            CASE 71: stMarks = stMarks OR 8
            CASE 52 TO 58, 72 TO 78
            CASE ELSE: EXIT DO
        END SELECT
        stLast = c: i = i + 3
    LOOP
    IF i > stSeen THEN stSeen = i
    stLetter& = i
END FUNCTION

' The place after the character cluster at place at of stCode.
FUNCTION stCluster& (at AS LONG)
    DIM p AS LONG, q AS LONG, c AS LONG, lead AS LONG, first AS LONG, io AS LONG
    p = at: c = stCode(p) ' c is always what stands at p
    IF c >= 64 AND c <= 68 AND stCode(p + 3) >= 1 AND stCode(p + 3) <= 46 THEN lead = c: p = p + 3: c = stCode(p) ' เ แ โ ใ ไ
    first = c
    p = stLetter&(p): c = stCode(p)
    IF first < 1 OR first > 46 THEN stCluster& = p: EXIT FUNCTION
    IF lead = 64 THEN
        IF p = at + 6 AND c >= 1 AND c <= 46 THEN
            ' เปลี่ยน, เครื่อง: the second consonant has the mark
            q = p: p = stLetter&(p): c = stCode(p)
        END IF
        io = (c = 34 AND (stMarks AND 2) <> 0) OR (c = 45 AND (stMarks AND 4) <> 0) ' เ-ีย, เ-ือ
        IF q > 0 AND NOT io THEN p = q: c = stCode(p): stMarks = 0
    END IF
    IF io THEN
        p = stLetter&(p): c = stCode(p)
    ELSEIF (stMarks AND 5) <> 0 OR ((stMarks AND 8) <> 0 AND (lead <> 0 OR first <> 1)) THEN
        ' these vowels always have a consonant after them, but for ก็
        IF c >= 1 AND c <= 46 THEN p = stLetter&(p): c = stCode(p)
    END IF
    DO WHILE c = 48 OR c = 50 OR c = 51 OR c = 69 ' ะ า ำ ๅ
        p = stLetter&(p): c = stCode(p)
    LOOP
    ' silent letters: น์, ทร์, ธุ์
    DO WHILE c >= 1 AND c <= 46
        q = p: p = stLetter&(p): c = stCode(p)
        IF stLast <> 76 AND p = q + 3 AND c >= 1 AND c <= 46 THEN p = stLetter&(p): c = stCode(p)
        IF stLast <> 76 THEN p = q: EXIT DO
    LOOP
    stCluster& = p
END FUNCTION

' The byte after count letters from byte at on, each with the marks above and below it.
FUNCTION stNextLetters& (text AS STRING, at AS LONG, count AS LONG)
    DIM p AS LONG, n AS LONG, a AS LONG, b AS LONG, size AS LONG, mark AS LONG
    p = at: size = LEN(text)
    DO WHILE p <= size
        a = ASC(text, p): mark = 0
        IF a = &HE0 AND p + 2 <= size THEN
            b = ASC(text, p + 2)
            IF ASC(text, p + 1) = &HB8 THEN
                mark = (b = &HB1 OR (b >= &HB4 AND b <= &HBA))
            ELSEIF ASC(text, p + 1) = &HB9 THEN
                mark = (b >= &H87 AND b <= &H8E)
            END IF
        ELSEIF a >= &H80 AND a < &HC0 THEN
            mark = -1 ' a byte that does not start a character stays with the letter before it
        END IF
        IF mark = 0 OR p = at THEN
            IF n = count THEN EXIT DO
            n = n + 1
        END IF
        IF a < &HC0 THEN
            p = p + 1
        ELSEIF a >= &HF0 THEN
            p = p + 4
        ELSEIF a >= &HE0 THEN
            p = p + 3
        ELSE
            p = p + 2
        END IF
    LOOP
    IF p > size + 1 THEN p = size + 1
    stNextLetters& = p
END FUNCTION
