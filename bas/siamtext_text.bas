'===============================================================================
' siamtext_text ('$IMPORT:'siamtext_text')
'===============================================================================
' Thai text letter by letter, cleaning, keyboards and old encodings:
'
'   PRINT ThaiLength("ที่นี่")                 2
'   PRINT ThaiClean(text), ThaiCut(text, 18)
'   PRINT ThaiFromKeys("l;ylfu")            สวัสดี
'
' ThaiLength, ThaiLeft, ThaiRight, ThaiMid, ThaiCut, HasThai, ThaiMarkAt, ThaiNextLetter,
' ThaiNextCluster, ThaiClusters, ThaiClean, ThaiFromKeys, ThaiToKeys, ThaiToCp874,
' ThaiFromCp874. ThaiClean is in siamtext_clean, which this module brings.
'
' Names that start with st are the module's own and may change.
'===============================================================================

'$IMPORT:'siamtext_clean'

'-------------------------------------------------------------------------------
' Letters with their marks
'-------------------------------------------------------------------------------

' The number of letters text has, where a letter comes with the vowels and tone
' marks above and below it: ThaiLength("ที่นี่") is 2. ThaiLeft, ThaiRight and ThaiMid
' count the same way.
FUNCTION ThaiLength& (text AS STRING)
    DIM n AS LONG
    IF text = "" THEN ThaiLength& = 0: EXIT FUNCTION
    n = stWidth&(text)
    ' a mark or a broken byte at the start has no letter before it: it counts itself
    IF stMarkAt%(text, 1) OR (ASC(text, 1) >= &H80 AND ASC(text, 1) < &HC0) THEN n = n + 1
    ThaiLength& = n
END FUNCTION

' The first letters of text; a tone mark is never cut from its letter.
FUNCTION ThaiLeft$ (text AS STRING, count AS LONG)
    ThaiLeft$ = ThaiMid$(text, 1, count)
END FUNCTION

' The last letters of text.
FUNCTION ThaiRight$ (text AS STRING, count AS LONG)
    DIM n AS LONG
    IF count < 1 THEN ThaiRight$ = "": EXIT FUNCTION
    n = ThaiLength&(text)
    IF count >= n THEN ThaiRight$ = text ELSE ThaiRight$ = ThaiMid$(text, n - count + 1)
END FUNCTION

' count letters of text from letter start on (from 1), all of the rest when count
' is left out.
FUNCTION ThaiMid$ (text AS STRING, start AS LONG, OPTIONAL count AS LONG = 2147483647)
    DIM p AS LONG
    ThaiMid$ = ""
    IF count < 1 THEN EXIT FUNCTION
    p = 1: IF start > 1 THEN p = stNextLetters&(text, 1, start - 1)
    ThaiMid$ = MID$(text, p, stNextLetters&(text, p, count) - p)
END FUNCTION

' The start of text that is at most columns wide on screen (ThaiWidth), for a cell
' of a table. Never cuts a character or takes a mark from its letter.
FUNCTION ThaiCut$ (text AS STRING, columns AS LONG)
    IF LEN(text) <= columns THEN ThaiCut$ = text ELSE ThaiCut$ = ThaiMid$(text, 1, columns)
END FUNCTION

' -1 when text has a Thai character in it.
FUNCTION HasThai% (text AS STRING)
    DIM i AS LONG, a AS LONG
    HasThai% = 0
    IF INSTR(text, CHR$(&HE0)) = 0 THEN EXIT FUNCTION
    i = 1
    DO WHILE i <= LEN(text)
        a = ASC(text, i)
        IF a < &HC0 THEN
            i = i + 1
        ELSEIF a = &HE0 THEN
            IF stThai%(text, i) > 0 THEN HasThai% = -1: EXIT FUNCTION
            i = i + 3
        ELSEIF a >= &HF0 THEN
            i = i + 4
        ELSEIF a > &HE0 THEN
            i = i + 3
        ELSE
            i = i + 2
        END IF
    LOOP
END FUNCTION

' For programs that go through text themselves, to draw or to measure it. at is the
' byte where a character starts.
'
' -1 when the character at byte at stands above or below the letter before it, so
' that it takes no room of its own.
FUNCTION ThaiMarkAt% (text AS STRING, at AS LONG)
    ThaiMarkAt% = stMarkAt%(text, at)
END FUNCTION

' The byte after the letter at byte at and all its marks: the place of the next
' letter, LEN(text) + 1 after the last. For a caret, or to draw letter by letter.
FUNCTION ThaiNextLetter& (text AS STRING, at AS LONG)
    IF at > LEN(text) THEN
        ThaiNextLetter& = LEN(text) + 1
    ELSEIF at < 1 THEN
        ThaiNextLetter& = 1
    ELSE
        ThaiNextLetter& = stNextLetters&(text, at, 1)
    END IF
END FUNCTION

' The same for a character cluster (see ThaiClusters): the places where a word that
' is too long for a line may be cut.
FUNCTION ThaiNextCluster& (text AS STRING, at AS LONG)
    ThaiNextCluster& = stNextCluster&(text, at)
END FUNCTION

' Splits text into the smallest groups of Thai characters that belong together
' (character clusters): เ-ร-ี-ย-น of เรียน is one. parts() is made anew, from 1; the
' result is how many there are. The parts one after another are text again.
FUNCTION ThaiClusters& (text AS STRING, parts() AS STRING)
    DIM i AS LONG, e AS LONG, n AS LONG
    REDIM parts(1 TO 16) AS STRING
    stDecode text, 1, LEN(text)
    i = 1
    DO WHILE i <= LEN(text)
        e = stCluster&(i)
        n = n + 1
        IF n > UBOUND(parts) THEN REDIM _PRESERVE parts(1 TO n * 2) AS STRING
        parts(n) = MID$(text, i, e - i)
        i = e
    LOOP
    IF n > 0 THEN REDIM _PRESERVE parts(1 TO n) AS STRING ELSE REDIM parts(1 TO 1) AS STRING
    ThaiClusters& = n
END FUNCTION

'-------------------------------------------------------------------------------
' Cleaning, keyboards, old encodings
'-------------------------------------------------------------------------------

' Thai typed while the keyboard was set to English, as Thai: "l;ylfu" is สวัสดี.
' For the Kedmanee layout, the one Windows and phones call Thai, and a US keyboard.
FUNCTION ThaiFromKeys$ (text AS STRING)
    DIM r AS STRING, i AS LONG, p AS LONG, c AS STRING, en AS STRING, th AS STRING
    en = stKeysEnglish$: th = stKeysThai$
    FOR i = 1 TO LEN(text)
        c = MID$(text, i, 1)
        p = INSTR(en, c)
        IF p > 0 THEN r = r + stPart$(th, p) ELSE r = r + c
    NEXT
    ThaiFromKeys$ = r
END FUNCTION

' English typed while the keyboard was set to Thai, as English: "้ำสสน" is hello.
FUNCTION ThaiToKeys$ (text AS STRING)
    DIM r AS STRING, i AS LONG, p AS LONG, c AS STRING, en AS STRING, th AS STRING, k AS LONG, n AS LONG
    en = stKeysEnglish$: th = "|" + stKeysThai$ + "|"
    i = 1
    DO WHILE i <= LEN(text)
        c = stChar$(text, i): i = i + LEN(c)
        p = 0: IF c <> "|" THEN p = INSTR(th, "|" + c + "|")
        IF p = 0 THEN r = r + c: _CONTINUE
        n = 1
        FOR k = 1 TO p - 1
            IF ASC(th, k) = 124 THEN n = n + 1
        NEXT
        r = r + MID$(en, n, 1)
    LOOP
    ThaiToKeys$ = r
END FUNCTION

' UTF-8 text as CP874 (Windows Thai, TIS-620 with a few signs more): one byte for
' each character, as old files and receipt printers have it. unknown stands for a
' character CP874 does not have.
FUNCTION ThaiToCp874$ (text AS STRING, OPTIONAL unknown AS STRING = "?")
    DIM r AS STRING, i AS LONG, c AS STRING, p AS LONG
    i = 1
    DO WHILE i <= LEN(text)
        IF ASC(text, i) < 128 THEN r = r + CHR$(ASC(text, i)): i = i + 1: _CONTINUE
        p = stThai(text, i)
        IF p > 0 THEN r = r + CHR$(160 + p): i = i + 3: _CONTINUE
        c = stChar$(text, i): i = i + LEN(c)
        IF LEN(c) = 3 THEN p = INSTR(stCp874Signs$, c)
        IF p > 0 THEN
            r = r + CHR$(VAL(stPart$("128|133|145|146|147|148|149|150|151", (p + 2) \ 3)))
        ELSEIF c = CHR$(&HC2) + CHR$(&HA0) THEN
            r = r + CHR$(160)
        ELSE
            r = r + unknown
        END IF
    LOOP
    ThaiToCp874$ = r
END FUNCTION

' CP874 or TIS-620 bytes as UTF-8. unknown stands for a byte that is no character.
FUNCTION ThaiFromCp874$ (bytes AS STRING, OPTIONAL unknown AS STRING = "?")
    DIM r AS STRING, i AS LONG, a AS LONG, p AS LONG
    FOR i = 1 TO LEN(bytes)
        a = ASC(bytes, i)
        IF a < 128 THEN
            r = r + CHR$(a)
        ELSEIF a = 160 THEN
            r = r + CHR$(&HC2) + CHR$(&HA0)
        ELSEIF (a >= &HA1 AND a <= &HDA) OR (a >= &HDF AND a <= &HFB) THEN
            r = r + CHR$(&HE0) + CHR$(&HB8 + (a - &HA0) \ 64) + CHR$(&H80 + (a - &HA0) MOD 64)
        ELSE
            p = INSTR("128|133|145|146|147|148|149|150|151", LTRIM$(STR$(a)))
            IF p > 0 AND a < 160 THEN r = r + MID$(stCp874Signs$, ((p + 3) \ 4) * 3 - 2, 3) ELSE r = r + unknown
        END IF
    NEXT
    ThaiFromCp874$ = r
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' The keys of a US keyboard, and what the Thai Kedmanee layout types with them.
FUNCTION stKeysEnglish$
    stKeysEnglish$ = "`1234567890-=qwertyuiop[]\asdfghjkl;'zxcvbnm,./~!@#$%^&*()_+QWERTYUIOP{}|ASDFGHJKL:" + CHR$(34) + "ZXCVBNM<>?"
END FUNCTION

FUNCTION stKeysThai$
    DIM r AS STRING
    r = "_|ๅ|/|-|ภ|ถ|ุ|ึ|ค|ต|จ|ข|ช|ๆ|ไ|ำ|พ|ะ|ั|ี|ร|น|ย|บ|ล|ฃ|ฟ|ห|ก|ด|เ|้|่|า|ส|ว|ง|ผ|ป|แ|อ|ิ|ื|ท|ม|ใ|ฝ|"
    r = r + "%|+|๑|๒|๓|๔|ู|฿|๕|๖|๗|๘|๙|๐|" + CHR$(34) + "|ฎ|ฑ|ธ|ํ|๊|ณ|ฯ|ญ|ฐ|,|ฅ|ฤ|ฆ|ฏ|โ|ฌ|็|๋|ษ|ศ|ซ|.|(|)|ฉ|ฮ|ฺ|์|?|ฒ|ฬ|ฦ"
    stKeysThai$ = r
END FUNCTION

' The signs CP874 adds to TIS-620, in the order of their bytes.
FUNCTION stCp874Signs$
    stCp874Signs$ = "€…‘’“”•–—"
END FUNCTION
