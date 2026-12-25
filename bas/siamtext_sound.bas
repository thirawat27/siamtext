'===============================================================================
' siamtext_sound ('$IMPORT:'siamtext_sound')
'===============================================================================
' How Thai sounds:
'
'   PRINT ThaiRomanize("เชียงใหม่", -1)            Chiangmai
'   PRINT ThaiSoundex("รักษ์") = ThaiSoundex("รัก")
'
' ThaiRomanize, ThaiSyllables, ThaiSoundex.
'
' Names that start with st are the module's own and may change.
'===============================================================================

'$IMPORT:'siamtext'
'$IMPORT:'siamtext_clean'

' The reading of a word that stRead worked out.
REDIM SHARED stRdCost(0 TO 0) AS SINGLE, stRdFrom(0 TO 0) AS LONG
REDIM SHARED stRdSay(0 TO 0) AS STRING, stRdCut(0 TO 0) AS STRING
' The rows of stRoots by the character they start with (its number from stThai); (0) is
' "ready" once they are there.
DIM SHARED stRdRoots(0 TO 91) AS STRING

'-------------------------------------------------------------------------------
' How Thai sounds: soundex, romanization
'-------------------------------------------------------------------------------

' A short code that words with the same sound share, to find names that are spelled
' in another way: ThaiSoundex("รักษ์") and ThaiSoundex("รัก") are both ร1000. system
' is "lk82" (Lorchirachoonkul 1982, 5 characters) or "udom83" (Udompanich 1983, 7).
' For one word; "" when nothing of it is left.
FUNCTION ThaiSoundex$ (text AS STRING, OPTIONAL system AS STRING = "lk82")
    DIM t AS STRING
    t = stWithout$(stWithout$(ThaiClean$(text), " "), "-")
    IF LCASE$(system) = "udom83" THEN ThaiSoundex$ = stUdom83$(t) ELSE ThaiSoundex$ = stLk82$(t)
END FUNCTION

' Thai in Latin letters by the Royal Thai General System (RTGS), as on road signs:
' เชียงใหม่ is chiangmai. Put spaces between the words you want apart. How a word is
' read is worked out by rules and a list of common roots, so words with a reading
' of their own can come out wrong: 94 in 100 names of subdistricts are right.
' capitals -1 begins every word with a capital letter.
FUNCTION ThaiRomanize$ (text AS STRING, OPTIONAL capitals AS LONG = 0)
    DIM r AS STRING, i AS LONG, c AS STRING, word AS STRING, last AS STRING, t AS STRING
    t = ArabicDigits$(ThaiClean$(text)) + " "
    i = 1
    DO WHILE i <= LEN(t)
        c = stChar$(t, i): i = i + LEN(c)
        IF stIsLetter(c) THEN word = word + c: _CONTINUE
        IF word <> "" THEN
            last = stRomanWord$(word)
            IF capitals THEN last = UCASE$(LEFT$(last, 1)) + MID$(last, 2)
            r = r + last: word = ""
        END IF
        IF c = "ๆ" THEN
            IF last <> "" THEN r = RTRIM$(r) + " " + last
        ELSEIF c <> "ฯ" THEN
            r = r + c
            IF c <> " " THEN last = ""
        END IF
    LOOP
    ThaiRomanize$ = LEFT$(r, LEN(r) - 1)
END FUNCTION

' Splits one Thai word into its syllables as they are written: วัฒนา is วัฒ, นา.
' parts() is made anew, from 1; the result is how many there are. By the rules of
' ThaiRomanize, and as sure as they are. Parts one after another are text again.
FUNCTION ThaiSyllables& (text AS STRING, parts() AS STRING)
    DIM i AS LONG, c AS STRING, word AS STRING, n AS LONG, other AS STRING
    REDIM parts(1 TO 16) AS STRING
    i = 1
    DO WHILE i <= LEN(text)
        c = stChar$(text, i): i = i + LEN(c)
        IF stIsLetter(c) THEN
            stAddPart parts(), n, other: other = ""
            word = word + c
        ELSE
            stAddSyllables parts(), n, word: word = ""
            other = other + c
        END IF
    LOOP
    stAddSyllables parts(), n, word
    stAddPart parts(), n, other
    IF n > 0 THEN REDIM _PRESERVE parts(1 TO n) AS STRING ELSE REDIM parts(1 TO 1) AS STRING
    ThaiSyllables& = n
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' -1 for a Thai letter, vowel or mark: not a digit, ๆ, ฯ, ฿ or another sign.
FUNCTION stIsLetter% (c AS STRING)
    stIsLetter% = stThai(c, 1) > 0 AND c < "๏" AND c <> "ๆ" AND c <> "ฯ" AND c <> "฿"
END FUNCTION

' For one character c: -1 for ก to ฮ, for ่ ้ ๊ ๋, for เ แ โ ใ ไ.
FUNCTION stIsConsonant% (c AS STRING)
    DIM k AS LONG
    k = stThai(c, 1): stIsConsonant% = (k >= 1 AND k <= 46)
END FUNCTION

FUNCTION stIsTone% (c AS STRING)
    DIM k AS LONG
    k = stThai(c, 1): stIsTone% = (k >= 72 AND k <= 75)
END FUNCTION

FUNCTION stIsLeading% (c AS STRING)
    DIM k AS LONG
    k = stThai(c, 1): stIsLeading% = (k >= 64 AND k <= 68)
END FUNCTION

' Adds piece to parts(1 TO count); an empty piece is not added.
SUB stAddPart (parts() AS STRING, count AS LONG, piece AS STRING)
    IF piece = "" THEN EXIT SUB
    count = count + 1
    IF count > UBOUND(parts) THEN REDIM _PRESERVE parts(1 TO count * 2) AS STRING
    parts(count) = piece
END SUB

' The first letters of text, each with its marks.
FUNCTION stStart$ (text AS STRING, count AS LONG)
    stStart$ = LEFT$(text, stNextLetters&(text, 1, count) - 1)
END FUNCTION

' LK82: the first sound as a letter, then a digit for each sound after it.
FUNCTION stLk82$ (text AS STRING)
    DIM t AS STRING, r AS STRING, i AS LONG, c AS STRING, nx AS STRING, before AS STRING, code AS STRING
    DIM last AS STRING, vowelAt AS LONG, sounded AS LONG
    t = stWithout$(stWithout$(stWithout$(stWithout$(text, "่"), "้"), "๊"), "๋")
    t = stNoSilent$(t)
    t = stWithout$(stWithout$(stWithout$(stWithout$(stWithout$(t, "ฯ"), "ฺ"), "ๆ"), "็"), "ํ")
    IF t = "" THEN stLk82$ = "": EXIT FUNCTION
    c = stChar$(t, 1): t = MID$(t, LEN(c) + 1)
    IF stIsConsonant(c) THEN
        r = stLkFirst$(c): last = r
    ELSE
        IF t <> "" THEN
            nx = stChar$(t, 1): t = MID$(t, LEN(nx) + 1)
            r = stLkFirst$(nx): last = r
        END IF
        code = stLkDigit$(c)
        IF code <> last THEN r = r + code: last = code
    END IF
    vowelAt = -9: i = 1
    DO WHILE i <= LEN(t)
        c = stChar$(t, i)
        nx = MID$(t, i + LEN(c), 3)
        before = "": IF i > 3 THEN before = MID$(t, i - 3, 3)
        sounded = -1
        SELECT CASE c
            CASE "ะ", "ั", "ิ", "ี"
                code = "": vowelAt = i
            CASE "า", "ึ", "ื", "ู", "ๅ"
                code = stLkDigit$(c): vowelAt = i
            CASE "ุ"
                code = stLkDigit$(c): vowelAt = i
                IF before = "ต" OR before = "ธ" THEN code = ""
            CASE "ห", "อ"
                code = stLkDigit$(c)
                sounded = (nx = "ึ" OR nx = "ื" OR nx = "ุ" OR nx = "ู")
            CASE "ย", "ร", "ฤ", "ฦ", "ว"
                code = stLkDigit$(c)
                sounded = (vowelAt = i - 3 OR nx = "ึ" OR nx = "ื" OR nx = "ุ" OR nx = "ู")
            CASE ELSE
                code = stLkDigit$(c)
        END SELECT
        IF sounded THEN
            IF code <> last THEN r = r + code: last = code
        END IF
        i = i + LEN(c)
    LOOP
    stLk82$ = stStart$(r + "0000", 5)
END FUNCTION

FUNCTION stLkFirst$ (c AS STRING)
    stLkFirst$ = stSwap$(c, "กขฃคฅฆงจฉชฌซศษสญยฎดฏตณนฐฑฒถทธบปผพภฝฟมรลฬฤฦวหฮอ", "กกกกกกงจชชชซซซซยยดดตตนนททททททบปพพพฟฟมรรรรรวหหอ")
END FUNCTION

FUNCTION stLkDigit$ (c AS STRING)
    DIM p AS LONG
    p = INSTR("กขฃคฅฆงจฉชซฌฎฏฐฑฒดตถทธศษสญณนรลฬฤฦบปพฟภผฝมำยวไใหฮาๅึืเแโุูอ", c)
    IF p = 0 OR LEN(c) <> 3 THEN stLkDigit$ = c ELSE stLkDigit$ = MID$("1111112333333333333333333444444445555555667777889AAABCDEEF", (p + 2) \ 3, 1)
END FUNCTION

' Udom83: the first consonant, then a digit for each consonant after it.
FUNCTION stUdom83$ (text AS STRING)
    DIM t AS STRING, r AS STRING, i AS LONG, c AS STRING, a AS STRING, b AS STRING, p AS LONG
    ' รร is a vowel: ัน, or ั before a consonant that closes the syllable
    t = text: r = "": i = 1
    DO WHILE i <= LEN(t)
        IF MID$(t, i, 6) = "รร" THEN
            a = MID$(t, i + 6, 3): b = MID$(t, i + 9, 3)
            IF stIsConsonant(a) AND (stIsConsonant(b) OR stIsLeading(b)) THEN r = r + "ั" ELSE r = r + "ัน"
            i = i + 6
        ELSE
            c = stChar$(t, i): r = r + c: i = i + LEN(c)
        END IF
    LOOP
    t = r: r = "": i = 1
    DO WHILE i <= LEN(t)
        c = stChar$(t, i): i = i + LEN(c)
        a = MID$(t, i, 3)
        IF (c = "ไ" OR c = "ใ") AND stIsConsonant(a) THEN
            r = r + a: i = i + 3
            IF NOT (c = "ไ" AND MID$(t, i, 3) = "ย") THEN r = r + "ย"
        ELSE
            r = r + c
        END IF
    LOOP
    t = r: r = "": i = 1
    DO WHILE i <= LEN(t)
        c = stChar$(t, i): i = i + LEN(c)
        a = MID$(t, i, 3)
        IF c = "ำ" THEN
            r = r + "ม"
            IF a = "ม" THEN
                b = MID$(t, i + 3, 3)
                IF b <> "ะ" AND b <> "า" AND b <> "ำ" AND b <> "ั" AND b <> "ิ" AND b <> "ี" AND b <> "ึ" AND b <> "ื" AND b <> "ุ" AND b <> "ู" THEN i = i + 3
            END IF
        ELSE
            r = r + c
        END IF
    LOOP
    t = stNoSilent$(r): r = "": i = 1
    DO WHILE i <= LEN(t)
        c = stChar$(t, i): i = i + LEN(c)
        IF stThai(c, 1) > 0 AND NOT stIsConsonant(c) AND c <> "ฯ" AND c <> "ํ" THEN _CONTINUE
        IF r = "" THEN
            r = stSwap$(c, "กขฃคฅฆงจฉชฌซศษสฎดฏตฐฑฒถทธณนบปผพภฝฟมญยรลฬฤฦวอหฮ", "กขขขขขงจชชชสสสสดดตตททททททนนบปพพพฟฟมยยรรรรรวอฮฮ")
        ELSE
            p = INSTR("มวำกขฃคฅฆงยญณนฎฏดตศษสบปพภผฝฟหอฮจฉชซฌฐฑฒถทธรฤลฦ", c)
            IF p > 0 AND LEN(c) = 3 THEN r = r + MID$("0001111112233344444445555555666777778888889999", (p + 2) \ 3, 1) ELSE r = r + c
        END IF
    LOOP
    IF r = "" THEN stUdom83$ = "" ELSE stUdom83$ = stStart$(r + "000000", 7)
END FUNCTION

' The character at the same place in a second list, c itself when it is in none.
FUNCTION stSwap$ (c AS STRING, listA AS STRING, listB AS STRING)
    DIM p AS LONG
    p = INSTR(listA, c)
    IF p = 0 OR LEN(c) <> 3 THEN stSwap$ = c ELSE stSwap$ = MID$(listB, p, 3)
END FUNCTION

' text without the letters that ์ makes silent.
FUNCTION stNoSilent$ (text AS STRING)
    DIM t AS STRING, p AS LONG, n AS LONG, w AS STRING
    t = text
    p = INSTR(t, "์")
    DO WHILE p > 0
        n = 0
        IF p > 3 THEN n = 3
        IF p > 6 THEN
            w = MID$(t, p - 6, 6)
            IF INSTR("|จน|มณ|ณฑ|ทร|ตร|", "|" + w + "|") > 0 THEN
                n = 6
            ELSEIF stIsConsonant(LEFT$(w, 3)) AND INSTR("ะัาำิีึืุู", RIGHT$(w, 3)) > 0 THEN
                n = 6
            END IF
        END IF
        t = LEFT$(t, p - 1 - n) + MID$(t, p + 3)
        p = INSTR(t, "์")
    LOOP
    stNoSilent$ = t
END FUNCTION

'-------------------------------------------------------------------------------
' How a Thai word is read. The word is cut into syllables in every way the
' spelling allows; each way has a cost (a vowel that is not written costs more than
' one that is) and the cheapest is taken. Places are counted in characters from 0;
' stRd... keep, for each place, the best way to get there.
'-------------------------------------------------------------------------------

' Finds the best reading of word. text and at() get its characters that are
' sounded, and the byte of word where each one is.
SUB stRead (word AS STRING, text AS STRING, at() AS LONG, n AS LONG)
    DIM i AS LONG, c AS STRING, y AS STRING
    REDIM at(0 TO LEN(word) \ 3 + 1) AS LONG
    text = "": n = 0
    FOR i = 1 TO LEN(word) - 2 STEP 3
        c = MID$(word, i, 3)
        IF c = "์" THEN
            ' the letter it silences, with its ิ or ุ, and the ones before it in จันทร์, ศาสตร์
            y = RIGHT$(text, 3)
            IF n > 1 AND (y = "ิ" OR y = "ุ") THEN
                n = n - 2: text = LEFT$(text, n * 3)
            ELSEIF n > 1 AND stIsConsonant(y) THEN
                n = n - 1
                IF n > 1 THEN
                    IF INSTR("|ตร|ทร|ดร|ฎร|ทน|ษณ|", "|" + RIGHT$(text, 6) + "|") > 0 AND stIsConsonant(MID$(text, n * 3 - 5, 3)) THEN n = n - 1
                END IF
                text = LEFT$(text, n * 3)
            END IF
        ELSEIF NOT stIsTone(c) THEN
            text = text + c: at(n) = i: n = n + 1
        END IF
    NEXT
    at(n) = LEN(word) + 1
    REDIM stRdCost(0 TO n) AS SINGLE, stRdFrom(0 TO n) AS LONG, stRdSay(0 TO n) AS STRING, stRdCut(0 TO n) AS STRING
    FOR i = 1 TO n: stRdCost(i) = 1000000: NEXT
    FOR i = 0 TO n - 1
        stReadFrom text, n, i
        IF stRdCost(i + 1) >= 1000000 THEN
            ' no syllable gets there: the character alone
            c = MID$(text, i * 3 + 1, 3): y = ""
            IF stIsConsonant(c) THEN y = stInitial$(c)
            stRdTry i, i + 1, y, 6
        END IF
    NEXT
END SUB

' A syllable from i to e that is said say: kept when it is the cheapest way to e.
SUB stRdTry (i AS LONG, e AS LONG, say AS STRING, cost AS SINGLE)
    IF e <= i THEN EXIT SUB
    IF stRdCost(i) + cost < stRdCost(e) - 0.00001 THEN
        stRdCost(e) = stRdCost(i) + cost: stRdFrom(e) = i: stRdSay(e) = say: stRdCut(e) = ""
    END IF
END SUB

' All syllables that can start at place i.
SUB stReadFrom (t AS STRING, n AS LONG, i AS LONG)
    DIM lead AS STRING, j AS LONG, a AS STRING, two AS STRING, s AS STRING, r AS STRING, nx AS STRING
    DIM k AS LONG, p AS LONG, cost AS SINGLE, before AS SINGLE, w AS STRING, roots AS STRING

    ' a root from the list
    IF stRdRoots(0) = "" THEN stLoadRoots
    roots = stRdRoots(stThai(t, i * 3 + 1))
    FOR k = 2 TO 10
        IF i + k > n OR roots = "" THEN EXIT FOR
        w = MID$(t, i * 3 + 1, k * 3)
        w = stRow$(roots, w)
        IF w <> "" THEN
            r = stPart$(w, 2): cost = 0.55 + 0.3 * stCount(r, "-")
            IF i + k = n AND RIGHT$(r, 1) = "a" AND INSTR(r, "-") > 0 AND stIsConsonant(MID$(t, n * 3 - 2, 3)) THEN
                ' รัตน at the end is rat, before something else rattana
                r = LEFT$(r, _INSTRREV(r, "-") - 1): cost = 0.5
            END IF
            before = stRdCost(i + k)
            stRdTry i, i + k, r, cost
            IF stRdCost(i + k) < before THEN stRdCut(i + k) = stPart$(w, 3)
        END IF
    NEXT

    lead = MID$(t, i * 3 + 1, 3): j = i
    IF stIsLeading(lead) THEN j = i + 1 ELSE lead = ""
    IF j >= n THEN EXIT SUB
    a = MID$(t, j * 3 + 1, 3)
    IF NOT stIsConsonant(a) THEN EXIT SUB
    nx = MID$(t, j * 3 + 4, 3): two = a + nx

    IF a = "ฤ" OR a = "ฦ" THEN
        IF lead = "" THEN
            p = j + 1: IF nx = "ๅ" THEN p = p + 1
            IF a = "ฤ" THEN r = "r" ELSE r = "l"
            IF nx = "ท" THEN r = r + "i" ELSE r = r + "ue"
            stRdCoda t, n, i, p, r, 1, 0, 0
        END IF
        EXIT SUB
    END IF

    ' one consonant
    stReadVowel t, n, i, j, j + 1, lead, stInitial$(a), 1
    ' two that are said together
    k = INSTR("|กร|กล|กว|ขร|ขล|ขว|คร|คล|คว|ตร|ปร|ปล|ผล|พร|พล|บร|บล|ดร|ฟร|ฟล|ทร|จร|สร|ศร|ซร|หง|หญ|หน|หม|หย|หร|หล|หว|", "|" + two + "|")
    IF k > 0 AND LEN(two) = 6 THEN
        r = stPart$("kr|kl|kw|khr|khl|khw|khr|khl|khw|tr|pr|pl|phl|phr|phl|br|bl|dr|fr|fl|s|ch|s|s|s|ng|y|n|m|y|r|l|w", (k + 6) \ 7)
        cost = 1
        IF INSTR("|จร|ซร|ดร|บร|บล|ฟร|ฟล|", "|" + two + "|") > 0 THEN cost = 1.2
        IF two = "ทร" AND i > 0 THEN cost = 1.3
        stReadVowel t, n, i, j, j + 2, lead, r, cost
    END IF
    IF two = "อย" THEN
        s = MID$(t, j * 3 + 7, 3)
        IF s = "า" OR s = "ู" THEN stReadVowel t, n, i, j, j + 2, lead, "y", 0.5
    END IF
    IF nx = "ฤ" AND lead = "" THEN
        IF INSTR("กตทปศส", a) > 0 THEN r = "ri" ELSE r = "rue"
        stRdCoda t, n, i, j + 2, stInitial$(a) + r, 1, 0, 0
    END IF
    ' เฉลิม, แสวง, ตลิ่ง: the vowel is written before two consonants but said after the second
    IF lead <> "" AND k = 0 AND nx <> "" THEN
        IF INSTR("งญนมยรลวชด", nx) > 0 AND INSTR("กขคจฉชตถทบปผฝพสศอ", a) > 0 THEN
            stReadVowel t, n, i, j, j + 2, lead, stInitial$(a) + "a-" + stInitial$(nx), 1.75
        END IF
    END IF
END SUB

' The vowels that can follow the consonants say (up to place p), and what closes
' the syllable. i is where the syllable starts, j its first consonant.
SUB stReadVowel (t AS STRING, n AS LONG, i AS LONG, j AS LONG, p AS LONG, lead AS STRING, say AS STRING, cost AS SINGLE)
    DIM s AS STRING, one AS STRING, two AS STRING, three AS STRING, c AS STRING, after AS STRING, x AS SINGLE
    s = MID$(t, p * 3 + 1, 9)
    one = LEFT$(s, 3): two = LEFT$(s, 6): three = s
    IF LEN(two) < 6 THEN two = ""
    IF LEN(three) < 9 THEN three = ""
    SELECT CASE lead
        CASE "เ"
            IF three = "ียว" THEN stRdTry i, p + 3, say + "iao", cost
            IF three = "ียะ" THEN stRdTry i, p + 3, say + "ia", cost
            IF two = "ีย" THEN stRdCoda t, n, i, p + 2, say + "ia", cost, 0, 0
            IF three = "ือย" THEN stRdTry i, p + 3, say + "ueai", cost
            IF two = "ือ" THEN stRdCoda t, n, i, p + 2, say + "uea", cost, 0, 0
            IF two = "อะ" THEN stRdTry i, p + 2, say + "oe", cost
            IF one = "อ" THEN stRdCoda t, n, i, p + 1, say + "oe", cost, 0, 0
            IF one = "ิ" THEN stRdCoda t, n, i, p + 1, say + "oe", cost, -1, 0
            IF one = "ย" THEN stRdTry i, p + 1, say + "oei", cost
            IF two = "็ว" THEN stRdTry i, p + 2, say + "eo", cost
            IF one = "ว" THEN stRdTry i, p + 1, say + "eo", cost + 0.05
            IF two = "าะ" THEN stRdTry i, p + 2, say + "o", cost
            IF one = "า" THEN stRdTry i, p + 1, say + "ao", cost
            IF one = "ะ" THEN stRdTry i, p + 1, say + "e", cost
            IF one = "็" THEN stRdCoda t, n, i, p + 1, say + "e", cost, -1, 0
            stRdCoda t, n, i, p, say + "e", cost, 0, 0
        CASE "แ"
            IF one = "ะ" THEN stRdTry i, p + 1, say + "ae", cost
            IF two = "็ว" THEN stRdTry i, p + 2, say + "aeo", cost
            IF one = "ว" THEN stRdTry i, p + 1, say + "aeo", cost
            IF one = "็" THEN stRdCoda t, n, i, p + 1, say + "ae", cost, -1, 0
            stRdCoda t, n, i, p, say + "ae", cost, 0, 0
        CASE "โ"
            IF one = "ะ" THEN stRdTry i, p + 1, say + "o", cost
            IF one = "ย" THEN stRdTry i, p + 1, say + "oi", cost
            stRdCoda t, n, i, p, say + "o", cost, 0, 0
        CASE "ไ", "ใ"
            IF one = "ย" THEN stRdTry i, p + 1, say + "ai", cost - 0.1
            stRdTry i, p, say + "ai", cost
        CASE ELSE
            IF three = "ัวะ" THEN stRdTry i, p + 3, say + "ua", cost
            IF two = "ัว" THEN stRdTry i, p + 2, say + "ua", cost
            IF two = "ัย" THEN stRdTry i, p + 2, say + "ai", cost
            IF one = "ั" THEN stRdCoda t, n, i, p + 1, say + "a", cost, -1, 0
            IF two = "าว" THEN stRdTry i, p + 2, say + "ao", cost
            IF two = "าย" THEN stRdTry i, p + 2, say + "ai", cost
            IF one = "า" THEN stRdCoda t, n, i, p + 1, say + "a", cost, 0, 0
            IF one = "ำ" THEN stRdTry i, p + 1, say + "am", cost
            IF two = "ิว" THEN stRdTry i, p + 2, say + "io", cost
            IF one = "ิ" THEN stRdCoda t, n, i, p + 1, say + "i", cost, 0, -1
            IF one = "ี" THEN stRdCoda t, n, i, p + 1, say + "i", cost, 0, 0
            IF one = "ึ" THEN stRdCoda t, n, i, p + 1, say + "ue", cost, 0, 0
            IF two = "ือ" THEN stRdTry i, p + 2, say + "ue", cost
            IF one = "ื" THEN stRdCoda t, n, i, p + 1, say + "ue", cost, -1, 0
            IF two = "ุย" THEN stRdTry i, p + 2, say + "ui", cost
            IF one = "ุ" OR one = "ู" THEN stRdCoda t, n, i, p + 1, say + "u", cost, 0, 0
            IF one = "ะ" THEN stRdTry i, p + 1, say + "a", cost
            IF two = "อย" THEN stRdTry i, p + 2, say + "oi", cost
            IF one = "อ" THEN stRdCoda t, n, i, p + 1, say + "o", cost, 0, 0
            IF two = "็อ" THEN stRdCoda t, n, i, p + 2, say + "o", cost, -1, 0
            IF one = "็" THEN stRdTry i, p + 1, say + "o", cost
            IF two = "วย" THEN stRdTry i, p + 2, say + "uai", cost
            IF one = "ว" THEN stRdCoda t, n, i, p + 1, say + "ua", cost + 0.1, -1, 0
            IF two = "รร" THEN
                stRdCoda t, n, i, p + 2, say + "a", cost, -1, 0
                stRdTry i, p + 2, say + "an", cost + 0.1
            END IF
            ' no vowel is written: คน (khon), or สบาย (sa-bai)
            stRdCoda t, n, i, p, say + "o", cost + 0.4, -1, 0
            IF p - j = 1 THEN
                x = 0.75
                IF p >= n THEN
                    x = 3
                ELSE
                    c = MID$(t, j * 3 + 1, 3): after = MID$(t, p * 3 + 4, 3)
                    IF after <> "" THEN
                        IF INSTR("ขสฉถผฝ", c) > 0 AND INSTR("งนมยรลว", one) > 0 AND INSTR("ะัาำิีึืุูอ", after) > 0 THEN x = 0.35
                    END IF
                END IF
                stRdTry i, p, say + "a", cost + x
            END IF
    END SELECT
END SUB

' A syllable that may end at p, or with the consonant there. need -1: only with
' one. short -1: the vowel is ิ, after which ติ and มิ are not silent.
SUB stRdCoda (t AS STRING, n AS LONG, i AS LONG, p AS LONG, say AS STRING, cost AS SINGLE, need AS LONG, short AS LONG)
    DIM f AS STRING, c AS STRING, nx AS STRING, before AS SINGLE, x AS SINGLE
    IF NOT need THEN stRdTry i, p, say, cost
    IF p >= n THEN EXIT SUB
    c = MID$(t, p * 3 + 1, 3)
    f = stFinal$(c)
    IF f = "" THEN EXIT SUB
    stRdTry i, p + 1, say + f, cost + 0.02
    IF p + 1 >= n THEN EXIT SUB
    nx = MID$(t, p * 3 + 4, 3)
    ' บุตร, จักร: one sound
    IF INSTR("|ตร|ทร|ชร|กร|ทธ|ฏฐ|รถ|รท|รธ|รม|คร|ดร|ถร|ทช|ฒน|พธ|ทย|ตย|รพ|รค|รณ|รน|รส|", "|" + c + nx + "|") > 0 THEN
        IF p + 2 >= n THEN x = 0.1 ELSE x = 0.9
        stRdTry i, p + 2, say + f, cost + x
    END IF
    ' ชาติ, ธาตุ, ภูมิ at the end
    IF p + 2 = n AND (nx = "ิ" OR nx = "ุ") AND (c = "ต" OR c = "ม") AND NOT short AND INSTR("aue", RIGHT$(say, 1)) > 0 THEN
        stRdTry i, n, say + f, cost + 0.1
    END IF
    ' the consonant is said again with the next syllable: รัตนา rat-ta-na
    IF stIsConsonant(nx) OR nx = "ิ" OR nx = "ุ" THEN
        x = 1.3
        IF need AND MID$(t, p * 3 - 2, 3) = "ั" THEN x = 0.6
        before = stRdCost(p)
        stRdTry i, p, say + f, cost + x
        IF stRdCost(p) < before THEN stRdCut(p) = "+"
    END IF
END SUB

FUNCTION stInitial$ (c AS STRING)
    DIM p AS LONG
    p = INSTR("กขฃคฅฆงจฉชซฌญฎฏฐฑฒณดตถทธนบปผฝพฟภมยรฤลฦวศษสหฬอฮ", c)
    IF p = 0 THEN stInitial$ = "" ELSE stInitial$ = stPart$("k|kh|kh|kh|kh|kh|ng|ch|ch|ch|s|ch|y|d|t|th|th|th|n|d|t|th|th|th|n|b|p|ph|f|ph|f|ph|m|y|r|rue|l|lue|w|s|s|s|h|l||h", (p + 2) \ 3)
END FUNCTION

FUNCTION stFinal$ (c AS STRING)
    stFinal$ = ""
    IF INSTR("กขฃคฅฆ", c) > 0 THEN stFinal$ = "k"
    IF c = "ง" THEN stFinal$ = "ng"
    IF INSTR("จฉชซฌฎฏฐฑฒดตถทธศษส", c) > 0 THEN stFinal$ = "t"
    IF INSTR("ญณนรลฬ", c) > 0 THEN stFinal$ = "n"
    IF INSTR("บปพฟภ", c) > 0 THEN stFinal$ = "p"
    IF c = "ม" THEN stFinal$ = "m"
END FUNCTION

' A Thai word in Latin letters, with the hyphens of RTGS: before a syllable that
' starts with a vowel, and between a vowel and ng.
FUNCTION stRomanWord$ (word AS STRING)
    DIM t AS STRING, n AS LONG, p AS LONG, r AS STRING, all AS STRING, i AS LONG, c AS STRING, before AS STRING
    REDIM at(0 TO 0) AS LONG
    stRead word, t, at(), n
    p = n
    DO WHILE p > 0
        IF all = "" THEN all = stRdSay(p) ELSE all = stRdSay(p) + "-" + all
        p = stRdFrom(p)
    LOOP
    FOR i = 1 TO LEN(all)
        c = MID$(all, i, 1)
        IF c = "-" THEN
            before = RIGHT$(r, 1): c = MID$(all, i + 1, 1)
            IF r <> "" AND c <> "" AND (INSTR("aeiou", c) > 0 OR (MID$(all, i + 1, 2) = "ng" AND INSTR("aeiou", before) > 0)) THEN r = r + "-"
        ELSE
            r = r + c
        END IF
    NEXT
    stRomanWord$ = r
END FUNCTION

' Adds the syllables of a Thai word to parts().
SUB stAddSyllables (parts() AS STRING, count AS LONG, word AS STRING)
    DIM t AS STRING, n AS LONG, p AS LONG, q AS LONG, k AS LONG, i AS LONG, cut AS STRING, c AS STRING
    IF word = "" THEN EXIT SUB
    REDIM at(0 TO 0) AS LONG
    stRead word, t, at(), n
    REDIM ends(0 TO n) AS LONG
    p = n
    DO WHILE p > 0
        q = stRdFrom(p): ends(p) = -1: cut = stRdCut(p)
        IF cut = "+" THEN
            ' the consonant at p closes this syllable; alone, it is not one of its own
            IF ends(p + 1) THEN ends(p) = 0
        ELSEIF cut <> "" THEN
            k = q
            FOR i = 1 TO LEN(cut) STEP 1
                c = MID$(cut, i, 1)
                IF c = "-" THEN ends(k) = -1
                IF ASC(c) = &HE0 THEN k = k + 1
            NEXT
        END IF
        p = q
    LOOP
    q = 1
    FOR p = 1 TO n
        IF ends(p) AND at(p) > q THEN stAddPart parts(), count, MID$(word, q, at(p) - q): q = at(p)
    NEXT
    stAddPart parts(), count, MID$(word, q)
END SUB

SUB stLoadRoots
    DIM list AS STRING, p AS LONG, q AS LONG, c AS LONG
    list = stRoots$: p = 1: q = INSTR(2, list, ";")
    DO WHILE q > 0
        c = stThai(list, p + 1)
        IF stRdRoots(c) = "" THEN stRdRoots(c) = ";"
        stRdRoots(c) = stRdRoots(c) + MID$(list, p + 1, q - p)
        p = q: q = INSTR(p + 1, list, ";")
    LOOP
    stRdRoots(0) = "ready"
END SUB

' Roots and words the rules read wrong: spelling without tone marks and silent
' letters, how it is said, and where its syllables are cut.
FUNCTION stRoots$
    DIM r AS STRING
    r = ";เมือง|mueang|;นคร|na-khon|น-คร;ศรี|si|;มหา|ma-ha|ม-หา;สมุทร|sa-mut|ส-มุทร;เจริญ|cha-roen|;พัฒนา|phat-tha-na|พัฒ-นา;วัฒนา|wat-tha-na|วัฒ-นา;"
    r = r + "วัฒน|wat-tha-na|วัฒ-น;ราช|rat-cha|ราช;ราษ|rat|;ราษฎร|rat-sa-don|ราษ-ฎร;รัตน|rat-ta-na|รัต-น;รัตนา|rat-ta-na|รัต-นา;รัตนะ|rat-ta-na|รัต-นะ;พรหม|phrom|;"
    r = r + "เพชร|phet|;เพ็ชร|phet|;สวรร|sa-wan|ส-วรร;สวรรค|sa-wan-kha|ส-วรร-ค;สุวรรณ|su-wan-na|สุ-วรร-ณ;สุวรร|su-wan|สุ-วรร;เฉลิม|cha-loem|;เกียรติ|kiat|;"
    r = r + "ธรรม|tham|;ธรรมะ|tham-ma|ธรร-มะ;พิษณุ|phit-sa-nu|พิษ-ณุ;กาญจน|kan-cha-na|กาญ-จ-น;เกษตร|ka-set|;พระ|phra|;บุรี|bu-ri|บุ-รี;พนม|pha-nom|พ-นม;"
    r = r + "สนาม|sa-nam|ส-นาม;ปทุม|pa-thum|ป-ทุม;กรุงเทพ|krung-thep|กรุง-เทพ;ชัย|chai|;ไชย|chai|;ชนะ|cha-na|ช-นะ;สระ|sa|;สามารถ|sa-mat|สา-มารถ;พุทธ|phut-tha|พุท-ธ;"
    r = r + "พุทธศักราช|phut-tha-sak-ka-rat|พุท-ธ-ศัก-ราช;อุดร|u-don|อุ-ดร;อุตร|ut-ta-ra|อุต-ร;จักร|chak|;อินทร|in-tha-ra|อิน-ท-ร;อิน|in|;จันทร|chan-tha-ra|จัน-ท-ร;"
    r = r + "จัน|chan|;ธานี|tha-ni|ธา-นี;ตลาด|ta-lat|ต-ลาด;ขนม|kha-nom|ข-นม;ถนน|tha-non|ถ-นน;ตลอด|ta-lot|ต-ลอด;ขนาด|kha-nat|ข-นาด;โพ|pho|;โพธิ|pho-thi|โพ-ธิ;"
    r = r + "โพน|phon|;ทา|tha|;หนอง|nong|;ภูมิ|phum|;อรัญ|a-ran|อ-รัญ;สกล|sa-kon|ส-กล;สงขลา|song-khla|สง-ขลา;ฉะเชิง|cha-choeng|ฉะ-เชิง;ชล|chon|;นนท|non-tha|นน-ท;"
    r = r + "สาคร|sa-khon|สา-คร;ละคร|la-khon|ละ-คร;นาวา|na-wa|นา-วา;วิทยา|wit-tha-ya|วิท-ยา;วิทยาลัย|wit-tha-ya-lai|วิท-ยา-ลัย;พยาบาล|pha-ya-ban|พ-ยา-บาล;"
    r = r + "ประเทศ|pra-thet|ประ-เทศ;เทศบาล|thet-sa-ban|เทศ-บาล;รัฐบาล|rat-tha-ban|รัฐ-บาล;ศาสนา|sat-sa-na|ศาส-นา;สวัสดี|sa-wat-di|ส-วัส-ดี;อิสระ|it-sa-ra|อิส-ระ;"
    r = r + "ทหาร|tha-han|ท-หาร;อาหาร|a-han|อา-หาร;ตำรวจ|tam-ruat|ตำ-รวจ;สมาคม|sa-ma-khom|ส-มา-คม;บริษัท|bo-ri-sat|บ-ริ-ษัท;บริการ|bo-ri-kan|บ-ริ-การ;"
    r = r + "บริหาร|bo-ri-han|บ-ริ-หาร;บริ|bo-ri|บ-ริ;จริง|ching|;สรอย|soi|;เศรา|sao|;ทราบ|sap|;ทราย|sai|;ทรัพ|sap|;ทรง|song|;อยาง|yang|;อยาก|yak|;อยู|yu|;อยา|ya|;"
    r = r + "ศาลา|sa-la|ศา-ลา;เสมา|se-ma|เส-มา;เวลา|we-la|เว-ลา;เสมอ|sa-moe|;เอกชน|ek-ka-chon|เอก-ชน;เอก|ek|;พล|phon|;ผล|phon|;พร|phon|;กร|kon|;อักษร|ak-son|อัก-ษร;"
    r = r + "นาฬิกา|na-li-ka|นา-ฬิ-กา;มกราคม|mok-ka-ra-khom|ม-ก-รา-คม;กุมภาพัน|kum-pha-phan|กุม-ภา-พัน;พฤษภาคม|phruet-sa-pha-khom|พฤษ-ภา-คม;"
    r = r + "พฤศจิกายน|phruet-sa-chi-ka-yon|พฤศ-จิ-กา-ยน;พฤหัสบดี|pha-rue-hat-sa-bo-di|พ-ฤ-หัส-บ-ดี;มิถุนายน|mi-thu-na-yon|มิ-ถุ-นา-ยน;เพราะ|phro|;"
    r = r + "สระแกว|sa-kaeo|สระ-แกว;คณะ|kha-na|ค-ณะ;ขณะ|kha-na|ข-ณะ;ธนาคาร|tha-na-khan|ธ-นา-คาร;สถานี|sa-tha-ni|ส-ถา-นี;สถาน|sa-than|ส-ถาน;มนตรี|mon-tri|มน-ตรี;"
    r = r + "ปรารถนา|prat-tha-na|ปรารถ-นา;บางกอก|bang-kok|บาง-กอก;บาง|bang|;บาน|ban|;ดอน|don|;โนน|non|;สาม|sam|;สอง|song|;แคว|khwae|;เกษม|ka-sem|;"
    r = r + "จระเข|cha-ra-khe|จ-ระ-เข;จรเข|cho-ra-khe|จ-ร-เข;บูรพา|bu-ra-pha|บู-ร-พา;บูรณะ|bu-ra-na|บู-ร-ณะ;บูรณ|bu-ra-na|บู-ร-ณ;เสนา|se-na|เส-นา;สวัส|sa-wat|ส-วัส;"
    r = r + "ชาติ|chat|;ธาตุ|that|;พัทลุง|phat-tha-lung|พัท-ลุง;พรรณ|phan|;สุราษ|su-rat|สุ-ราษ;สุริน|su-rin|สุ-ริน;สุร|su-ra|สุ-ร;มิตรภาพ|mit-tra-phap|มิต-ร-ภาพ;"
    r = r + "เทพ|thep|;วง|wong|;ชลบุรี|chon-bu-ri|ชล-บุ-รี;ศัก|sak|;ตะวัน|ta-wan|ตะ-วัน;อารม|a-rom|อา-รม;ชัยภูมิ|chai-ya-phum|ชั-ย-ภูมิ;"
    r = r + "เพชรบุรี|phet-cha-bu-ri|เพช-ร-บุ-รี;เพชรบูร|phet-cha-bun|เพช-ร-บูร;สารคาม|sa-ra-kham|สา-ร-คาม;อยุธยา|a-yut-tha-ya|อ-ยุธ-ยา;"
    r = r + "ธรรมราช|tham-ma-rat|ธรร-ม-ราช;สระบุรี|sa-ra-bu-ri|ส-ระ-บุ-รี;กาฬสิน|ka-la-sin|กา-ฬ-สิน;บึงกาฬ|bueng-kan|บึง-กาฬ;"
    stRoots$ = r
END FUNCTION
