' Words back to numbers, decimals, ordinals, short numbers, English, tax, counting.
'$IMPORT:'siamtext_numbers'
$CONSOLE:ONLY
DIM t AS STRING, v AS DOUBLE
DO
    READ t: IF t = "end" THEN EXIT DO
    IF ThaiNumberValid(t) THEN PRINT ThaiNumberValue(t) ELSE PRINT "no"; ThaiNumberValue(t)
LOOP
DATA "ศูนย์","สองพันยี่สิบเอ็ด","ร้อยเอ็ด","๑.๕ ล้าน","ลบสามจุดห้า","หนึ่งล้านล้าน","1,250.75","ห้าสิบบาทยี่สิบห้าสตางค์","หนึ่งร้อยบาทถ้วน","25 สตางค์","- 7 บาท"
DATA "","ลบ","บาท","เอ็ด","สองสอง","ร้อยพัน","1,25","12 34","1.2.3","ห้าบาทสิบ","ร้อยบาทร้อยสตางค์","99999999999999999999","hello","end"
' every number comes back from its words
v = 0: bad = 0
FOR i = 1 TO 400
    IF ThaiNumberValue(ThaiNumberText(v)) <> v OR NOT ThaiNumberValid(ThaiNumberText(v)) THEN bad = bad + 1
    IF v < 200 THEN v = v + 1 ELSE v = INT(v * 1.15) + 1
NEXT
PRINT "bad"; bad
PRINT ThaiDecimalText(3.14); "|"; ThaiDecimalText(-0.05); "|"; ThaiDecimalText(2.999); "|"; ThaiDecimalText(1.23456, 4); "|"; ThaiDecimalText(-0.001); "|"; ThaiDecimalText(1D15); "|"; ThaiDecimalText(1, 10); "|"
PRINT ThaiOrdinal(1); "|"; ThaiOrdinal(21); "|"; ThaiOrdinal(0); "|"
PRINT ThaiShortNumber(1250000); "|"; ThaiShortNumber(35000); "|"; ThaiShortNumber(2000000000); "|"; ThaiShortNumber(999999); "|"; ThaiShortNumber(950, 0); "|"; ThaiShortNumber(-1500, 1); "|"; ThaiShortNumber(1D15); "|"
PRINT BahtTextEnglish(1250.5)
PRINT BahtTextEnglish(100); "|"; BahtTextEnglish(0.25); "|"; BahtTextEnglish(0); "|"; BahtTextEnglish(-1000021); "|"; BahtTextEnglish(1D16); "|"
PRINT ThaiMoney(ThaiVat(199.5)); " "; ThaiMoney(ThaiVat(100, 10)); " "; ThaiMoney(ThaiVatInside(107)); " "; ThaiMoney(ThaiVatInside(100)); " "; ThaiMoney(ThaiVat(-199.5)); " "; ThaiMoney(ThaiWithholding(10000, 3)); ThaiVat(100, -1); ThaiVat(1D16)
PRINT ThaiCount("แมว", 3); "|"; ThaiCount("รถยนต์", 1200); "|"; ThaiCount("ปลาทู", 2, "เข่ง"); "|"; ThaiCount("เมฆหมอก", 2); "|"; ThaiClassifier("หนังสือ"); "|"; ThaiClassifier("คน:คน"); "|"; ThaiClassifier(""); "|"
SYSTEM
