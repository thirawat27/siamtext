'===============================================================================
' siamtext_numbers ('$IMPORT:'siamtext_numbers')
'===============================================================================
' Numbers and money:
'
'   PRINT ThaiNumberValue("สองพันยี่สิบเอ็ด")     2021
'   PRINT BahtTextEnglish(1250.5)
'   PRINT ThaiVat(199.5)                        13.97
'
' ThaiNumberValue, ThaiNumberValid, ThaiDecimalText, ThaiOrdinal, ThaiShortNumber,
' BahtTextEnglish, ThaiCount, ThaiClassifier, ThaiVat, ThaiVatInside, ThaiWithholding.
'
' Names that start with st are the module's own and may change.
'===============================================================================

'$IMPORT:'siamtext'
'$IMPORT:'siamtext_clean'

'-------------------------------------------------------------------------------
' Reading numbers, and more ways to write them
'-------------------------------------------------------------------------------

' -1 when text is a number that ThaiNumberValue can read.
FUNCTION ThaiNumberValid% (text AS STRING)
    DIM v AS DOUBLE
    ThaiNumberValid% = stReadNumber(text, v)
END FUNCTION

' The number that Thai words or figures say: ThaiNumberValue("สองพันยี่สิบเอ็ด") is
' 2021, "๑.๕ ล้าน" is 1500000, "ลบสามจุดห้า" is -3.5 and "ห้าสิบบาทยี่สิบห้าสตางค์" is
' 50.25. 0 when it is not a number: ask ThaiNumberValid first.
FUNCTION ThaiNumberValue# (text AS STRING)
    DIM v AS DOUBLE
    IF stReadNumber(text, v) THEN ThaiNumberValue# = v ELSE ThaiNumberValue# = 0
END FUNCTION

' A number with its decimals in Thai words: ThaiDecimalText(3.14) is
' สามจุดหนึ่งสี่. Rounded to places decimals (0 to 9); zeros at the end are left
' out. "" for 1D15 and more.
FUNCTION ThaiDecimalText$ (number AS DOUBLE, OPTIONAL places AS LONG = 2)
    DIM a AS DOUBLE, whole AS DOUBLE, part AS DOUBLE, scale AS DOUBLE, tiny AS DOUBLE
    DIM f AS STRING, r AS STRING, i AS LONG
    a = ABS(number)
    IF NOT (a < 1D15) OR places < 0 OR places > 9 THEN ThaiDecimalText$ = "": EXIT FUNCTION
    scale = 10 ^ places
    whole = INT(a)
    tiny = a * 1D-15 * scale: IF tiny > 0.001 THEN tiny = 0.001
    part = INT((a - whole) * scale + 0.5 + tiny)
    IF part >= scale THEN whole = whole + 1: part = 0
    r = ThaiNumberText$(whole)
    IF part > 0 THEN
        f = RIGHT$("00000000" + stDigits$(part), places)
        DO WHILE RIGHT$(f, 1) = "0": f = LEFT$(f, LEN(f) - 1): LOOP
        r = r + "จุด"
        FOR i = 1 TO LEN(f)
            r = r + stPart$("ศูนย์|หนึ่ง|สอง|สาม|สี่|ห้า|หก|เจ็ด|แปด|เก้า", VAL(MID$(f, i, 1)) + 1)
        NEXT
    END IF
    IF number < 0 AND (whole > 0 OR part > 0) THEN r = "ลบ" + r
    ThaiDecimalText$ = r
END FUNCTION

' Which one in a row: ThaiOrdinal(3) is ที่สาม. "" below 1.
FUNCTION ThaiOrdinal$ (number AS LONG)
    IF number < 1 THEN ThaiOrdinal$ = "" ELSE ThaiOrdinal$ = "ที่" + ThaiNumberText$(number)
END FUNCTION

' A large number the short way: ThaiShortNumber(1250000) is 1.25 ล้าน, 35000 is
' 3.5 หมื่น, 2000000000 is 2 พันล้าน. Rounded to places decimals (0 to 6). Below a
' thousand it is the number itself; "" for 1D15 and more.
FUNCTION ThaiShortNumber$ (number AS DOUBLE, OPTIONAL places AS LONG = 2)
    DIM a AS DOUBLE, size AS DOUBLE, less AS DOUBLE, k AS LONG, r AS STRING, sizes AS STRING
    a = ABS(number)
    IF NOT (a < 1D15) OR places < 0 OR places > 6 THEN ThaiShortNumber$ = "": EXIT FUNCTION
    r = stFixed$(a, places)
    sizes = "1|1000|10000|100000|1000000|1000000000|10000000000|100000000000|1000000000000"
    FOR k = 8 TO 1 STEP -1
        ' 999,999 is 10 แสน once it is rounded: then ล้าน is the word
        size = VAL(stPart$(sizes, k + 1)): IF a < size * 0.9 THEN _CONTINUE
        less = VAL(stPart$(sizes, k))
        IF VAL(stFixed$(a / less, places)) >= size / less THEN
            r = stFixed$(a / size, places) + " " + stPart$("พัน|หมื่น|แสน|ล้าน|พันล้าน|หมื่นล้าน|แสนล้าน|ล้านล้าน", k)
            EXIT FOR
        END IF
    NEXT
    IF number < 0 AND VAL(r) > 0 THEN r = "-" + r
    ThaiShortNumber$ = r
END FUNCTION

' An amount of money in English words, for a cheque or an invoice in English:
' BahtTextEnglish(1250.5) is One Thousand Two Hundred Fifty Baht and Fifty Satang,
' BahtTextEnglish(100) is One Hundred Baht Only. The same rounding and limit as
' BahtText.
FUNCTION BahtTextEnglish$ (amount AS DOUBLE)
    DIM baht AS DOUBLE, satang AS LONG, r AS STRING
    IF NOT stMoney(amount, baht, satang) THEN BahtTextEnglish$ = "": EXIT FUNCTION
    IF baht > 0 OR satang = 0 THEN r = stEnglish$(stDigits$(baht)) + " Baht"
    IF satang = 0 THEN
        r = r + " Only"
    ELSE
        IF baht > 0 THEN r = r + " and "
        r = r + stEnglish$(stDigits$(satang)) + " Satang"
    END IF
    IF amount < 0 AND (baht > 0 OR satang > 0) THEN r = "Minus " + r
    BahtTextEnglish$ = r
END FUNCTION

' The word Thai counts a thing with: ThaiClassifier("แมว") is ตัว. It knows about
' a hundred everyday nouns; "" for the others.
FUNCTION ThaiClassifier$ (noun AS STRING)
    DIM list AS STRING, p AS LONG, q AS LONG
    list = "|คน:คน ครู นักเรียน นักศึกษา ลูกค้า หมอ ตำรวจ ทหาร เพื่อน ผู้ใหญ่ ผู้โดยสาร สมาชิก |รูป:สามเณร รูป "
    list = list + "|ตัว:แมว สุนัข หมา นก ปลา ไก่ วัว ควาย ม้า ลิง งู กุ้ง ปู โต๊ะ เก้าอี้ เสื้อ กางเกง กระโปรง "
    list = list + "|คัน:รถ รถยนต์ รถเมล์ รถบรรทุก จักรยาน มอเตอร์ไซค์ รถจักรยาน รถจักรยานยนต์ ร่ม ช้อน ส้อม "
    list = list + "|ลำ:เรือ เครื่องบิน เฮลิคอปเตอร์ |เล่ม:หนังสือ สมุด นิตยสาร มีด เทียน เข็ม |ฉบับ:จดหมาย หนังสือพิมพ์ เอกสาร "
    list = list + "|แผ่น:กระดาษ กระเบื้อง |ใบ:จาน ชาม แก้ว ถ้วย กระเป๋า หมวก กล่อง ตั๋ว ใบเสร็จ ใบไม้ หม้อ หมอน |ด้าม:ปากกา |แท่ง:ดินสอ "
    list = list + "|หลัง:บ้าน มุ้ง ตึก |ห้อง:ห้อง ห้องนอน ห้องเรียน |แห่ง:โรงเรียน โรงพยาบาล ธนาคาร ตลาด มหาวิทยาลัย |วัด:วัด "
    list = list + "|จังหวัด:จังหวัด |ร้าน:ร้านอาหาร |ต้น:ต้นไม้ เสา |ดอก:ดอกไม้ ธูป |ผล:ผลไม้ |ฟอง:ไข่ |ลูก:ภูเขา "
    list = list + "|เครื่อง:คอมพิวเตอร์ โทรศัพท์ เครื่องซักผ้า พัดลม |วง:แหวน วงดนตรี |เส้น:เข็มขัด เชือก |สาย:ถนน คลอง "
    list = list + "|คู่:รองเท้า ถุงเท้า ถุงมือ |ก้อน:สบู่ เมฆ |เม็ด:กระดุม |ผืน:ผ้า ผ้าห่ม ผ้าเช็ดตัว เสื่อ ธง |เรื่อง:ภาพยนตร์ ข่าว "
    list = list + "|เพลง:เพลง |ข้อ:คำถาม |บาน:ประตู หน้าต่าง กระจก |ตู้:ตู้ |เตียง:เตียง |ดวง:แสตมป์ "
    IF INSTR(noun, " ") > 0 OR INSTR(noun, ":") > 0 OR noun = "" THEN ThaiClassifier$ = "": EXIT FUNCTION
    p = INSTR(list, " " + noun + " ")
    IF p = 0 THEN p = INSTR(list, ":" + noun + " ")
    IF p = 0 THEN ThaiClassifier$ = "": EXIT FUNCTION
    ' back to the start of its group: the classifier stands before the colon
    q = p
    DO WHILE q > 1
        IF MID$(list, q, 1) = "|" THEN EXIT DO
        q = q - 1
    LOOP
    ThaiClassifier$ = MID$(list, q + 1, INSTR(q, list, ":") - q - 1)
END FUNCTION

' So many of a thing: ThaiCount("แมว", 3) is แมว 3 ตัว. The number has commas.
' Give the classifier when ThaiClassifier does not know the noun.
FUNCTION ThaiCount$ (noun AS STRING, number AS LONG, OPTIONAL classifier AS STRING = "")
    DIM c AS STRING, n AS STRING
    c = classifier
    IF c = "" THEN c = ThaiClassifier$(noun)
    n = ThaiMoney$(number)
    ThaiCount$ = RTRIM$(noun + " " + LEFT$(n, LEN(n) - 3) + " " + c)
END FUNCTION

'-------------------------------------------------------------------------------
' VAT and withholding tax
'-------------------------------------------------------------------------------

' The VAT on a price without it, rounded to the satang (half up):
' ThaiVat(199.5) is 13.97. rate is in percent. 0 for a rate below 0 and for an
' amount past the limit of BahtText.
FUNCTION ThaiVat# (price AS DOUBLE, OPTIONAL rate AS DOUBLE = 7)
    ThaiVat# = stTax#(price, rate, 100)
END FUNCTION

' The VAT inside a price that includes it: ThaiVatInside(107) is 7. The price
' without VAT is the rest: 107 - 7.
FUNCTION ThaiVatInside# (total AS DOUBLE, OPTIONAL rate AS DOUBLE = 7)
    ThaiVatInside# = stTax#(total, rate, 100 + rate)
END FUNCTION

' The tax the payer keeps back, from the price without VAT: 3 percent of 10000
' is 300. The Revenue Department sets the rate for each kind of income.
FUNCTION ThaiWithholding# (price AS DOUBLE, rate AS DOUBLE)
    ThaiWithholding# = stTax#(price, rate, 100)
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' number with at most places decimals, without zeros at the end: 1.25, 3
FUNCTION stFixed$ (number AS DOUBLE, places AS LONG)
    DIM whole AS DOUBLE, part AS DOUBLE, scale AS DOUBLE, f AS STRING, tiny AS DOUBLE
    scale = 10 ^ places: whole = INT(number)
    tiny = number * 1D-15 * scale: IF tiny > 0.001 THEN tiny = 0.001
    part = INT((number - whole) * scale + 0.5 + tiny)
    IF part >= scale THEN whole = whole + 1: part = 0
    IF part > 0 THEN
        f = RIGHT$("00000000" + stDigits$(part), places)
        DO WHILE RIGHT$(f, 1) = "0": f = LEFT$(f, LEN(f) - 1): LOOP
        f = "." + f
    END IF
    stFixed$ = stDigits$(whole) + f
END FUNCTION

' Digits (no leading zeros) in English words: One Thousand Twenty-One.
FUNCTION stEnglish$ (d AS STRING)
    DIM t AS STRING, r AS STRING, g AS LONG, n AS LONG, k AS LONG, w AS STRING
    IF d = "0" THEN stEnglish$ = "Zero": EXIT FUNCTION
    t = d
    DO WHILE LEN(t) MOD 3 <> 0: t = "0" + t: LOOP
    FOR k = 1 TO LEN(t) \ 3
        g = VAL(MID$(t, k * 3 - 2, 3)): w = ""
        IF g >= 100 THEN w = stPart$(stOnes$, g \ 100) + " Hundred": g = g MOD 100: IF g > 0 THEN w = w + " "
        IF g >= 20 THEN
            w = w + stPart$("Twenty|Thirty|Forty|Fifty|Sixty|Seventy|Eighty|Ninety", g \ 10 - 1)
            IF g MOD 10 > 0 THEN w = w + "-" + stPart$(stOnes$, g MOD 10)
        ELSEIF g > 0 THEN
            w = w + stPart$(stOnes$, g)
        END IF
        IF w <> "" THEN
            n = LEN(t) \ 3 - k
            IF n > 0 THEN w = w + " " + stPart$("Thousand|Million|Billion|Trillion", n)
            IF r <> "" THEN r = r + " "
            r = r + w
        END IF
    NEXT
    stEnglish$ = r
END FUNCTION

FUNCTION stOnes$
    stOnes$ = "One|Two|Three|Four|Five|Six|Seven|Eight|Nine|Ten|Eleven|Twelve|Thirteen|Fourteen|Fifteen|Sixteen|Seventeen|Eighteen|Nineteen"
END FUNCTION

' amount * rate / divisor, rounded to the satang, with the sign of amount.
FUNCTION stTax# (amount AS DOUBLE, rate AS DOUBLE, divisor AS DOUBLE)
    DIM baht AS DOUBLE, satang AS LONG, r AS DOUBLE
    stTax# = 0
    IF NOT (rate >= 0 AND rate <= 1000) THEN EXIT FUNCTION
    IF NOT (ABS(amount) < 1D15) THEN EXIT FUNCTION
    IF NOT stMoney(amount * rate / divisor, baht, satang) THEN EXIT FUNCTION
    r = baht + satang / 100
    IF amount < 0 THEN r = -r
    stTax# = r
END FUNCTION

' Reads a number in Thai words or figures, with บาท and สตางค์ if they are there.
' -1 when all of text is one number.
FUNCTION stReadNumber% (text AS STRING, value AS DOUBLE)
    DIM t AS STRING, p AS LONG, c AS STRING, i AS LONG, w AS STRING, q AS LONG, negative AS LONG
    DIM total AS DOUBLE, group AS DOUBLE, d AS DOUBLE, lastUnit AS DOUBLE, unit AS DOUBLE, baht AS DOUBLE
    DIM have AS LONG, seen AS LONG, money AS LONG, closed AS LONG, f AS STRING, zero AS LONG
    stReadNumber% = 0: value = 0
    IF LEN(text) > 1000 THEN EXIT FUNCTION
    t = ArabicDigits$(ThaiClean$(text))
    ' commas only between three digits and three digits
    FOR i = 1 TO LEN(t)
        c = MID$(t, i, 1)
        IF c = "," THEN
            IF i = 1 OR LEN(stOnlyDigits$(MID$(t, i + 1, 3))) <> 3 OR LEN(stOnlyDigits$(MID$(t, i + 1, 4))) <> 3 THEN EXIT FUNCTION
            IF LEN(stOnlyDigits$(MID$(t, i - 1, 1))) <> 1 THEN EXIT FUNCTION
        ELSEIF c = " " THEN
            ' 1 000 is not one number
            IF i > 1 AND i < LEN(t) THEN
                IF LEN(stOnlyDigits$(MID$(t, i - 1, 1))) = 1 AND LEN(stOnlyDigits$(LEFT$(LTRIM$(MID$(t, i)), 1))) = 1 THEN EXIT FUNCTION
            END IF
        ELSE
            w = w + c
        END IF
    NEXT
    t = w
    IF LEFT$(t, 1) = "-" THEN
        negative = -1: t = MID$(t, 2)
    ELSEIF LEFT$(t, 6) = "ลบ" THEN
        negative = -1: t = MID$(t, 7)
    END IF
    lastUnit = 1000000: p = 1
    DO WHILE p <= LEN(t)
        c = MID$(t, p, 1)
        IF closed OR zero = 2 THEN EXIT FUNCTION
        IF (c >= "0" AND c <= "9") THEN
            f = ""
            DO WHILE p <= LEN(t)
                c = MID$(t, p, 1)
                IF INSTR("0123456789.", c) = 0 THEN EXIT DO
                f = f + c: p = p + 1
            LOOP
            IF have OR stCount(f, ".") > 1 OR RIGHT$(f, 1) = "." OR LEN(f) > 24 THEN EXIT FUNCTION
            d = VAL(f): have = -1: seen = -1: _CONTINUE
        END IF
        ' the word at p; p goes behind it
        q = stWordAt("หนึ่ง|สอง|สาม|สี่|ห้า|หก|เจ็ด|แปด|เก้า|เอ็ด|ยี่|ศูนย์|สิบ|ร้อย|พัน|หมื่น|แสน|ล้าน|จุด|บาท|สตางค์|ถ้วน", t, p)
        IF q = 0 THEN EXIT FUNCTION
        IF zero AND q <> 19 AND q <> 20 AND q <> 21 THEN EXIT FUNCTION
        SELECT CASE q
            CASE 1 TO 9
                IF have THEN EXIT FUNCTION
                d = q: have = -1: seen = -1
            CASE 10 ' เอ็ด only after a larger place
                IF have OR (group = 0 AND total = 0) THEN EXIT FUNCTION
                d = 1: have = -1: lastUnit = 1
            CASE 11 ' ยี่ only before สิบ
                IF have OR MID$(t, p, 9) <> "สิบ" THEN EXIT FUNCTION
                d = 2: have = -1: seen = -1
            CASE 12
                IF seen THEN EXIT FUNCTION
                d = 0: have = -1: seen = -1: zero = -1
            CASE 13 TO 17
                unit = 10 ^ (q - 12)
                IF NOT have THEN d = 1
                IF d * unit >= lastUnit OR d = 0 THEN EXIT FUNCTION
                group = group + d * unit: lastUnit = unit: have = 0: seen = -1
            CASE 18
                IF have THEN group = group + d
                IF NOT seen THEN group = 1
                IF have AND d = 0 THEN EXIT FUNCTION
                total = (total + group) * 1000000
                group = 0: have = 0: lastUnit = 1000000: seen = -1
            CASE 19 ' จุด and the digits after it
                IF NOT have THEN
                    IF seen AND group = 0 AND total = 0 THEN EXIT FUNCTION
                    d = 0
                END IF
                IF d <> INT(d) THEN EXIT FUNCTION
                f = ""
                DO WHILE p <= LEN(t) AND LEN(f) < 20
                    c = MID$(t, p, 1)
                    IF c >= "0" AND c <= "9" THEN f = f + c: p = p + 1: _CONTINUE
                    q = stWordAt("ศูนย์|หนึ่ง|สอง|สาม|สี่|ห้า|หก|เจ็ด|แปด|เก้า", t, p)
                    IF q = 0 THEN EXIT DO
                    f = f + CHR$(47 + q)
                LOOP
                IF f = "" THEN EXIT FUNCTION
                d = VAL(LTRIM$(STR$(d)) + "." + f): have = -1: seen = -1: zero = 0
            CASE 20
                IF money OR NOT seen THEN EXIT FUNCTION
                IF have THEN group = group + d
                baht = total + group: money = 1
                total = 0: group = 0: d = 0: have = 0: seen = 0: zero = 0: lastUnit = 1000000
            CASE 21
                IF NOT seen THEN EXIT FUNCTION
                IF have THEN group = group + d
                group = group + total
                IF group > 99 OR group <> INT(group) OR baht <> INT(baht) THEN EXIT FUNCTION
                baht = baht + group / 100: money = 2: closed = -1
            CASE 22
                IF money <> 1 OR seen THEN EXIT FUNCTION
                closed = -1
        END SELECT
    LOOP
    IF money = 0 THEN
        IF NOT seen THEN EXIT FUNCTION
        IF have THEN group = group + d
        baht = total + group
    ELSEIF money = 1 AND seen THEN
        EXIT FUNCTION ' ห้าบาทสิบ: ten of what?
    END IF
    IF NOT (baht < 1D18) THEN EXIT FUNCTION
    IF negative THEN baht = -baht
    value = baht
    stReadNumber% = -1
END FUNCTION

' Which word of a list separated by | stands at byte p of text, 0 when none does. p
' goes behind it.
FUNCTION stWordAt% (list AS STRING, text AS STRING, p AS LONG)
    DIM a AS LONG, b AS LONG, n AS LONG
    stWordAt% = 0
    a = 1
    DO WHILE a <= LEN(list)
        b = INSTR(a, list, "|"): IF b = 0 THEN b = LEN(list) + 1
        n = n + 1
        IF MID$(text, p, b - a) = MID$(list, a, b - a) THEN stWordAt% = n: p = p + b - a: EXIT FUNCTION
        a = b + 1
    LOOP
END FUNCTION
