' Text that is not whole UTF-8 (cut in the middle of a character, bytes in the wrong
' place): every function takes it, and a line end behind a cut character stays one.
'$IMPORT:'siamtext_text'
'$IMPORT:'siamtext_words'
'$IMPORT:'siamtext_sound'
'$IMPORT:'siamtext_pay'
$CONSOLE:ONLY
REDIM p(1 TO 1) AS STRING, places(1 TO 1) AS LONG
DIM t AS STRING, e AS STRING, i AS LONG, j AS LONG, k AS LONG, n AS LONG, bad AS LONG
' the line end is not lost in the character before it
t = "กา" + CHR$(&HE0) + CHR$(10) + "ab": e = ThaiWrap(t, 20, "|")
PRINT LEN(e); INSTR(e, "|"); INSTR(e, CHR$(10))
t = "กา" + CHR$(&HE0) + CHR$(&HB8) + CHR$(13) + CHR$(10) + "ab": e = ThaiWrap(t, 20, "|")
PRINT LEN(e); INSTR(e, "|"); INSTR(e, CHR$(13))

' every start and end of a text, and the same with a byte changed
FOR k = 0 TO 2
    t = "เรียนที่น้ำ a€😀 ก็ ฯลฯ ๑๒"
    IF k = 1 THEN MID$(t, 7, 1) = CHR$(&HFF)
    IF k = 2 THEN MID$(t, 20, 1) = CHR$(&H80)
    FOR i = 1 TO LEN(t)
        FOR j = 0 TO LEN(t) - i + 1 STEP 3
            e = MID$(t, i, j)
            n = ThaiWords(e, p(), -1): GOSUB joined
            n = ThaiClusters(e, p()): GOSUB joined
            n = ThaiBreaks(e, places())
            IF n > 0 THEN IF places(n) <> LEN(e) THEN bad = bad + 1
            IF ThaiLeft(e, 3) + ThaiMid(e, 4) <> e THEN bad = bad + 1
            IF LEN(ThaiSortKey(e)) < LEN(e) THEN bad = bad + 1
            e = ThaiClean(e) + ThaiRomanize(e) + ThaiSoundex(e) + ThaiToCp874(e) + ThaiCut(e, 2) + PromptPayField(e, "kind")
        NEXT
    NEXT
NEXT
PRINT "wrong:"; bad
SYSTEM

joined:
r$ = ""
FOR q& = 1 TO n: r$ = r$ + p(q&): NEXT
IF r$ <> e THEN bad = bad + 1
RETURN
