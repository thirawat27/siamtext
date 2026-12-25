'===============================================================================
' siamtext_clean
'===============================================================================
' ThaiClean, and small helpers that several modules of siamtext use. Programs import
' siamtext_text, which brings it. siamtext_numbers, siamtext_dates, siamtext_data and
' siamtext_sound clean what they read and need no more of siamtext_text than this.
'
' Names that start with st are the module's own and may change.
'===============================================================================

'$IMPORT:'siamtext_kit'

' Text as it should be typed, for storing and comparing: marks in the right
' order (vowel, then tone), a mark typed twice only once, ํ and า as ำ, เเ as แ, and
' no zero-width characters. What is right already stays as it is.
FUNCTION ThaiClean$ (text AS STRING)
    DIM r AS STRING, i AS LONG, c AS STRING, vowels AS STRING, tones AS STRING, ring AS STRING
    DIM last AS STRING, nx AS STRING, isBase AS LONG, k AS LONG
    IF stIsClean(text) THEN ThaiClean$ = text: EXIT FUNCTION
    i = 1
    DO WHILE i <= LEN(text)
        c = stChar$(text, i): i = i + LEN(c)
        SELECT CASE c
            CASE CHR$(&HE2) + CHR$(&H80) + CHR$(&H8B), CHR$(&HE2) + CHR$(&H81) + CHR$(&HA0), CHR$(&HEF) + CHR$(&HBB) + CHR$(&HBF), CHR$(&HC2) + CHR$(&HAD)
                _CONTINUE ' zero-width space, word joiner, byte order mark, soft hyphen
            CASE CHR$(&HE2) + CHR$(&H80) + CHR$(&H8C), CHR$(&HE2) + CHR$(&H80) + CHR$(&H8D)
                ' the joiners mean something in other scripts and in emoji
                nx = "": IF i <= LEN(text) THEN nx = stChar$(text, i)
                IF stThai(last, 1) > 0 OR stThai(nx, 1) > 0 THEN _CONTINUE
        END SELECT
        k = stThai(c, 1)
        IF isBase THEN
            ' the marks of one letter are collected, then written in order
            IF k >= 72 AND k <= 76 THEN
                IF INSTR(tones, c) = 0 THEN tones = tones + c
                _CONTINUE
            ELSEIF k = 77 THEN
                ring = c: _CONTINUE
            ELSEIF stMarkAt(c, 1) THEN
                IF INSTR(vowels, c) = 0 THEN vowels = vowels + c
                _CONTINUE
            ELSEIF k = 51 OR (k = 50 AND ring <> "") THEN
                ' marks typed after ำ belong before it
                DO WHILE i <= LEN(text)
                    nx = stChar$(text, i)
                    k = stThai(nx, 1)
                    IF k >= 72 AND k <= 75 THEN
                        IF INSTR(tones, nx) = 0 THEN tones = tones + nx
                    ELSEIF k <> 51 AND k <> 77 THEN
                        EXIT DO
                    END IF
                    i = i + LEN(nx)
                LOOP
                r = r + vowels + tones + "ำ"
                vowels = "": tones = "": ring = "": isBase = 0: last = "ำ"
                _CONTINUE
            END IF
        END IF
        r = r + vowels + ring + tones
        vowels = "": tones = "": ring = ""
        IF c = "เ" AND last = "เ" THEN
            r = LEFT$(r, LEN(r) - 3): c = "แ"
        END IF
        r = r + c
        last = c
        isBase = (k >= 1 AND k <= 46)
    LOOP
    ThaiClean$ = r + vowels + ring + tones
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' -1 when ThaiClean has nothing to do. Most text is right already, and this is much
' faster; when it is in doubt it says 0.
FUNCTION stIsClean% (text AS STRING)
    DIM i AS LONG, a AS LONG, k AS LONG, before AS LONG, marks AS LONG
    stIsClean% = 0
    IF INSTR(text, CHR$(&HE2) + CHR$(&H80) + CHR$(&H8B)) OR INSTR(text, CHR$(&HE2) + CHR$(&H80) + CHR$(&H8C)) THEN EXIT FUNCTION
    IF INSTR(text, CHR$(&HE2) + CHR$(&H80) + CHR$(&H8D)) OR INSTR(text, CHR$(&HE2) + CHR$(&H81) + CHR$(&HA0)) THEN EXIT FUNCTION
    IF INSTR(text, CHR$(&HEF) + CHR$(&HBB) + CHR$(&HBF)) OR INSTR(text, CHR$(&HC2) + CHR$(&HAD)) THEN EXIT FUNCTION
    i = 1
    DO WHILE i <= LEN(text)
        a = ASC(text, i): k = 0
        IF a = &HE0 THEN k = stThai(text, i)
        SELECT CASE k
            CASE 77: EXIT FUNCTION ' ํ
            CASE 49, 52 TO 58, 71, 78 ' a vowel: the first mark of its letter
                IF marks THEN EXIT FUNCTION
                marks = 1
            CASE 72 TO 76 ' a tone mark or ์: alone, or after one vowel
                IF marks > 1 OR before = 51 THEN EXIT FUNCTION
                marks = 2
            CASE 51, 64 ' ำำ, เเ
                IF before = k THEN EXIT FUNCTION
                marks = 0
            CASE ELSE: marks = 0
        END SELECT
        before = k
        IF a < &HC0 THEN
            i = i + 1
        ELSEIF a >= &HF0 THEN
            i = i + 4
        ELSEIF a >= &HE0 THEN
            i = i + 3
        ELSE
            i = i + 2
        END IF
    LOOP
    stIsClean% = -1
END FUNCTION

' The UTF-8 character that starts at byte i.
FUNCTION stChar$ (text AS STRING, i AS LONG)
    DIM a AS LONG, n AS LONG
    a = ASC(text, i): n = 1
    IF a >= &HF0 THEN
        n = 4
    ELSEIF a >= &HE0 THEN
        n = 3
    ELSEIF a >= &HC0 THEN
        n = 2
    END IF
    stChar$ = MID$(text, i, n)
END FUNCTION

' How many times the character c is in text.
FUNCTION stCount& (text AS STRING, c AS STRING)
    DIM i AS LONG, n AS LONG
    FOR i = 1 TO LEN(text)
        IF MID$(text, i, 1) = c THEN n = n + 1
    NEXT
    stCount& = n
END FUNCTION

' text without the character (or word) what.
FUNCTION stWithout$ (text AS STRING, what AS STRING)
    DIM r AS STRING, p AS LONG, from AS LONG
    p = INSTR(text, what)
    IF p = 0 THEN stWithout$ = text: EXIT FUNCTION
    from = 1
    DO WHILE p > 0
        r = r + MID$(text, from, p - from)
        from = p + LEN(what)
        p = INSTR(from, text, what)
    LOOP
    stWithout$ = r + MID$(text, from)
END FUNCTION

' The row of a list ";key|...;key|...;" that starts with key, "" when none does.
FUNCTION stRow$ (list AS STRING, key AS STRING)
    DIM p AS LONG
    p = INSTR(list, ";" + key + "|")
    IF p = 0 THEN stRow$ = "" ELSE stRow$ = MID$(list, p + 1, INSTR(p + 1, list, ";") - p - 1)
END FUNCTION
